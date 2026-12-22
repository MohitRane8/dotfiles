# macOS Setup

Set up an Apple Silicon Mac with the built-in Zsh, Homebrew, and GNU Stow.

## 1. GUI Apps Setup

### 1.1 Uninstall preinstalled apps

Remove these apps if they came installed on the Mac.

- GarageBand
- iMovie
- Pages
- Numbers
- Keynote

### 1.2 Install apps manually

- WezTerm
- Firefox
- uBlock Origin Lite (Safari extension)
- Handy
- Vorssaint
- Karabiner-Elements
- Nuvio
- ChatGPT
- Grok Build
- Orca
- 1Password

### 1.3 Install Mononoki for WezTerm

1. Download and unzip the [Mononoki 1.6 release archive](https://github.com/madmalik/mononoki/releases/download/1.6/mononoki.zip).
2. In Finder, press **Command-Shift-G** and open `~/Library/Fonts`. Copy the four `.ttf` files from the archive into that folder. You can skip this step if all four are already there.

The [WezTerm config](wezterm/.config/wezterm/wezterm.lua) uses the original `mononoki` family in **Bold** for terminal text and WezTerm’s bundled Nerd Font Symbols for icons.

After stowing the config in Terminal Setup, run `/Applications/WezTerm.app/Contents/MacOS/wezterm ls-fonts`. The **Primary font** section should list `mononoki-Bold.ttf` from `~/Library/Fonts`.

## 2. Terminal Setup

```sh
# Enable keyboard key repetition
defaults write -g ApplePressAndHoldEnabled -bool false

# Install Command Line Tools and wait for completion
xcode-select --install

# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"

# Dotfiles
git clone https://github.com/MohitRane8/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
git submodule update --init --recursive -- zsh tmux

# Install CLI apps
brew bundle install --file=macos/Brewfile --no-upgrade

# Git Setup
git config --global user.name 'Mohit'
git config --global user.email mrane2010@gmail.com

# Sign in as MohitRane8 in your browser before continuing.
gh auth login --hostname github.com --git-protocol https --web
gh auth setup-git --hostname github.com

# Stow
# Preview the links. Back up any local config files Stow reports as conflicts before continuing.
stow --simulate --verbose --no-folding --dir="$HOME/dotfiles" --target="$HOME" zsh zsh-macos tmux lf wezterm vorssaint
# Once the preview succeeds, create the links.
stow --verbose --no-folding --dir="$HOME/dotfiles" --target="$HOME" zsh zsh-macos tmux lf wezterm vorssaint

# Karabiner
# Back up any existing ~/.config/karabiner directory first.
# Stow Karabiner separately so it links the whole directory.
stow --dir="$HOME/dotfiles" --target="$HOME" karabiner
launchctl kickstart -k "gui/$(id -u)/org.pqrs.service.agent.Karabiner-Console-User-Server-v3"

# Open a new terminal. The zsh-macos package puts Homebrew on PATH for login shells.
brew bundle check --file="$HOME/dotfiles/macos/Brewfile"
```

## 3. Updating Vorssaint Settings

After changing settings in Vorssaint, select **Settings → Advanced → Backup → Save to settings file…** before quitting or relaunching the app. This saves a fresh snapshot to `~/.config/vorssaint/settings.plist`, which Stow links to [`vorssaint/.config/vorssaint/settings.plist`](vorssaint/.config/vorssaint/settings.plist) in this repo. At launch, Vorssaint reapplies the values saved in that file.

Review the plist diff before committing and pushing. The snapshot can include personal text snippets. [Vorssaint’s dotfiles guide](https://github.com/vorssaint/vorssaint-utils/blob/main/docs/TROUBLESHOOTING.md#keeping-settings-in-your-dotfiles)
