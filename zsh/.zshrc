# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# ─── Oh My Zsh ────────────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git)
source $ZSH/oh-my-zsh.sh

# ─── Powerlevel10k ────────────────────────────────────────────────────────────
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# ─── Editor ───────────────────────────────────────────────────────────────────
export EDITOR='nvim'
export VISUAL='nvim'

# ─── Modern CLI Tool Integrations ─────────────────────────────────────────────
eval "$(mcfly init zsh)"
source <(fzf --zsh)
eval "$(zoxide init zsh)"

# ─── Modern CLI Aliases ───────────────────────────────────────────────────────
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

# ─── broot ────────────────────────────────────────────────────────────────────
[[ -f "$HOME/.config/broot/launcher/bash/br" ]] && source "$HOME/.config/broot/launcher/bash/br"

# ─── pyenv ────────────────────────────────────────────────────────────────────
if command -v pyenv &>/dev/null; then
  eval "$(pyenv init -)"
fi

# ─── nvm ──────────────────────────────────────────────────────────────────────
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
[ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"

# ─── Go ───────────────────────────────────────────────────────────────────────
export GOPATH="$HOME/go"
export PATH="$GOPATH/bin:$PATH"

# ─── Rust / Cargo ─────────────────────────────────────────────────────────────
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# ─── Google Cloud SDK ─────────────────────────────────────────────────────────
if [ -f '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc' ]; then
  source '/opt/homebrew/share/google-cloud-sdk/path.zsh.inc'
fi
if [ -f '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc' ]; then
  source '/opt/homebrew/share/google-cloud-sdk/completion.zsh.inc'
fi

# ─── PATH ─────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# Increase file descriptor limit (useful for development servers)
ulimit -n 8192

# ─── Local Overrides (not tracked in git) ─────────────────────────────────────
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
