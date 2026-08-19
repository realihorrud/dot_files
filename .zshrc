# ==============================================================================
# ~/.zshrc — practical macOS configuration
# Compatible with Apple Silicon and Intel Macs
# ==============================================================================

# Load Homebrew before completion, aliases, and optional tools.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Keep PATH entries unique.
typeset -U path PATH
path=(
  "$HOME/.local/bin"
  "$HOME/bin"
  $path
)

export EDITOR="${EDITOR:-nano}"
export VISUAL="${VISUAL:-$EDITOR}"
export PAGER="${PAGER:-less}"
export LESS="${LESS:--R -F -X}"
export GPG_TTY="${TTY:-$(tty 2>/dev/null)}"

# ------------------------------------------------------------------------------
# History
# ------------------------------------------------------------------------------

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# ------------------------------------------------------------------------------
# Shell behavior
# ------------------------------------------------------------------------------

setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt INTERACTIVE_COMMENTS
setopt NO_CLOBBER
unsetopt BEEP

# NO_CLOBBER protects existing files from accidental `>` overwrites.
# Use `>| file` when you intentionally want to overwrite a file.

# ------------------------------------------------------------------------------
# Completion
# ------------------------------------------------------------------------------

autoload -Uz compinit
compinit -d "$HOME/.zcompdump"

zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' matcher-list \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-]=* r:|=*'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zsh/cache"

# ------------------------------------------------------------------------------
# Keyboard shortcuts
# ------------------------------------------------------------------------------

bindkey -e
bindkey '^R' history-incremental-search-backward
bindkey '^[[A' history-beginning-search-backward
bindkey '^[[B' history-beginning-search-forward

[[ -n "${terminfo[kcuu1]}" ]] &&
  bindkey "${terminfo[kcuu1]}" history-beginning-search-backward

[[ -n "${terminfo[kcud1]}" ]] &&
  bindkey "${terminfo[kcud1]}" history-beginning-search-forward

# ------------------------------------------------------------------------------
# Prompt with Git branch and repository state
# ------------------------------------------------------------------------------

autoload -Uz vcs_info add-zsh-hook

zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' stagedstr '%F{green}+%f'
zstyle ':vcs_info:git:*' unstagedstr '%F{red}*%f'
zstyle ':vcs_info:git:*' formats ' %F{yellow}git:(%b)%f%c%u'
zstyle ':vcs_info:git:*' actionformats ' %F{yellow}git:(%b|%a)%f%c%u'

add-zsh-hook precmd vcs_info

setopt PROMPT_SUBST

PROMPT='%F{cyan}%n%f %F{blue}%~%f${vcs_info_msg_0_}
%F{magenta}❯%f '

RPROMPT='%(?..%F{red}exit:%?%f)'

# ------------------------------------------------------------------------------
# General aliases
# ------------------------------------------------------------------------------

alias reload='source "$HOME/.zshrc"'
alias zshconfig='${EDITOR:-nano} "$HOME/.zshrc"'

alias cls='clear'
alias c='clear'

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias -- -='cd -'

alias ls='ls -G'
alias l='ls -lahG'
alias ll='ls -lhG'
alias la='ls -lahG'

alias md='mkdir -p'

alias o='open .'
alias copy='pbcopy'
alias paste='pbpaste'

alias showfiles='defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder'
alias hidefiles='defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder'
alias flushdns='sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder'

# ------------------------------------------------------------------------------
# Git aliases
# ------------------------------------------------------------------------------

alias g='git'

# Status
alias gs='git status --short --branch'
alias gst='git status'

# Add
alias ga='git add'
alias gaa='git add --all'
alias gap='git add --patch'

# Commit
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gcan='git commit --amend --no-edit'

# Checkout and switch
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gswc='git switch -c'

# Branches
alias gb='git branch'
alias gba='git branch --all'
alias gbd='git branch --delete'

# Changes
alias gd='git diff'
alias gds='git diff --staged'
alias gdw='git diff --word-diff'

# History
alias gl='git log --oneline --decorate -20'
alias gla='git log --oneline --decorate --all -30'
alias glg='git log --graph --oneline --decorate --all'
alias glast='git log -1 HEAD --stat'

# Fetch, pull and push
alias gf='git fetch'
alias gfa='git fetch --all --prune'
alias gp='git push'
alias gpu='git push --set-upstream origin HEAD'
alias gpl='git pull'
alias gup='git pull --rebase --autostash'

# Remotes and rebase
alias gr='git remote'
alias grv='git remote -v'
alias gra='git remote add'

alias grb='git rebase'
alias grbi='git rebase --interactive'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'

# Restore
alias grs='git restore'
alias grss='git restore --staged'

# Stash
alias gstash='git stash push'
alias gstashm='git stash push -m'
alias gstl='git stash list'
alias gstp='git stash pop'

# Other
alias gtag='git tag'
alias gtags='git tag --sort=-version:refname'
alias gblame='git blame'

# ------------------------------------------------------------------------------
# Useful functions
# ------------------------------------------------------------------------------

# Create a directory and enter it.
mkcd() {
  [[ -n "$1" ]] || {
    echo 'Usage: mkcd <directory>'
    return 1
  }

  mkdir -p -- "$1" && cd -- "$1"
}

# Jump to the root of the current Git repository.
groot() {
  local root

  root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
    echo 'Not inside a Git repository.' >&2
    return 1
  }

  cd -- "$root"
}

# Open the current GitHub or GitLab repository in a browser.
gopen() {
  local url

  url="$(git remote get-url origin 2>/dev/null)" || {
    echo 'No origin remote found.' >&2
    return 1
  }

  url="${url%.git}"
  url="${url/git@github.com:/https:\/\/github.com\/}"
  url="${url/git@gitlab.com:/https:\/\/gitlab.com\/}"
  url="${url/ssh:\/\/git@github.com\//https:\/\/github.com\/}"
  url="${url/ssh:\/\/git@gitlab.com\//https:\/\/gitlab.com\/}"

  open "$url"
}

# List processes listening on TCP ports.
ports() {
  lsof -nP -iTCP -sTCP:LISTEN
}

# ------------------------------------------------------------------------------
# Optional tools — loaded only when already installed
# ------------------------------------------------------------------------------

# fzf: fuzzy history and file search.
for fzf_dir in \
  /opt/homebrew/opt/fzf/shell \
  /usr/local/opt/fzf/shell
do
  [[ -r "$fzf_dir/completion.zsh" ]] &&
    source "$fzf_dir/completion.zsh"

  [[ -r "$fzf_dir/key-bindings.zsh" ]] &&
    source "$fzf_dir/key-bindings.zsh"
done

unset fzf_dir

# zoxide: smarter `cd`; use `z folder-name`.
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# direnv: automatically load project environment variables.
(( $+commands[direnv] )) && eval "$(direnv hook zsh)"

# mise: language and runtime version manager.
(( $+commands[mise] )) && eval "$(mise activate zsh)"

# Autosuggestions.
# Install with: brew install zsh-autosuggestions

for autosuggest_file in \
  /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  /usr/local/share/zsh-autosuggestions/zsh-autosuggestions.zsh
do
  [[ -r "$autosuggest_file" ]] &&
    source "$autosuggest_file" &&
    break
done

unset autosuggest_file

# Put machine-specific settings and secrets in ~/.zshrc.local.
# Recommended permissions: chmod 600 ~/.zshrc.local

[[ -r "$HOME/.zshrc.local" ]] &&
  source "$HOME/.zshrc.local"

# Syntax highlighting must be loaded last.
# Install with: brew install zsh-syntax-highlighting

for highlighting_file in \
  /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
  /usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
  [[ -r "$highlighting_file" ]] &&
    source "$highlighting_file" &&
    break
done

unset highlighting_file

