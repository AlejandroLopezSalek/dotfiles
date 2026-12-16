#!/usr/bin/env bash
# Bootstrap CLI-Anything harnesses and optional media/heavy apps on a new PC.
#
# Reads the inventory from ai/cli-anything-catalog.md, installs cli-anything-hub
# with pip support via uv, installs all cli-hub harnesses, and installs the 4
# PEP 668 packages via `uv tool install`.
#
# Usage:
#   ./bootstrap-cli-anything.sh [OPTIONS]
#
# Options:
#   --dry-run      Preview commands without executing anything
#   --with-media   Also install lightweight media tools (ffmpeg, sox, inkscape)
#   --with-heavy   Also install heavy new-PC apps (blender, kdenlive, obs-studio)
#                  and print setup notes for ollama & comfyui
#   -h, --help     Show this help message

set -euo pipefail

DOTFILES="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CATALOG="$DOTFILES/ai/cli-anything-catalog.md"

DRY_RUN=false
WITH_MEDIA=false
WITH_HEAVY=false

# These 4 CLIs hit PEP 668 under system pip and are installed via `uv tool install`.
UV_TOOLS=(
    "git+https://github.com/slauger/suno-cli.git"
    "git+https://github.com/Uname58/cdp-agent-kit.git#subdirectory=contrib/cli-anything-harness/agent-harness"
    "obsidian-agent-cli"
    "git+https://github.com/goddardoven110907/cli-anything-pieces.git"
)

# Catalog names that correspond to UV_TOOLS above (skip in `cli-hub install`).
UV_ONLY_NAMES=("suno" "browser-cdp" "obsidian-agent-cli" "pieces")

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Bootstrap CLI-Anything tools from ai/cli-anything-catalog.md.

Options:
  --dry-run      Show commands without installing anything
  --with-media   Install lightweight media apps (ffmpeg, sox, inkscape)
  --with-heavy   Install heavy new-PC apps (blender, kdenlive, obs-studio)
                 and print setup notes for ollama & comfyui
  -h, --help     Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run)
            DRY_RUN=true
            ;;
        --with-media)
            WITH_MEDIA=true
            ;;
        --with-heavy)
            WITH_HEAVY=true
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

run_cmd() {
    if [ "$DRY_RUN" = true ]; then
        echo "  [dry-run] $*"
    else
        "$@"
    fi
}

is_uv_only() {
    local target="$1"
    local item
    for item in "${UV_ONLY_NAMES[@]}"; do
        if [ "$item" = "$target" ]; then
            return 0
        fi
    done
    return 1
}

extract_catalog_harnesses() {
    if [ ! -f "$CATALOG" ]; then
        echo "Missing catalog file: $CATALOG" >&2
        exit 1
    fi

    # Extract `<name>` from Section 2 ("## 2. Full Classified Inventory") table rows.
    awk '
        /^## 2\./ { in_sec2=1; next }
        /^## 3\./ { in_sec2=0 }
        in_sec2 && /^\| `[^`]+` \|/ {
            line = $0
            sub(/^\| `/, "", line)
            sub(/` \|.*$/, "", line)
            if (line != "CLI") print line
        }
    ' "$CATALOG"
}

main() {
    if ! command -v uv >/dev/null 2>&1; then
        echo "Error: 'uv' is not installed. Install it first: https://docs.astral.sh/uv/" >&2
        exit 1
    fi

    echo "1. Installing cli-anything-hub with pip support..."
    run_cmd uv tool install --force --with pip cli-anything-hub

    echo ""
    echo "2. Installing CLI-Anything harnesses from catalog via cli-hub..."
    local failed=()
    local name
    while IFS= read -r name; do
        [ -z "$name" ] && continue
        if is_uv_only "$name"; then
            continue
        fi
        echo "  -> cli-hub install $name"
        if ! run_cmd cli-hub install "$name"; then
            echo "  [WARN] Failed to install: $name" >&2
            failed+=("$name")
        fi
    done < <(extract_catalog_harnesses)

    echo ""
    echo "3. Installing PEP 668 packages via uv tool install..."
    local pkg
    for pkg in "${UV_TOOLS[@]}"; do
        echo "  -> uv tool install $pkg"
        if ! run_cmd uv tool install "$pkg"; then
            echo "  [WARN] Failed uv tool install: $pkg" >&2
            failed+=("$pkg")
        fi
    done

    if [ "$WITH_MEDIA" = true ]; then
        echo ""
        echo "4. Installing lightweight media dependencies (ffmpeg, sox, inkscape)..."
        run_cmd sudo apt update
        run_cmd sudo apt install -y ffmpeg sox inkscape
    fi

    if [ "$WITH_HEAVY" = true ]; then
        echo ""
        echo "5. Installing heavy new-PC apps (blender, kdenlive, obs-studio)..."
        run_cmd sudo apt update
        run_cmd sudo apt install -y blender kdenlive obs-studio
        echo ""
        echo "Note for local AI models (new powerful PC):"
        echo "  - Ollama:  curl -fsSL https://ollama.com/install.sh | sh"
        echo "  - ComfyUI: clone https://github.com/comfyanonymous/ComfyUI into a GPU-enabled venv"
    fi

    echo ""
    if [ "${#failed[@]}" -gt 0 ]; then
        echo "Completed with ${#failed[@]} warning(s): ${failed[*]}" >&2
        exit 1
    fi
    echo "Bootstrap complete."
}

main
