# Based on bira theme

setopt prompt_subst

() {

local PR_USER PR_USER_OP PR_PROMPT PR_HOST

# Check the UID
if [[ $UID -ne 0 ]]; then # normal user
  PR_USER='%F{46}%n%f'
  PR_USER_OP='%F{46}%#%f'
  PR_PROMPT=%F{46}$'➤ %f'
else # root
  PR_USER='%F{red}%n%f'
  PR_USER_OP='%F{red}%#%f'
  PR_PROMPT='%F{red}➤ %f'
fi

# Check if we are on SSH or not
if [[ -n "$SSH_CLIENT"  ||  -n "$SSH2_CLIENT" ]]; then
  PR_HOST='%F{red}%M%f' # SSH
else
  PR_HOST='%F{46}%M%f' # no SSH
fi

local NEWLINE=$'\n'
local return_code="%(?..%F{red}%? %{↵%}  %f)"
local user_host="${PR_USER}%F{39}@%f${PR_HOST}"
local current_dir="%B%F{39}%~%f%b"
local git_branch='$(git_super_status)'

# PROMPT="%F{46}╭─%f ${user_host} ${current_dir}${git_branch} ${NEWLINE}%F{46}╰─%f${PR_PROMPT}"
# MPK mods:
PROMPT="%F{46}╭─%f %F{46}%D{%H:%M}%f ${user_host} ${current_dir}${git_branch} ${NEWLINE}%F{46}╰─%f${PR_PROMPT}"
# PROMPT="%F{46}╭─%f %F{46}[%D{%H:%M:%S}]%f ${user_host} ${current_dir}${git_branch} ${NEWLINE}%F{46}╰─%f${PR_PROMPT}"

# Function to track command execution time
preexec() {
  # Try multiple methods to get high precision time
  if command -v date >/dev/null && date +%s%3N >/dev/null 2>&1; then
    timer=$(date +%s%3N)
  elif [[ -r /proc/uptime ]]; then
    # Use system uptime for millisecond precision
    timer=$(awk '{print int($1 * 1000)}' /proc/uptime)
  else
    # Fallback to seconds * 1000 + some pseudo-random milliseconds based on $RANDOM
    timer=$(( $(print -P %D{%s}) * 1000 + ($RANDOM % 1000) ))
  fi
}

precmd() {
  if [ $timer ]; then
    # Use the same method for getting current time
    if command -v date >/dev/null && date +%s%3N >/dev/null 2>&1; then
      now=$(date +%s%3N)
    elif [[ -r /proc/uptime ]]; then
      now=$(awk '{print int($1 * 1000)}' /proc/uptime)
    else
      now=$(( $(print -P %D{%s}) * 1000 + ($RANDOM % 1000) ))
    fi
    
    elapsed=$(($now-$timer))
    
    # Format elapsed time based on duration
    if (( elapsed < 1000 )); then
      time_str=""
      # time_str="${elapsed}ms ◷"
    elif (( elapsed < 60000 )); then
      time_str="$(printf "%.1f" $((elapsed))e-3)s ◷"
    elif (( elapsed < 3600000 )); then
      minutes=$((elapsed / 60000))
      seconds=$(((elapsed % 60000) / 1000))
      time_str="${minutes}m${seconds}s ◷"
    else
      hours=$((elapsed / 3600000))
      minutes=$(((elapsed % 3600000) / 60000))
      time_str="${hours}h${minutes}m ◷"
    fi
    
    RPS1="${return_code}%F{red}${time_str}%f"
    unset timer
  else
    RPS1="${return_code}"
  fi
}

RPROMPT='$RPS1'

### MY COLORS
### check available ones: 
### for i in {1..256}; do print -P "%F{$i}Color : $i"; done; 

COLOR_BRANCH=%F{226}
COLOR_SEPERATORS=$COLOR_BRANCH
COLOR_CHANGED=%F{11}
COLOR_CLEAN=%F{46}
COLOR_CHANGED=%F{202}
COLOR_STAGED=%F{165}
COLOR_CONFLICTS=%F{196}
COLOR_UNTRACKED=$COLOR_BRANCH

ZSH_THEME_GIT_PROMPT_PREFIX="%B$COLOR_SEPERATORS (%F{reset}%b"
ZSH_THEME_GIT_PROMPT_SUFFIX="%B$COLOR_SEPERATORS)%F{reset}%b"
ZSH_THEME_GIT_PROMPT_SEPARATOR="%B$COLOR_SEPERATORS✗|%F{reset}%b"
ZSH_THEME_GIT_PROMPT_BRANCH="%F$COLOR_BRANCH%F{reset}%B$COLOR_BRANCH"
ZSH_THEME_GIT_PROMPT_STAGED="%{$COLOR_STAGED%}%{●%G%}"
ZSH_THEME_GIT_PROMPT_CONFLICT="%{$COLOR_CONFLICT%}%{✖%G%}"
ZSH_THEME_GIT_PROMPT_CHANGED="%{$COLOR_CHANGED%}%{Δ%G%}"
ZSH_THEME_GIT_PROMPT_BEHIND="%{↓%G%}"
ZSH_THEME_GIT_PROMPT_AHEAD="%{↑%G%}"
ZSH_THEME_GIT_PROMPT_UNTRACKED="%{$COLOR_UNTRACKED%}%{∇%G%}"
ZSH_THEME_GIT_PROMPT_CLEAN="%{$fg_bold[green]%}%{✔%G%}"


}
