# ~/.bashrc: executed by bash(1) for non-login shells.

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# --- History & Shell Options ---
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
HISTSIZE=10000
HISTFILESIZE=20000
shopt -s checkwinsize

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# --- PATH Management (deduplicated) ---
path_prepend() {
    local dir="$1"
    [ -d "$dir" ] || return 0
    case ":$PATH:" in
        *":$dir:"*) ;;
        *) PATH="$dir:$PATH" ;;
    esac
}

path_append() {
    local dir="$1"
    [ -d "$dir" ] || return 0
    case ":$PATH:" in
        *":$dir:"*) ;;
        *) PATH="$PATH:$dir" ;;
    esac
}

path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.opencode/bin"

export BUN_INSTALL="$HOME/.bun"
path_prepend "$BUN_INSTALL/bin"
path_append "/usr/local/go/bin"

# --- NVM (fast startup: put default node on PATH, lazy-load nvm CLI) ---
export NVM_DIR="$HOME/.nvm"
if [ -d "$NVM_DIR/versions/node" ]; then
    _nvm_default_bin="$(ls -d "$NVM_DIR"/versions/node/*/bin 2>/dev/null | sort -V | tail -n 1)"
    [ -n "$_nvm_default_bin" ] && path_prepend "$_nvm_default_bin"
    unset _nvm_default_bin
fi
if [ -s "$NVM_DIR/nvm.sh" ]; then
    nvm() {
        unset -f nvm
        \. "$NVM_DIR/nvm.sh"
        [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
        nvm "$@"
    }
fi

# --- Prompt & Colors ---
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt

case "$TERM" in
    xterm*|rxvt*)
        PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
        ;;
esac

if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# --- Completion ---
if ! shopt -oq posix; then
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        . /usr/share/bash-completion/bash_completion
    elif [ -f /etc/bash_completion ]; then
        . /etc/bash_completion
    fi
fi

# --- Aliases ---
alias c='clear'
alias ..='cd ..'
alias ll='ls -la'
alias la='ls -A'
alias l='ls -CF'
alias update='sudo apt update && sudo apt upgrade -y'
alias gs='git status'
alias gp='git push'
alias gl='git pull'
alias py='python3'
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Navigate to Windows Desktop easily
if [ -d "/mnt/c/Users/aleja/Desktop" ]; then
    alias desktop='cd /mnt/c/Users/aleja/Desktop'
fi

# --- Robotics / ROS2 ---
[ -f /opt/ros/jazzy/setup.bash ] && source /opt/ros/jazzy/setup.bash
[ -x "$HOME/ai_robotics/start_sim.sh" ] && alias sim='~/ai_robotics/start_sim.sh'

# --- Functions ---
# Interactive bootstrap for a new multi-agent repo in ~/repos/<name>
new-repo() {
    local repo_name="$1"
    local product_goal
    local product_stack

    if [ -z "$repo_name" ]; then
        read -r -p "Repo folder name (inside ~/repos/): " repo_name
    fi
    if [ -z "$repo_name" ]; then
        echo "❌ Repo name cannot be empty."
        return 1
    fi

    read -r -p "Product / Goal (press Enter for default MVP goal): " product_goal
    product_goal="${product_goal:-Ship a lean, revenue-generating MVP fast. Avoid over-engineering.}"

    read -r -p "Tech Stack (e.g., Next.js + FastAPI + Postgres): " product_stack
    product_stack="${product_stack:-TBD}"

    mkdir -p "$HOME/repos/$repo_name" && cd "$HOME/repos/$repo_name" || return 1
    git init
    command -v codegraph >/dev/null 2>&1 && codegraph init --local-only

    cat << 'GIT' >> .gitignore
.codegraph/
.worktrees/
.env
.env.*
!.env.example
.dev.vars
supabase/.temp/
GIT

    cat << AGT > AGENTS.md
# Product Rules
- Goal: $product_goal
- Stack: $product_stack
- Commands: \`npm run typecheck\`, \`npm run lint\`, \`npm test\`, \`npm run build\`
- Hard rules:
  1. Always use \`codegraph_explore\` or \`@fast-scout\` before grepping wide trees.
  2. Never weaken tests or mock away failing logic.
  3. Keep diffs scoped strictly to the active ticket in SPEC.md.
  4. **Supabase Provisioning & Secrets:** Whenever this repo has \`supabase/migrations/\` or \`.env.example\` with \`SUPABASE_*\` keys, verify \`.gitignore\` ignores \`.env*\` (except \`!.env.example\`) and \`.dev.vars\`, link or create a Supabase project via CLI, push migrations (\`supabase db push\`), and populate local env files without committing secrets. Keep \`VITE_SUPABASE_URL\` / \`VITE_SUPABASE_ANON_KEY\` in frontend env files (\`apps/web/.env.local\`) and \`SUPABASE_JWT_SECRET\` / \`SUPABASE_SERVICE_ROLE_KEY\` strictly in backend/worker secret files (\`apps/worker/.dev.vars\` or root \`.env\`).
AGT

    ln -sf AGENTS.md CLAUDE.md
    git add .gitignore AGENTS.md CLAUDE.md
    git commit -m "chore: bootstrap multi-agent repo"
    echo "✅ Initialized $HOME/repos/$repo_name"
}

# --- SSH Agent (reuse single agent across shells instead of spawning duplicates) ---
if [ -f "$HOME/.ssh/git" ]; then
    _ssh_env="$HOME/.ssh/agent.env"
    if [ -f "$_ssh_env" ]; then
        . "$_ssh_env" >/dev/null
    fi
    if ! ssh-add -l >/dev/null 2>&1; then
        if [ "$?" = 2 ]; then
            ssh-agent -s | sed 's/^echo/#echo/' > "$_ssh_env"
            chmod 600 "$_ssh_env"
            . "$_ssh_env" >/dev/null
        fi
        ssh-add "$HOME/.ssh/git" >/dev/null 2>&1
    fi
    unset _ssh_env
fi

# --- Local / Secret Overrides (never committed) ---
[ -f "$HOME/.bash_aliases" ] && . "$HOME/.bash_aliases"
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"

# --- Greeting ---
if command -v cowsay >/dev/null 2>&1; then
    cowsay -d "I wish I was Gemini"
fi
