# Eric's macOS Development Setup

Personal dotfiles and setup guide for bootstrapping a new Mac for development.

## Quick Start

```bash
git clone https://github.com/eshtivelberg/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

The install script is idempotent — safe to run multiple times.

---

## Table of Contents

1. [Initial macOS Setup](#1-initial-macos-setup)
2. [Xcode Command Line Tools](#2-xcode-command-line-tools)
3. [Homebrew](#3-homebrew)
4. [Shell (Zsh + Oh My Zsh + Powerlevel10k)](#4-shell)
5. [Terminal (iTerm2)](#5-terminal)
6. [Git](#6-git)
7. [Neovim](#7-neovim)
8. [Language Runtimes](#8-language-runtimes)
9. [Cloud & Infrastructure Tools](#9-cloud--infrastructure-tools)
10. [Modern CLI Replacements](#10-modern-cli-replacements)
11. [Optional Apps](#11-optional-apps)

---

## 1. Initial macOS Setup

Run the macOS defaults script to configure System Preferences:

```bash
./macos/defaults.sh
```

This sets:
- **Finder**: Show file extensions, path bar, status bar; search current folder by default
- **Dock**: Auto-hide, no recent apps, 48px tile size
- **Keyboard**: Fast key repeat (2) and short initial delay (15), disable press-and-hold
- **Trackpad**: Tap to click
- **Screenshots**: Save to `~/screenshots`, PNG format, no window shadows

A restart or logout may be required for all changes to take effect.

---

## 2. Xcode Command Line Tools

Required for git, compilers, and many Homebrew packages:

```bash
xcode-select --install
```

The install script handles this automatically.

---

## 3. Homebrew

[Homebrew](https://brew.sh/) is the macOS package manager.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

After installation, install all packages from the Brewfile:

```bash
brew bundle --file=./Brewfile
```

The Brewfile includes core tools, modern CLI replacements, language runtimes, infrastructure tools, GUI apps, and Nerd Fonts.

---

## 4. Shell

### Oh My Zsh

```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

### Powerlevel10k Theme

```bash
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git \
  ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k
```

The included `.p10k.zsh` provides a rainbow style, 2-line prompt with dotted connector and full frame. To reconfigure:

```bash
p10k configure
```

### Shell Config

The `.zshrc` includes:
- Oh My Zsh with git plugin
- Powerlevel10k instant prompt
- Modern CLI aliases (see [section 10](#10-modern-cli-replacements))
- Tool integrations: pyenv, nvm, zoxide, fzf, mcfly, broot, gcloud
- `$EDITOR` and `$VISUAL` set to `nvim`
- Local overrides via `~/.zshrc.local` (not tracked in git)

### Local Overrides

For machine-specific settings (company VPN, extra aliases, etc.), create `~/.zshrc.local`:

```bash
# Example: company-specific aliases
alias vpn="sudo openconnect vpn.company.com"
```

---

## 5. Terminal

### iTerm2

Installed via Brewfile. Recommended setup:

1. Set font to **MesloLGS NF** (installed via Brewfile Nerd Fonts) — required for Powerlevel10k icons
2. Go to Preferences > Profiles > Text > Font and select "MesloLGS NF"
3. Set font size to 13-14pt
4. Enable "Use built-in Powerline glyphs"

### Alternative Fonts

- **FiraCode Nerd Font** — popular ligature font
- **JetBrains Mono Nerd Font** — clean and readable

All three are installed by the Brewfile.

---

## 6. Git

### Configuration

The `.gitconfig` uses `[include]` to load machine-specific settings. After running the install script:

```bash
# Edit with your work email
nvim ~/.gitconfig.local
```

Example `~/.gitconfig.local`:
```ini
[user]
    email = your.email@company.com
```

### Git Workflow

This setup uses a "commit often, clean up before PR" workflow:

```bash
# During development — create timestamped WIP commits
git wip                    # Stages tracked changes + commits with timestamp

# Ready for PR — clean up commit history
git rmain                  # Interactive rebase from main branch point
# Squash WIP commits into logical, functional commits

# Push
git push --force-with-lease
```

### Key Aliases

| Alias | Command | Description |
|-------|---------|-------------|
| `git st` | `status -sb` | Short status |
| `git co` | `checkout` | Checkout |
| `git ci` | `commit --verbose` | Commit with diff |
| `git ca` | `commit --amend --reuse-message=HEAD` | Amend without editing |
| `git wip` | add -u + commit with timestamp | WIP commit |
| `git r` | rebase -i from master | Interactive rebase |
| `git rmain` | rebase -i from main | Interactive rebase |
| `git one` | `log --oneline` | Compact log |
| `git ga` | `log --graph --branches --tags --remotes` | Graph log |
| `git wd` | `diff --word-diff` | Word diff |
| `git diffo` | diff vs origin branch | Diff against remote |

### git-delta

Diffs use [delta](https://github.com/dandavison/delta) for syntax-highlighted, side-by-side output. This is configured in `.gitconfig`:

```ini
[core]
    pager = delta
[interactive]
    diffFilter = delta --color-only
[delta]
    navigate = true
    side-by-side = true
    line-numbers = true
```

---

## 7. Neovim

Standalone Neovim configuration (no NvChad dependency). Uses [lazy.nvim](https://github.com/folke/lazy.nvim) as the plugin manager.

### First Launch

On first open, lazy.nvim will automatically install all plugins. Then:

```bash
nvim
# Plugins install automatically
# Run :Mason to see LSP server installation progress
# Run :checkhealth to verify everything is working
```

### Features

- **23 LSP servers** auto-installed via Mason (Python, Go, TypeScript, Terraform, Docker, Ansible, Bash, Lua, HTML/CSS, JSON, YAML, and more)
- **Completion** via nvim-cmp (LSP, snippets, buffer, path)
- **Syntax highlighting** via Treesitter (auto-installs parsers)
- **Fuzzy finding** via Telescope (`<Space>ff` files, `<Space>fg` grep, `<Space>fb` buffers)
- **File explorer** via nvim-tree (`Ctrl-n` to toggle)
- **Formatting** via conform.nvim (stylua, prettier, ruff, gofmt, rustfmt, shfmt, terraform_fmt)
- **Linting** via nvim-lint (ruff, eslint, golangci-lint, shellcheck, hadolint, yamllint, tflint)
- **Git integration** via gitsigns (inline blame, hunk staging, diff)
- **Debugging** via nvim-dap with UI, Python, and Go adapters
- **GitHub Copilot** with `Ctrl-J` to accept suggestions
- **Theme**: Catppuccin Mocha (tokyonight available as commented alternative)

### Key Mappings

Leader key: `Space`

| Key | Mode | Action |
|-----|------|--------|
| `;` | Normal | Enter command mode (instead of `:`) |
| `jk` | Insert | Exit insert mode (instead of `Esc`) |
| `Ctrl-s` | Any | Save file |
| `Ctrl-h/j/k/l` | Normal | Navigate windows |
| `Shift-h/l` | Normal | Previous/next buffer |
| `Space ff` | Normal | Find files (Telescope) |
| `Space fg` | Normal | Live grep (Telescope) |
| `Space fb` | Normal | Buffers (Telescope) |
| `Space fo` | Normal | Recent files |
| `Ctrl-n` | Normal | Toggle file explorer |
| `Space e` | Normal | Focus file explorer |
| `gd` | Normal | Go to definition |
| `gr` | Normal | Show references |
| `K` | Normal | Hover docs |
| `Space la` | Normal | Code action |
| `Space lr` | Normal | Rename symbol |
| `Space cf` | Normal | Format buffer |
| `Space db` | Normal | Toggle breakpoint |
| `Space dc` | Normal | Debug continue |
| `Space du` | Normal | Toggle debug UI |
| `]c` / `[c` | Normal | Next/prev git hunk |
| `Space gs` | Normal | Stage hunk |
| `Space gb` | Normal | Git blame line |

### Config Structure

```
nvim/
├── init.lua                    # Entry point
├── .stylua.toml                # Lua formatter config
└── lua/
    ├── config/
    │   ├── lazy.lua            # Plugin manager bootstrap
    │   ├── options.lua         # Editor options
    │   ├── keymaps.lua         # Key mappings
    │   └── autocmds.lua        # Autocommands
    └── plugins/
        ├── lsp.lua             # LSP + Mason (23 servers)
        ├── cmp.lua             # Completion engine
        ├── treesitter.lua      # Syntax highlighting
        ├── telescope.lua       # Fuzzy finder
        ├── ui.lua              # Theme, statusline, bufferline, file explorer
        ├── editor.lua          # Autopairs, which-key, todo-comments
        ├── git.lua             # Gitsigns
        ├── format.lua          # Formatting + linting
        ├── dap.lua             # Debugging
        └── copilot.lua         # GitHub Copilot
```

### Enabling Format on Save

In `nvim/lua/plugins/format.lua`, uncomment the `format_on_save` block:

```lua
format_on_save = {
  timeout_ms = 500,
  lsp_fallback = true,
},
```

---

## 8. Language Runtimes

### Python (pyenv)

```bash
# List available versions
pyenv install --list | grep '^\s*3\.'

# Install and set global
pyenv install 3.12
pyenv global 3.12

# Verify
python --version
```

### Node.js (nvm)

```bash
# Install LTS
nvm install --lts
nvm alias default lts/*

# Verify
node --version
npm --version
```

### Go

Installed via Homebrew. Add to PATH (already in `.zshrc`):

```bash
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"
```

### Rust

Installed via Homebrew. For full toolchain management, use rustup:

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

---

## 9. Cloud & Infrastructure Tools

### AWS CLI

```bash
# Configure SSO (replace with your org's SSO start URL)
aws configure sso
```

### Google Cloud SDK

Installed via Homebrew cask. Initialize:

```bash
gcloud init
gcloud auth login
gcloud auth application-default login
```

### Kubernetes

kubectl is installed via Homebrew. Cluster contexts are managed per-job:

```bash
# View contexts
kubectl config get-contexts

# Switch context
kubectl config use-context <context-name>
```

### Terraform

Uses [tfenv](https://github.com/tfutils/tfenv) for version management:

```bash
# Install latest
tfenv install latest

# Install specific version
tfenv install 1.7.0

# Set version
tfenv use 1.7.0
```

### Pulumi

```bash
pulumi login
pulumi new <template>
```

---

## 10. Modern CLI Replacements

One of the best upgrades to a terminal workflow is replacing classic Unix tools with modern alternatives. These provide better output formatting, colors, speed, and ergonomics.

All tools below are installed via the Brewfile.

### Quick Reference

| Classic | Modern | Alias | What It Does |
|---------|--------|-------|--------------|
| `ls` | [lsd](https://github.com/lsd-rs/lsd) | `ls`, `ll`, `la`, `lt` | LS with colors, icons, tree view |
| `cat` | [bat](https://github.com/sharkdp/bat) | `cat` | Syntax highlighting, line numbers, git integration |
| `du` | [dust](https://github.com/bootandy/dust) | `du` | Intuitive disk usage with visual bars |
| `df` | [duf](https://github.com/muesli/duf) | `df` | Disk free with colored table output |
| `find` | [fd](https://github.com/sharkdp/fd) | `find`, `fd` | Simpler syntax, respects .gitignore, fast |
| `grep` | [ripgrep](https://github.com/BurntSushi/ripgrep) | `grep`, `rg` | Fast regex search, respects .gitignore |
| `cd` | [zoxide](https://github.com/ajeetdsouza/zoxide) | `cd` (via `z`) | Frecency-based directory jumping |
| `curl` | [curlie](https://github.com/rs/curlie) | `curl` | curl with httpie-like formatting |
| `ps` | [procs](https://github.com/dalance/procs) | `ps` | Colored, searchable process viewer |
| `history` | [mcfly](https://github.com/cantino/mcfly) | Ctrl-R | AI-powered shell history search |
| `diff` | [delta](https://github.com/dandavison/delta) | git pager | Syntax-highlighted git diffs, side-by-side |
| `top` | [bottom](https://github.com/ClementTsang/bottom) | `top`, `btm` | Graphical system monitor |
| `sed` | [sd](https://github.com/chmln/sd) | `sed`, `sd` | Simpler find-and-replace syntax |
| `man` | [tldr](https://github.com/tldr-pages/tlrc) | `man`, `tldr` | Community-maintained simplified man pages |
| `git` (UI) | [lazygit](https://github.com/jesseduffield/lazygit) | `lazygit` | Full terminal UI for git |
| `ls` (alt) | [eza](https://github.com/eza-community/eza) | — | Modern exa fork with git integration |
| `ping` | [gping](https://github.com/orf/gping) | `ping`, `gping` | Ping with real-time graph |
| `time` | [hyperfine](https://github.com/sharkdp/hyperfine) | `hyperfine` | Benchmarking with warmup, statistics |
| `dig` | [doggo](https://github.com/mr-karan/doggo) | `dig`, `doggo` | Modern DNS client with colors |
| `httpie` | [xh](https://github.com/ducaale/xh) | `http`, `https`, `xh` | Fast HTTP client (httpie-compatible) |
| fuzzy find | [fzf](https://github.com/junegunn/fzf) | Ctrl-R, Ctrl-T | General-purpose fuzzy finder |
| file browse | [broot](https://github.com/Canop/broot) | `br` | Interactive tree explorer |

### Shell Aliases (from .zshrc)

```bash
alias vi="nvim"
alias ll="lsd -l"
alias ls="lsd"
alias la="lsd -la"
alias lt="lsd --tree"
alias du="dust"
alias df="duf"
alias ack="ag"
alias cd="z"
alias curl="curlie"
alias ps="procs"
alias cat="bat"
alias find="fd"
alias grep="rg"
alias sed="sd"
alias dig="doggo"
alias ping="gping"
alias top="btm"
alias man="tldr"
alias http="xh"
alias https="xh --https"
```

### Tool Highlights

#### bat — Better `cat`

```bash
# Syntax-highlighted file viewing
bat README.md

# Show diff context
bat --diff file.py

# Use as a pager for other tools
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
```

#### fd — Better `find`

```bash
# Find files by name
fd "*.py"

# Find and execute
fd -e go -x wc -l

# Respects .gitignore by default
fd pattern
```

#### ripgrep — Better `grep`

```bash
# Search for pattern
rg "TODO"

# Search specific file types
rg "import" --type py

# Search with context
rg -C 3 "error"
```

#### zoxide — Better `cd`

```bash
# Jump to a frequently visited directory
z project      # Jumps to ~/Workspace/project (or closest match)
z doc          # Jumps to ~/Documents
zi             # Interactive selection with fzf
```

#### delta — Better `diff`

Configured as the git pager automatically. Features:
- Syntax highlighting in diffs
- Side-by-side view
- Line numbers
- Navigate between files with `n`/`N`

#### lazygit — Git Terminal UI

```bash
lazygit
```

Full-featured git UI in the terminal: staging, committing, rebasing, merging, branch management, and log viewing.

#### sd — Better `sed`

```bash
# Simple string replacement
sd 'old' 'new' file.txt

# Regex replacement
sd 'fn (\w+)' 'fn new_$1' *.rs

# No need for escaped delimiters
sd 'http://example.com' 'https://example.com' config.yml
```

#### bottom — Better `top`

```bash
btm
```

Graphical system monitor with CPU, memory, network, disk, and process views.

#### hyperfine — Benchmarking

```bash
# Benchmark a command
hyperfine 'fd . /usr' 'find /usr'

# With warmup runs
hyperfine --warmup 3 'cargo build'
```

---

## 11. Optional Apps

These are installed via the Brewfile casks:

- **Alfred** — Spotlight replacement / productivity launcher
- **1Password CLI** — `op` command for secrets management
- **Visual Studio Code** — Secondary editor

### Additional apps to install manually:

- **Rectangle** — Window management (free, open source)
- **Raycast** — Alternative to Alfred
- **Obsidian** — Note taking
- **Notion** — Team docs

---

## Repository Layout

```
dotfiles/
├── README.md              # This file
├── install.sh             # Bootstrap script
├── Brewfile               # Homebrew packages
├── macos/
│   └── defaults.sh        # macOS system preferences
├── zsh/
│   ├── .zshrc             # Shell config
│   ├── .zprofile          # Homebrew init
│   └── .p10k.zsh          # Powerlevel10k theme
├── git/
│   ├── .gitconfig         # Git config with aliases
│   ├── .gitconfig.local.example
│   └── .gitignore_global  # Global gitignore
├── nvim/                   # Neovim config (see section 7)
│   ├── init.lua
│   └── lua/...
├── gh/
│   └── config.yml         # GitHub CLI
└── broot/
    ├── conf.hjson          # broot config
    └── verbs.hjson         # broot verbs
```

---

## Maintenance

```bash
# Update Homebrew packages
brew update && brew upgrade

# Update Neovim plugins (inside nvim)
:Lazy update

# Update LSP servers (inside nvim)
:Mason

# Update Oh My Zsh
omz update

# Update Powerlevel10k
git -C ${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k pull
```
