# dotfiles

Personal configuration files for WSL, Ubuntu and macOS, managed with **GNU Stow** (config symlinks), **Nix Home Manager** on Linux and **Homebrew** on macOS.

## Quick Start

- [ENVIRONMENT-SETUP.md](ENVIRONMENT-SETUP.md) — workstation installation and usage.
- [MACOS-SETUP.md](MACOS-SETUP.md) — Apple Silicon macOS setup and change inventory.
- [PROJECT-WORKFLOW.md](PROJECT-WORKFLOW.md) — compact AI-assisted project workflow.
- [AGENTS.md](AGENTS.md) — reusable agent-instruction boilerplate.

## Philosophy

The core philosophy of this setup is to achieve a stable, maintainable, and deterministic environment that behaves identically across Windows WSL and native Ubuntu OS. By combining **Nix Home Manager** for reproducible package management and **GNU Stow** for fast, symlink-based dotfile management, this setup guarantees cross-platform consistency without sacrificing developer experience.

## How It Works

- **Nix Home Manager** installs and manages all CLI tools (`flake.nix` + `home.nix`)
- **GNU Stow** symlinks config directories into `$HOME` (e.g., `stow zsh tmux nvim`)
- Same dotfiles repo works identically on WSL and native Ubuntu
- macOS uses the native Zsh and Homebrew with a separate `macos/Brewfile`; it shares compatible Stow configs.

## Repository Layout

```
dotfiles/
├── macos/          # Homebrew package manifest for macOS
├── home-manager/   # Nix flake & package list (stow target)
├── zsh/            # Zsh config (.zshenv, zshrc, aliases, plugins)
├── nvim/           # Neovim config (git submodule)
├── tmux/           # Tmux config + TPM plugins (submodule)
├── lf/             # lf file manager config
├── lazygit/        # Lazygit config
├── htop/           # htop config
├── wezterm/        # WezTerm terminal config
├── icons/          # Mouse cursor theme (Ubuntu GNOME; Bibata Modern Amber)
├── firefox/        # Firefox config
├── scripts/        # Reproducible setup helpers
├── wsl/            # WSL configuration (.wslconfig)
├── ENVIRONMENT-SETUP.md # Full setup & usage guide
├── PROJECT-WORKFLOW.md  # AI-assisted project workflow
├── AGENTS.md       # Reusable agent-instruction boilerplate
└── README.md
```

Each top-level directory mirrors the XDG structure so that `stow <dir>` symlinks it correctly into `~`.
