#!/usr/bin/env bash
# Print missing packages on this machine and symlink this repo's config files
# into $HOME.
#
# Nothing is installed and no config is copied: existing non-symlink files are
# moved to <name>.bak.<timestamp> before the symlink is created, and the script
# is safe to re-run. Use --dry-run to preview, and --clean-backups to remove
# timestamped backups.
#
# ~/.bashrc.local and ~/.ssh/* are intentionally not linked; they hold
# machine-specific values or secrets (API keys, SSH keys).

set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="$HOME"

PACKAGES_DEBIAN=(
    git
    build-essential
    bash-completion
    ripgrep
    fd-find
    gh
    cowsay
    tmux
)

PACKAGES_ARCH=(
    git
    base-devel
    bash-completion
    ripgrep
    fd
    github-cli
    cowsay
    tmux
)

# "destination relative to $HOME|source relative to this repo"
LINKS=(
    ".profile|profile"
    ".bashrc|bashrc"
    ".gitconfig|git/gitconfig"
    ".config/gh/config.yml|gh/config.yml"
    ".claude/settings.json|ai/claude/settings.json"
    ".gemini/config/mcp_config.json|ai/gemini/mcp_config.json"
    ".config/opencode/opencode.json|ai/opencode/opencode.json"
    ".config/opencode/AGENTS.md|ai/opencode/AGENTS.md"
    ".config/gga/config|ai/gga/config"
    ".config/gga/AGENTS.md|ai/gga/AGENTS.md"
)

DRY_RUN=false
CLEAN_BACKUPS=false

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Check missing packages and symlink dotfiles into \$HOME.

Options:
  --dry-run         Show actions without modifying anything
  --clean-backups   Delete timestamped backups (<name>.bak.<14-digit timestamp>)
  -h, --help        Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run)
            DRY_RUN=true
            ;;
        --clean-backups)
            CLEAN_BACKUPS=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

apt_has() {
    local status
    status="$(dpkg-query -W -f='${Status}' "$1" 2>/dev/null || true)"
    [[ "$status" == *"install ok installed"* ]]
}

pacman_has() {
    pacman -Qq "$1" >/dev/null 2>&1
}

print_packages() {
    local missing=()
    local pkg

    if command -v apt-get >/dev/null 2>&1; then
        for pkg in "${PACKAGES_DEBIAN[@]}"; do
            if ! apt_has "$pkg"; then
                missing+=("$pkg")
            fi
        done
        echo "Missing Debian/Ubuntu packages:"
        if [ "${#missing[@]}" -gt 0 ]; then
            echo "  ${missing[*]}"
            echo ""
            echo "  sudo apt update && sudo apt install -y ${missing[*]}"
        else
            echo "  (none)"
        fi
        if command -v fdfind >/dev/null 2>&1 && ! command -v fd >/dev/null 2>&1; then
            echo "  Note: link fdfind -> ~/.local/bin/fd:"
            echo "    mkdir -p ~/.local/bin && ln -s \"\$(command -v fdfind)\" ~/.local/bin/fd"
        fi
    elif command -v pacman >/dev/null 2>&1; then
        for pkg in "${PACKAGES_ARCH[@]}"; do
            if [ "$pkg" = "base-devel" ]; then
                if ! (command -v gcc >/dev/null 2>&1 && command -v make >/dev/null 2>&1); then
                    missing+=("$pkg")
                fi
            elif ! pacman_has "$pkg"; then
                missing+=("$pkg")
            fi
        done
        echo "Missing Arch packages:"
        if [ "${#missing[@]}" -gt 0 ]; then
            echo "  ${missing[*]}"
            echo ""
            echo "  sudo pacman -S --needed ${missing[*]}"
        else
            echo "  (none)"
        fi
    else
        echo "Unknown package manager. Install manually:"
        echo "  git bash-completion neovim ripgrep fd gh cowsay tmux"
    fi
}

backup() {
    local dest="$1"
    if [ -L "$dest" ] || [ ! -e "$dest" ]; then
        return 0
    fi

    local target="${dest}.bak.$(date +%Y%m%d%H%M%S)"
    if [ "$DRY_RUN" = true ]; then
        echo "  would backup $dest -> $target"
        return 0
    fi

    echo "  backup $dest -> $target"
    mv "$dest" "$target"
}

link_file() {
    local dest_rel="$1"
    local src_rel="$2"
    local dest="$HOME_DIR/$dest_rel"
    local src="$DOTFILES/$src_rel"
    local parent
    parent="$(dirname "$dest")"

    if [ ! -e "$src" ]; then
        echo "Missing source: $src" >&2
        exit 1
    fi

    if [ "$DRY_RUN" = true ]; then
        if [ ! -d "$parent" ]; then
            echo "  would create $parent"
        fi
        backup "$dest"
        echo "  would link $dest -> $src"
        return 0
    fi

    mkdir -p "$parent"
    backup "$dest"
    if [ -L "$dest" ]; then
        rm -f "$dest"
    fi
    ln -s "$src" "$dest"
    echo "  $dest -> $src"
}

clean_backups() {
    local removed=0
    local entry dest_rel dest parent name candidate

    for entry in "${LINKS[@]}"; do
        dest_rel="${entry%%|*}"
        dest="$HOME_DIR/$dest_rel"
        parent="$(dirname "$dest")"
        name="$(basename "$dest")"

        [ -d "$parent" ] || continue

        shopt -s nullglob
        for candidate in "$parent/$name.bak."*; do
            if [[ "$(basename "$candidate")" =~ ^${name}\.bak\.[0-9]{14}$ ]]; then
                if [ "$DRY_RUN" = true ]; then
                    echo "  would delete $candidate"
                else
                    echo "  delete $candidate"
                    rm -rf "$candidate"
                fi
                removed=$((removed + 1))
            fi
        done
        shopt -u nullglob
    done

    if [ "$removed" -eq 0 ]; then
        echo "  no backups found"
    elif [ "$DRY_RUN" = true ]; then
        echo ""
        echo "$removed backup(s) would be deleted."
    else
        echo ""
        echo "$removed backup(s) deleted."
    fi
}

chmod_ssh() {
    local ssh_dir="$HOME_DIR/.ssh"
    local ssh_config="$ssh_dir/config"

    if [ -d "$ssh_dir" ]; then
        local dir_perm
        dir_perm="$(stat -c '%a' "$ssh_dir")"
        if [ "$dir_perm" != "700" ]; then
            if [ "$DRY_RUN" = true ]; then
                echo "  would chmod 700 $ssh_dir"
            else
                chmod 700 "$ssh_dir"
            fi
        fi
    fi

    if [ -e "$ssh_config" ]; then
        local cfg_perm
        cfg_perm="$(stat -c '%a' "$ssh_config")"
        if [ "$cfg_perm" != "600" ]; then
            if [ "$DRY_RUN" = true ]; then
                echo "  would chmod 600 $ssh_config"
            else
                chmod 600 "$ssh_config"
            fi
        fi
    fi
}

main() {
    if [ "$CLEAN_BACKUPS" = true ]; then
        if [ "$DRY_RUN" = true ]; then
            echo "Cleaning backups (dry run):"
        else
            echo "Cleaning backups:"
        fi
        clean_backups
        return 0
    fi

    print_packages
    echo ""
    if [ "$DRY_RUN" = true ]; then
        echo "Linking dotfiles (dry run):"
    else
        echo "Linking dotfiles:"
    fi

    local entry dest_rel src_rel
    for entry in "${LINKS[@]}"; do
        dest_rel="${entry%%|*}"
        src_rel="${entry#*|}"
        link_file "$dest_rel" "$src_rel"
    done

    chmod_ssh

    if [ "$DRY_RUN" = true ]; then
        echo ""
        echo "Dry run complete. Nothing was changed."
    else
        echo ""
        echo "Done. Reload your shell with: source ~/.profile"
    fi
}

main
