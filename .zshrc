# Lightweight zsh setup (no oh-my-zsh)
export EDITOR=nano VISUAL=nano
export LC_CTYPE=en_US.UTF-8
export COLORTERM=truecolor

# History
HISTFILE=~/.zsh_history
HISTSIZE=5000
SAVEHIST=5000
setopt HIST_IGNORE_DUPS HIST_IGNORE_SPACE SHARE_HISTORY INC_APPEND_HISTORY

# Behaviour
setopt AUTO_CD INTERACTIVE_COMMENTS PROMPT_SUBST
unsetopt AUTOPUSHD

# Completion (case-insensitive, cached dump)
autoload -Uz compinit
compinit -C -d ~/.cache/zcompdump
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Git prompt: branch, ahead/behind and status symbols
# ●staged ✚changed ✖deleted …untracked ⚑stash ✔clean ↑ahead ↓behind
git_prompt() {
  local out branch ab a=0 b=0 staged=0 changed=0 deleted=0 untracked=0 line
  out=$(git status --porcelain=v1 -b 2>/dev/null) || return
  local -a lines=("${(@f)out}")
  branch=${lines[1]#\#\# }
  ab=${branch#*\[}; [[ $ab != $branch ]] && { [[ $ab =~ 'ahead ([0-9]+)' ]] && a=$match[1]; [[ $ab =~ 'behind ([0-9]+)' ]] && b=$match[1]; }
  branch=${branch%%...*}; branch=${branch%% *}
  for line in "${(@)lines[2,-1]}"; do
    case ${line:0:2} in
      '??') ((untracked++)) ;;
      *) [[ ${line:0:1} == [MARC] ]] && ((staged++))
         [[ ${line:1:1} == M ]] && ((changed++))
         [[ ${line:0:1} == D || ${line:1:1} == D ]] && ((deleted++)) ;;
    esac
  done
  local s=" %F{yellow}($branch"
  ((b)) && s+=" %F{red}↓$b"
  ((a)) && s+=" %F{green}↑$a"
  ((staged)) && s+=" %F{green}●$staged"
  ((changed)) && s+=" %F{red}✚$changed"
  ((deleted)) && s+=" %F{red}✖$deleted"
  ((untracked)) && s+=" %F{cyan}…$untracked"
  [[ -n $(git stash list 2>/dev/null | head -1) ]] && s+=" %F{blue}⚑"
  ((staged+changed+deleted+untracked)) || s+=" %F{green}✔"
  print -n "$s%F{yellow})%f"
}
precmd() { GIT_INFO=$(git_prompt) }
PROMPT='%F{green}%n@%m%f %F{cyan}%~%f${GIT_INFO}
%(?.%F{green}.%F{red})❯%f '

# Aliases
alias ls='ls --color=auto'
alias l='ls -lah'
alias la='ls -A'
alias ll='ls -lah'
alias lsa='ls -lah'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias md='mkdir -p'
alias h='history'
alias _='sudo'

# Git
alias gitst='git status'
alias gitl="git log --graph --pretty=format:'%C(bold red)%h%C(reset) -%C(bold yellow)%d%C(reset) %C(white)%s%C(reset) %C(bold green)(%cr)%C(reset) %C(bold blue)<%an>%C(reset)' --abbrev-commit --all"
alias gst='git status'
alias gs='git status -sb'
alias gd='git diff'
alias gds='git diff --staged'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit -v'
alias gcm='git commit -m'
alias gca='git commit -v --amend'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gb='git branch'
alias gl='gitl'
alias gp='git push'
alias gpl='git pull'
alias gf='git fetch'
alias gsw='git switch'
alias gsta='git stash'
alias gstp='git stash pop'
alias grs='git restore'
alias glog='git log --oneline --decorate --graph'

# Keys: ctrl+backspace / ctrl+delete, prefix history search on up/down
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search

# Plugins (syntax-highlighting must be last)
ZSH_DIR=${${(%):-%x}:A:h}
source $ZSH_DIR/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source $ZSH_DIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
