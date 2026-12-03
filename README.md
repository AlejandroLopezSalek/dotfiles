# dotfiles

Personal WSL2 (Ubuntu/Debian) workstation configuration for bash, git, GitHub
CLI, and AI coding agents.

Config files are **symlinked** into place rather than copied, so the repo stays
the single source of truth: `git pull` updates the live setup, and local edits
show up in `git status`. Secrets and machine-specific overrides (`~/.bashrc.local`,
`~/.ssh/*`) stay local and are never committed.

## Deployment map

| Repo path | Destination | How |
| --- | --- | --- |
| `profile` | `~/.profile` | symlink |
| `bashrc` | `~/.bashrc` | symlink |
| `git/gitconfig` | `~/.gitconfig` | symlink |
| `gh/config.yml` | `~/.config/gh/config.yml` | symlink |
| `ai/claude/settings.json` | `~/.claude/settings.json` | symlink |
| `ai/opencode/opencode.json` | `~/.config/opencode/opencode.json` | symlink |
| `ai/opencode/AGENTS.md` | `~/.config/opencode/AGENTS.md` | symlink |
| `ai/gga/config` | `~/.config/gga/config` | symlink |
| `ai/gga/AGENTS.md` | `~/.config/gga/AGENTS.md` | symlink |
| `wsl/wsl.conf` | `/etc/wsl.conf` | manual reference |

> **Note on Neovim:** `~/.config/nvim` is managed separately via
> [Gentleman.Dots](https://github.com/Gentleman-Programming/Gentleman.Dots) and
> is intentionally not overwritten by `deploy.sh`.

## 1. Clone the repo

```bash
git clone <your-repo-url> ~/dotfiles
cd ~/dotfiles
```

`deploy.sh` resolves the repo from its own location, so any clone path works.

## 2. Run the deploy script

```bash
./deploy.sh
```

It does two things:

1. Prints any missing packages on this machine with the `apt` (or `pacman`)
   install command. It never installs anything automatically.
2. Symlinks the config files from the map into place. Existing regular files are
   moved to `<name>.bak.<timestamp>` first, and the script is safe to re-run.

Flags:

```bash
./deploy.sh --dry-run          # preview actions without changing anything
./deploy.sh --clean-backups    # delete .bak.<timestamp> files
```

`--dry-run` also works with `--clean-backups`. Cleanup only matches backups of
the linked destinations (`<name>.bak.<14-digit timestamp>`).

## 3. Local secrets

- **`~/.bashrc.local`** — Put API keys (e.g. `GEMINI_API_KEY`) and
  machine-specific environment variables here. `bashrc` sources it automatically
  if present.
