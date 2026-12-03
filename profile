# ~/.profile: executed by the command interpreter for login shells.
# This file is not read by bash(1), if ~/.bash_profile or ~/.bash_login
# exists.

# if running bash
if [ -n "$BASH_VERSION" ]; then
    if [ -f "$HOME/.bashrc" ]; then
        . "$HOME/.bashrc"
    fi
fi

# set PATH so it includes user's private bin if it exists
for _bin in "$HOME/bin" "$HOME/.local/bin"; do
    if [ -d "$_bin" ]; then
        case ":$PATH:" in
            *":$_bin:"*) ;;
            *) PATH="$_bin:$PATH" ;;
        esac
    fi
done
unset _bin
