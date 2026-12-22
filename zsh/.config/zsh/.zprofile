# macOS /etc/zprofile runs path_helper; restore Homebrew's PATH priority.
if [[ "$OSTYPE" == darwin* && -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi
