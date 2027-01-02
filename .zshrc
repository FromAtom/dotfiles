# ==============================================================================
# 1. Environment & PATH
# ==============================================================================

typeset -U path PATH
typeset -U fpath FPATH

# Locale
export LANG=ja_JP.UTF-8
case ${UID} in
  0)
    LANG=C
    ;;
esac

# Homebrew
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# mise
export PATH="$HOME/.local/bin:$PATH"
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# git diff-highlight
[ -d "${HOMEBREW_PREFIX:-/opt/homebrew}/share/git-core/contrib/diff-highlight" ] && \
  export PATH="$PATH:${HOMEBREW_PREFIX:-/opt/homebrew}/share/git-core/contrib/diff-highlight"

# pnpm
export PNPM_HOME="$HOME/Library/pnpm"
[ -d "$PNPM_HOME" ] && export PATH="$PNPM_HOME:$PATH"
[ -d "$PNPM_HOME/bin" ] && export PATH="$PNPM_HOME/bin:$PATH"

# Antigravity
[ -d "$HOME/.antigravity-ide/antigravity-ide/bin" ] && \
  export PATH="$HOME/.antigravity-ide/antigravity-ide/bin:$PATH"

# Cargo
[ -d "$HOME/.cargo/bin" ] && export PATH="$HOME/.cargo/bin:$PATH"

# Google Cloud SDK PATH
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/google-cloud-sdk/path.zsh.inc" ] && \
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/google-cloud-sdk/path.zsh.inc"

# Telemetry (modern-web-guidance)
export DISABLE_TELEMETRY=1

# ==============================================================================
# 2. Zsh Options & History
# ==============================================================================

setopt auto_cd              # auto change directory
setopt auto_pushd           # auto directory pushd (cd -[tab])
setopt correct              # command correct edition before completion
setopt list_packed          # compact complete list display
setopt noautoremoveslash    # do not remove postfix slash of command line
setopt nolistbeep           # no beep sound when complete list displayed
setopt interactivecomments  # allow comments in interactive shell

HISTFILE=${HOME}/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt hist_ignore_dups     # ignore duplicate command history entries
setopt share_history        # share command history across sessions

# ==============================================================================
# 3. Completion & cdr
# ==============================================================================

[ -d "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-completions" ] && \
  fpath=("${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-completions" $fpath)

autoload -Uz compinit && compinit

# Google Cloud SDK completion (after compinit)
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/google-cloud-sdk/completion.zsh.inc" ] && \
  source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/google-cloud-sdk/completion.zsh.inc"

# cdr
autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
add-zsh-hook chpwd chpwd_recent_dirs
zstyle ':chpwd:*' recent-dirs-max 5000
zstyle ':chpwd:*' recent-dirs-default yes
zstyle ':completion:*' recent-dirs-insert both

# ==============================================================================
# 4. Keybinds & Peco
# ==============================================================================

# Emacs-like keybinds
bindkey -e
bindkey "^[[1~" beginning-of-line  # Home
bindkey "^[[4~" end-of-line        # End
bindkey "^[[3~" delete-char        # Del

# Historical backward/forward search with linehead string (^P/^N)
autoload -Uz history-search-end
zle -N history-beginning-search-backward-end history-search-end
zle -N history-beginning-search-forward-end history-search-end
bindkey "^p" history-beginning-search-backward-end
bindkey "^n" history-beginning-search-forward-end
bindkey "\\ep" history-beginning-search-backward-end
bindkey "\\en" history-beginning-search-forward-end

# Reverse menu completion (Shift-Tab)
bindkey "\e[Z" reverse-menu-complete

# Peco sources & keybinds (after bindkey -e)
for f (~/.zsh/peco-sources/*(N)) source "${f}"
bindkey '^r' peco-select-history
bindkey '^u' peco-cdr
bindkey "^g^a" peco-select-git-add
bindkey "^g^b" peco-git-recent-branches
bindkey "^g^b^a" peco-git-recent-all-branches
bindkey "^h" peco-select-ssh
bindkey "^g^p" peco-checkout-pull-request
bindkey "^g^g" ghq-select-repository

# ==============================================================================
# 5. Pager (less)
# ==============================================================================

export LESS='-R'
(( $+commands[src-hilite-lesspipe.sh] )) && \
  export LESSOPEN="| $commands[src-hilite-lesspipe.sh] %s"

# ==============================================================================
# 6. Functions & Aliases
# ==============================================================================

# cd to git repository root
function groot() {
  local root
  root="$(git rev-parse --show-toplevel 2>/dev/null)" || return 1
  cd -- "${root}/${1:-}"
}

alias gignore='gibo list | sort | peco | xargs gibo dump'
alias j="jobs -l"

case "${OSTYPE}" in
  freebsd*)
    alias ls="ls -G -w"
    ;;
  darwin*)
    if (( $+commands[eza] )); then
      alias ls="eza --icons"
    else
      alias ls="ls -G -w"
    fi
    ;;
  linux*)
    alias ls="ls --color"
    ;;
esac

alias la="ls -a"
alias ll="ls -l"
alias lla="ls -la"
alias lal="ls -la"
alias du="du -h"
alias df="df -h"
alias g='git'
alias be='bundle exec'
alias xc='xed .'

# ==============================================================================
# 7. Prompt
# ==============================================================================

(( $+commands[starship] )) && eval "$(starship init zsh)"

# ==============================================================================
# 8. Local Overrides & Syntax Highlighting
# ==============================================================================

[ -f "${HOME}/.zshrc.local" ] && source "${HOME}/.zshrc.local"
[ -f /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ] && \
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ==============================================================================
# 9. Safe Chain (must be at the very end for `safe-chain setup` idempotency)
# ==============================================================================

[ -f ~/.safe-chain/scripts/init-posix.sh ] || \
  echo "[safe-chain] 未セットアップです。初回のみ \`safe-chain setup\` を実行してください。" >&2
source /Users/fromatom/.safe-chain/scripts/init-posix.sh # Safe-chain Zsh initialization script
