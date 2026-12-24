# macOS Setup

Set up an Apple Silicon Mac with the built-in Zsh, Homebrew, and GNU Stow.

## Contents

- [GUI Apps Setup](#1-gui-apps-setup)
  - [Uninstall preinstalled apps](#11-uninstall-preinstalled-apps)
  - [Install apps manually](#12-install-apps-manually)
  - [Install Mononoki for WezTerm](#13-install-mononoki-for-wezterm)
- [Terminal Setup](#2-terminal-setup)
- [Homebrew Upgrades and Rollback](#3-homebrew-upgrades-and-rollback)
  - [Upgrade packages](#upgrade-packages)
  - [Roll back a formula](#roll-back-a-formula)
- [Updating Vorssaint Settings](#4-updating-vorssaint-settings)
- [Data to back up before moving to a new Mac](#5-data-to-back-up-before-moving-to-a-new-mac)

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
- KDE Connect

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

# Bootstrap the public dotfiles repo before GitHub CLI is installed.
git clone https://github.com/MohitRane8/dotfiles.git "$HOME/dotfiles"
cd "$HOME/dotfiles"
git submodule update --init --recursive -- zsh tmux

# Install or upgrade CLI tools to the latest versions available from Homebrew
brew update
brew bundle install --upgrade --file=macos/Brewfile

# Git Setup
git config --global user.name 'Mohit'
git config --global user.email 'YOUR_EMAIL'

# Sign in as MohitRane8 and follow the prompts to set up an SSH key.
gh auth login --hostname github.com --git-protocol ssh --web

# Confirm GitHub greets you as MohitRane8. This test exits with status 1 on success.
ssh -T git@github.com
# After verifying the greeting, switch the dotfiles remote.
git -C "$HOME/dotfiles" remote set-url origin git@github.com:MohitRane8/dotfiles.git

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

If SSH prompts you to trust the host on the first connection, compare the fingerprint with [GitHub's published SSH fingerprints](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) before accepting.

## 3. Homebrew Upgrades and Rollback

### Upgrade packages

Homebrew normally removes old formula versions after an upgrade. Save a dated inventory before upgrading so you have the exact installed versions if you need to roll back. [Homebrew FAQ](https://docs.brew.sh/FAQ#how-do-i-keep-old-versions-of-a-formula-when-upgrading)

```sh
mkdir -p "$HOME/Documents/Homebrew"
brew list --versions > "$HOME/Documents/Homebrew/versions-$(date +%Y%m%d-%H%M%S).txt"
brew update
brew upgrade --dry-run
```

Run `brew upgrade` to apply the reviewed upgrades. When upgrading a single formula, skip automatic cleanup for that run to keep the previous copy while you test. [Homebrew upgrade reference](https://docs.brew.sh/Manpage#upgrade-options-installed_formula-installed_cask-)

```sh
# Replace tmux with the formula you want to upgrade.
HOMEBREW_NO_INSTALL_CLEANUP=1 brew upgrade tmux
```

Test the upgraded tool before running `brew cleanup` or another upgrade that could remove the retained copy.

### Roll back a formula

Find the previous version in the dated inventory. If Homebrew still has that version installed, run its executable directly from the Cellar. The older binary still needs compatible runtime libraries.

```sh
# Example for tmux. Set the recorded version and adjust the formula and executable names as needed.
old_version=RECORDED_VERSION
"$(brew --cellar tmux)/$old_version/bin/tmux" -V
```

If the retained copy is gone or no longer runs, try `brew version-install "tmux@$old_version"` to install the older release from a personal tap. Replace `tmux` with the formula you want to roll back, and use the release version without any Homebrew revision suffix such as `_1`. Use the installed formula name shown by Homebrew with `brew --prefix` to locate its `bin` directory. Older formulae may need fixes to build on current macOS. Restore app data separately from a backup if an upgrade changed its format. [Homebrew formula versions](https://docs.brew.sh/Versions)

## 4. Updating Vorssaint Settings

After changing settings in Vorssaint, select **Settings → Advanced → Backup → Save to settings file…** before quitting or relaunching the app. This saves a fresh snapshot to `~/.config/vorssaint/settings.plist`, which Stow links to [`vorssaint/.config/vorssaint/settings.plist`](vorssaint/.config/vorssaint/settings.plist) in this repo. At launch, Vorssaint reapplies the values saved in that file.

Review the plist diff before committing and pushing. The snapshot can include personal text snippets. [Vorssaint’s dotfiles guide](https://github.com/vorssaint/vorssaint-utils/blob/main/docs/TROUBLESHOOTING.md#keeping-settings-in-your-dotfiles)

## 5. Data to back up before moving to a new Mac

Back up the local data you want to carry over alongside the dotfiles.

- `~/.atuin/` for Atuin shell history.
- `~/.local/share/zsh/history` for Zsh’s own history.
- `~/orca/` for Orca projects and workspaces. Save any uncommitted work before moving.
- `~/.codex/config.toml` and `~/.codex/sessions/` for local Codex settings and session history.
