# zsh config dir
export ZDOTDIR=$HOME/.config/zsh

# Native macOS tools and XDG configuration for non-login/non-interactive shells.
if [[ "$OSTYPE" == darwin* ]]; then
    if [[ -x /opt/homebrew/bin/brew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    export XDG_CONFIG_HOME="$HOME/.config"
    export XDG_CACHE_HOME="$HOME/.cache"
    export XDG_DATA_HOME="$HOME/.local/share"
    export TMUXDOTDIR="$XDG_CONFIG_HOME/tmux"
fi
