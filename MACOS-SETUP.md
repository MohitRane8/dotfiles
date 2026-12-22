# macOS Setup

Apple Silicon MacBook. Homebrew manages CLI packages and fonts; GNU Stow
links shared configs. Use the built-in macOS Zsh. WSL/Ubuntu continue to use
Nix Home Manager. This is a reproducible package list, not a pinned system
image. Homebrew does not provide transactional rollback.

## Baseline (2026-12-21)

### Preinstalled apps removed manually

- GarageBand
- iMovie
- Pages
- Numbers
- Keynote

These can be reinstalled manually from the Mac App Store. Do not delete
protected macOS apps or disable SIP.

### Additional apps installed manually

- uBlock Origin Lite (Safari extension)
- Firefox
- Handy
- Vorssaint
- Karabiner-Elements
- Nuvio
- ChatGPT
- Grok Build
- Orca
- 1Password
- WezTerm

Reinstall from the original trusted distribution source on a new Mac. Existing
manual apps are not adopted or reinstalled by Homebrew Bundle. The existing
unpatched mononoki font was installed manually; the Brewfile provides Mononoki
Nerd Font as a fallback for fresh setups.

### Commands already run

```sh
defaults write -g ApplePressAndHoldEnabled -bool false
xcode-select --install
# Wait for Command Line Tools installation to finish.
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
brew --version
brew doctor
git config --global user.name 'Mohit'
git config --global user.email '<your Git email>'
```

The Homebrew Git formula was also installed (verified on the baseline machine).
The existing ~/.zprofile can remain in place; once Stow sets ZDOTDIR, the
shared zsh/.config/zsh/.zprofile handles Homebrew on macOS.

## Install shared dotfiles

For an existing Mac with Homebrew and WezTerm installed, use:

```sh
/bin/bash -e <<'MACOS_SETUP'
  cd "$HOME"
  git clone https://github.com/MohitRane8/dotfiles.git dotfiles
  cd dotfiles
  git submodule update --init --recursive -- zsh tmux
  brew bundle install --file=macos/Brewfile --no-upgrade

  # Preserve the existing WezTerm config before linking.
  backup="$HOME/dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
  if [ -f "$HOME/.config/wezterm/wezterm.lua" ] && [ ! -L "$HOME/.config/wezterm/wezterm.lua" ]; then
    mkdir -p "$backup"
    mv "$HOME/.config/wezterm/wezterm.lua" "$backup/wezterm.lua"
    echo "Previous WezTerm config: $backup/wezterm.lua"
  fi

  stow --simulate --verbose --no-folding --target="$HOME" zsh tmux lf wezterm
  stow --verbose --no-folding --target="$HOME" zsh tmux lf wezterm
  brew bundle check --file=macos/Brewfile
MACOS_SETUP
# Open a new terminal when setup completes.
```

The setup clones into ~/dotfiles, installs only the listed Homebrew packages,
and links lf, tmux, WezTerm and Zsh. Existing files are not overwritten by
Stow; resolve unexpected conflicts before rerunning it. The original
WezTerm file is backed up if present. No Nix or Home Manager on macOS.

macOS-specific behavior: WezTerm starts maximized (not in a fullscreen
Space), left Option sends Meta for tmux, and lf uses native trash plus GNU
coreutils for archive sizes. WSL-only clipboard, Beyond Compare and Windows
bookmarks in lf remain WSL-specific. Zsh falls back to system Vim if Neovim
is absent; the `nv` alias still requires Neovim. TPM installs the configured
tmux plugins the first time a shell starts inside tmux.

## Track and review changes

- Add or remove managed packages in [macos/Brewfile](macos/Brewfile)
  before applying with `brew bundle install --file=macos/Brewfile --no-upgrade`.
- Run `brew bundle check --file=macos/Brewfile` to check missing packages.
- Run `brew bundle cleanup --file=macos/Brewfile` to **preview** packages
  outside the manifest; do not pass `--force` blindly.
- Record manual app installations/removals, macOS settings changes and app
  configuration locations in this document. Save portable configs as Stow
  packages when practical.
- Review `git diff` and commit approved config changes. Check
  `brew list --versions`, `brew list --cask`, `ls /Applications ~/Applications`
  and relevant settings before and after agent sessions.
- Avoid running agents with unrestricted host access or granting sudo.
  Require explicit approval for package installs, removals, system setting changes,
  modifications outside the project and changes to the baseline.
- This repository is public. Never commit app databases, passwords, API tokens,
  private browsing data or full preference dumps.

## Restore

- Git history restores tracked configuration files; Stow unlinks/relinks them.
- `defaults delete -g ApplePressAndHoldEnabled` restores the system default for
  press-and-hold. Restart affected applications.
- Homebrew Bundle restores the desired package list, not exact old versions;
  removal and older version recovery need manual review.
- Use Time Machine for macOS-level recovery and data outside Git. Verify that
  backups exist before letting agents modify the host.

## App settings

Record only reviewed, portable settings in this repo. Karabiner configuration
is normally stored at ~/.config/karabiner/karabiner.json; review it before
tracking it. Browser extensions, GUI permissions, Accessibility approvals,
account sign-ins and many app preferences require manual setup. Do not
commit secrets or machine-specific private information.
