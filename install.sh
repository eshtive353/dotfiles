#!/usr/bin/env bash
# Bootstrap script for dotfiles.
# Safe to run multiple times (idempotent).
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

info() { printf "\033[1;34m==>\033[0m %s\n" "$1"; }
warn() { printf "\033[1;33m==>\033[0m %s\n" "$1"; }
ok()   { printf "\033[1;32m==>\033[0m %s\n" "$1"; }

symlink() {
  local src="$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    warn "Backing up existing $dst to ${dst}.backup"
    mv "$dst" "${dst}.backup"
  fi
  ln -sf "$src" "$dst"
  ok "Linked $dst -> $src"
}

# ─── 1. Xcode Command Line Tools ─────────────────────────────────────────────
info "Checking Xcode Command Line Tools..."
if ! xcode-select -p &>/dev/null; then
  info "Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "Press any key after Xcode CLI tools have finished installing."
  read -n 1 -s
else
  ok "Xcode CLI tools already installed"
fi

# ─── 2. Homebrew ──────────────────────────────────────────────────────────────
info "Checking Homebrew..."
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  if [[ $(uname -m) == "arm64" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  else
    eval "$(/usr/local/bin/brew shellenv)"
  fi
else
  ok "Homebrew already installed"
fi

# ─── 3. Brew Bundle ──────────────────────────────────────────────────────────
info "Installing packages from Brewfile..."
brew bundle --file="$DOTFILES_DIR/Brewfile" --no-lock

# ─── 4. Oh My Zsh ────────────────────────────────────────────────────────────
info "Checking Oh My Zsh..."
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  info "Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  ok "Oh My Zsh already installed"
fi

# ─── 5. Powerlevel10k ────────────────────────────────────────────────────────
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
info "Checking Powerlevel10k..."
if [ ! -d "$P10K_DIR" ]; then
  info "Installing Powerlevel10k..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
else
  ok "Powerlevel10k already installed"
fi

# ─── 6. Symlink Dotfiles ─────────────────────────────────────────────────────
info "Symlinking dotfiles..."

# Shell
symlink "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
symlink "$DOTFILES_DIR/zsh/.zprofile" "$HOME/.zprofile"
symlink "$DOTFILES_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

# Git
symlink "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
symlink "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.gitignore"

# Neovim (symlink entire directory)
mkdir -p "$HOME/.config"
symlink "$DOTFILES_DIR/nvim" "$HOME/.config/nvim"

# GitHub CLI
mkdir -p "$HOME/.config/gh"
symlink "$DOTFILES_DIR/gh/config.yml" "$HOME/.config/gh/config.yml"

# broot
mkdir -p "$HOME/.config/broot"
symlink "$DOTFILES_DIR/broot/conf.hjson" "$HOME/.config/broot/conf.hjson"
symlink "$DOTFILES_DIR/broot/verbs.hjson" "$HOME/.config/broot/verbs.hjson"

# ─── 7. Git Local Config ─────────────────────────────────────────────────────
if [ ! -f "$HOME/.gitconfig.local" ]; then
  cp "$DOTFILES_DIR/git/.gitconfig.local.example" "$HOME/.gitconfig.local"
  warn "Created ~/.gitconfig.local — please edit with your name and email"
else
  ok "~/.gitconfig.local already exists"
fi

# ─── 8. macOS Defaults (optional) ────────────────────────────────────────────
echo ""
read -p "Apply macOS system defaults? (y/N) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
  bash "$DOTFILES_DIR/macos/defaults.sh"
fi

# ─── Done ─────────────────────────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
ok "Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Edit ~/.gitconfig.local with your name and email"
echo "  2. Restart your terminal (or run: exec zsh)"
echo "  3. Run 'p10k configure' if you want to reconfigure the prompt"
echo "  4. Open nvim — plugins will auto-install via lazy.nvim"
echo "  5. In nvim, run :Mason to verify LSP servers are installing"
echo ""
echo "Optional:"
echo "  • Install Python:  pyenv install 3.12 && pyenv global 3.12"
echo "  • Install Node.js: nvm install --lts && nvm alias default lts/*"
echo "  • Set up AWS CLI:  aws configure sso"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
