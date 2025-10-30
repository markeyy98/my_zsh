# toggle git plugin if zsh is not loading properly due to git repo size
export GIT_PLUGIN=true

# Path to your oh-my-zsh installation.
export ZSH_SETUP=$HOME/zsh_fcv_setup
export ZSH=$ZSH_SETUP/.oh-my-zsh

# set oh-my-zsh theme
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# unfortunately for powerlevel10k zsh version >= 5.1 is required;
# ZSH_THEME="powerlevel10k"
ZSH_THEME="gnzh"
# ZSH_THEME="jaischeema"

export LC_CTYPE=en_US.UTF-8

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to automatically update without prompting.
# DISABLE_UPDATE_PROMPT="true"

# Uncomment the following line to change how often to auto-update (in days).s
# export UPDATE_ZSH_DAYS=13

# fixing colors with tmux
export TERM=xterm-256color
export COLORTERM=truecolor

# Uncomment the following line if pasting URLs and other text is messed up.
DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="yyyy-mm-dd"

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.

source $ZSH/oh-my-zsh.sh
source $ZSH/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source $ZSH/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
if [[ "$GIT_PLUGIN" == "true" ]]; then
  source $ZSH/plugins/zsh-git-prompt/zshrc.sh
  plugins=(git zsh-git-prompt zsh-autosuggestions zsh-syntax-highlighting)
fi

# prevent git plugin from constantly requesting status and beeing super slow
# dont know - seems the same performace -> maybe this is the solution (MK) ?
# git config --add --global oh-my-zsh.hide-info 1
# git config --add --global oh-my-zsh.hide-status 1
# git config --add --global oh-my-zsh.hide-dirty 1

# IFX camino 
#######################################################################################

. $MODULESHOME/init/zsh
source $ZSH_SETUP/.zshrc_project

#######################################################################################
## Function Defitions
# replacement for alias below due to missing param functionallity
# alias runant='ifxlsf -eh_dispatch LS_INTERACTIVE -eh_os LINUX60,LINUX70 -eh_id metagen "/bin/sh $ANT -f build.m4a $*"'
function runant() {
  ifxlsf -eh_dispatch LS_INTERACTIVE -eh_os LINUX60,LINUX70 -eh_id metagen "/bin/sh $ANT -f build.m4a $@"
}

function lof() {
  ifxlsf -eh_dispatch LS_INTERACTIVE -eh_os LINUX60,LINUX70 -eh_id metagen "module load loffice; loffice $@"
}

function texstudio() {
  export LD_LIBRARY_PATH="/opt/python/anaconda/4.8.3/lib/"
  module load texlive/2019
  module load lsf
  bsub -Is -q interactive "~/texstudio-4.0.2-x86_64.AppImage"
}

function myoffice() {
  module load loffice
  loffice $@
}

function svg_to_pdf() {
  if [ -n "$1" ]
  then
    inkscape -D -z --file=$1.svg --export-pdf=$1.pdf --export-latex
  else
    echo "Filename missing"
  fi
}

function tolsf() {
  if [ -n "$1" ]
  then
    echo "Send to ifxlsf: $@"
    ifxlsf -eh_dispatch LS_INTERACTIVE -eh_queue interactive -eh_os LINUX60 -eh_os LINUX64 -eh_os LINUX70_64 '$@'
  else
    echo "Nothing to be send to ifxlsf! Skipped!"
  fi
}

#######################################################################################
## VS CODE
code_setup () {
	export IFX_VSCODE_SETUP=$HOME/vscode_setup
	module unload vscode
	module load vscode/1.94.2 #??
	module load lsf
	module load vscode/env/copilot
	# module load vscode
	module unload pbfbase
	export JAVA_TOOL_OPTIONS=""
	export JAVA_HOME="/bin/java"

	if [[ -d "$WORKAREA" ]] then 
		echo "Camino VSCode Setup"
		export VSCODE_DATA_DIR=$WORKAREA/.code_config/Code
	else 
		echo "Local VSCode Setup"
		export VSCODE_DATA_DIR=$HOME/.code_config/Code
	fi
	if [[ ! -d "$VSCODE_DATA_DIR/User" ]]; then
		mkdir -p $VSCODE_DATA_DIR/User
	fi    
	
	rm -rf $HOME/.config/Code/extensions/juliencroain.private-extension*

        # code --user-data-dir $VSCODE_DATA_DIR --extensions-dir $HOME/.config/Code/extensions . &	
	code -ifx-copilot --user-data-dir $VSCODE_DATA_DIR --extensions-dir $HOME/.config/Code/extensions . &
	# code -ifx-copilot -ifx-internet --user-data-dir $VSCODE_DATA_DIR --extensions-dir $HOME/.config/Code/extensions . &
}

## To update extensions. Internet access granted only for 10 minutes!
## might only work with updated version of vscode then
ext_update() {
    if [[ -d ".code_config" ]]
    then 
        code -ifx-internet --extensions-dir $HOME/.config/Code/extensions .
    else
        echo "$HOME/.config/Code/extensions folder does not exists!"
        echo "Create it manually or execute the code_prepare command!"
    fi
}

## Gen new build target for dvt (vscode or eclipse) on the fly
code_prepare_dvt () {
  # check that we are in a sim dir
  if [[ ! $PWD == *"/simulation/"* ]]; then
    echo "Not in a simulation directory!"
    return -1
  fi
  if [[ ! -d "env" ]]; then
    echo "Empty simulation directory or directory env is missing!"
    return -1
  fi
  # save current path
  export _tmppath=$PWD
  
  # change to vob
  cdvob
  #check if .dvt exists else create
  if [[ ! -d ".dvt" ]]; then
	echo "Creating .dvt directory"
    mkdir .dvt
  fi
  echo "Existing .dvt directory"
  cd .dvt/
  #check if ${_unit}.build exists and delete if yes
  if [[ -f "${_unit}.build" ]]; then
	echo "Recreating build target ${_unit}"
    rm ${_unit}.build
  else 
	echo "Creating new build target ${_unit}"
  fi
  
  echo $PWD
  
  #create and fill ${_unit}.build file
  touch ${_unit}.build
  echo "//Generated by code_prepare_dvt" >> ${_unit}.build
  echo "-f ${WORKAREA}/dvt_common_settings/libs.build" >> ${_unit}.build
  echo "+dvt_init+ius.irun" >> ${_unit}.build
  echo "+dvt_editor_association_override+*.xls=/opt/LibreOffice_6.1/program/loffice" >> ${_unit}.build
  echo "-cdslib ${_tmppath}/env/cds.lib" >> ${_unit}.build
  echo "-hdlvar ${_tmppath}/env/hdl.var" >> ${_unit}.build
  echo "-xmlibdirname ${_tmppath}/build_dir/xcelium.d" >> ${_unit}.build
  echo "-F ${_tmppath}/env/xrun_opts.f" >> ${_unit}.build
  echo "+define+DVT" >> ${_unit}.build
  echo "-F ${_tmppath}/env/xrun_opts_batch.f" >> ${_unit}.build
  echo "-F ${_tmppath}/env/xrun_files.f" >> ${_unit}.build
  
  #back to sim dir
  cd ${_tmppath}
}
#######################################################################################
#di 	Directory
#fi 	File
#ln 	Symbolic Link
#pi 	Fifo file
#so 	Socket file
#bd 	Block (buffered) special file
#cd 	Character (unbuffered) special file
#or 	Symbolic Link pointing to a non-existent file (orphan)
#mi 	Non-existent file pointed to by a symbolic link (visible when you type ls -l)
#ex 	File which is executable (ie. has 'x' set in permissions).

#0 =	Default Colour
#1 =	Bold
#4 =	Underlined
#5 =	Flashing Text
#7 =	Reverse Field
#31 =	Red
#32 =	Green
#33 =	Orange
#34 =	Blue
#35 =	Purple
#36 =	Cyan
#37 =	Grey
#40 =	Black Background
#41 =	Red Background
#42 =	Green Background
#43 =	Orange Background
#44 =	Blue Background
#45 =	Purple Background
#46 =	Cyan Background
#47 =	Grey Background
#90 =	Dark Grey
#91 =	Light Red
#92 =	Light Green
#93 =	Yellow
#94 =	Light Blue
#95 =	Light Purple
#96 =	Turquoise
#100 =	Dark Grey Background
#101 =	Light Red Background
#102 =	Light Green Background
#103 =	Yellow Background
#104 =	Light Blue Background
#105 =	Light Purple Background
#106 =	Turquoise Background

export LS_COLORS='di=1;36:ex=1;32:ln=1;33:or=1;31:mi=1;31'

#######################################################################################
# ADDITIONAL ALIAS

alias _unit='_u=`echo $PWD | sed -n "s|.*/units/\([^/]*\).*|\1|p"`; if [ ! -z "$_u" ]; then; _unit=$_u; unset _u; fi'
alias cdunit='_unit; cd $WORKAREA/units/$_unit'
alias cdsource='_unit; cd $WORKAREA/units/$_unit/source/sv'

alias ll="ls -lah"
alias ilin7064='bsub -Is -q interactive -R '"'"'(type==X64LIN && clearcase==1 && osrel==70)'"'"' /bin/tcsh -l'
alias cdtb='_unit; cd $WORKAREA/units/$_unitsource/sv/tb_gen'
alias cdsim='_unit; cd $WORKAREA/units/$_unit/simulation'
alias cdmsim='_unit; cd $WORKAREA/units/$_unitsimulation/module_rtl'
alias cdreggen='_unit; cd $WORKAREA/units/$_unitgeneration/reggen'
alias cdmetagen='_unit; cd $WORKAREA/units/$_unitgeneration/metagen'
alias cdvipgen='_unit; cd $WORKAREA/units/$_unitgeneration/vipgen'
alias setrot='export _temprot=$PWD'
alias rot='export _temprot2=$PWD; cd $_temprot; export _temprot=$_temprot2'
alias myco="/opt/daeware/bin/getCCCheckouts.pl"
alias newterm='gnome-terminal --window'
alias newtab='gnome-terminal --tab'
alias nf='nano $(fzf)'
alias cdd='cd $(find . -follow -type d -print | fzf --preview "tree -C {} | head -200" --bind "shift-up:preview-page-up,shift-down:preview-page-down")'
alias ct='cleartool'

## MEF personal alias'
alias vpython='/ifxhome/eggerfeiel/python/venv/bin/python3'
alias fancy_color='vpython /home/eggerfeiel/scripts/colorize_stdout.py'
# alias pf="fzf --preview 'cat {}'"

# GIT Customization
git config --global color.status always
git config --global color.status.added "green bold"
git config --global color.status.changed "yellow"
git config --global color.status.untracked "red"
git config --global color.status.branch "blue bold"
git config --global color.diff true
git config --global core.pager "less -R"
# git config --global alias.st "status --short --branch"


## MPK personal alias'
# alias sfcv="source setup_fcv; module unload titan/9.3.1; module load titan/9.6.1"
alias gitl="git log --graph --pretty=format:'%C(bold red)%h%C(reset) -%C(bold yellow)%d%C(reset) %C(white)%s%C(reset) %C(bold green)(%cr)%C(reset) %C(bold blue)<%an>%C(reset)' --abbrev-commit --all"
alias gitst="git status"
alias fcvj="fcv -xavcs JOBS"
alias fcvp="fcv -xavcs PENDING"
alias fcvs="fcv -xavcs SUM"
# alias fcvs="fcv -xavcs SUM"
_fzf_comprun() {
	local= command=$1
	shift

	case "$command" in
		cd)	fzf "$@" --preview 'tree -C {} | head -200' --bind 'shift-up:preview-page-up,shift-down:preview-page-down' ;;
		*)	fzf "$@" ;;
	esac
}
function diff_latest(){
	diff -s $1 $1@@/main/LATEST
}

alias() {
  if [[ -z $2 ]]; then
    builtin alias "$@"
  else
    local alias_name="$1"
    local alias_command="${2%\'*}"  # Strip the trailing quote
    alias_command="${alias_command#\'*}"  # Strip the leading quote
    builtin alias "$alias_name"="$alias_command"
  fi
}
setenv() {
  eval "export $1=$2" 
}

#export FZF_ALT_C_COMMAND='find . -type d -print'
#~ export FZF_ALT_C_COMMAND='for depth in {1..4}; do; find . -type d -mindepth $depth -maxdepth $depth -print; done'
#export FZF_ALT_C_COMMAND='find . -type d -maxdepth 1 -print; find . -type d -mindepth 1 -maxdepth 2 -print; find . -type d -mindepth 2 -maxdepth 3 -print; find . -type d -mindepth 3 -maxdepth 4 -print; find . -type d -mindepth 4 -maxdepth 5 -print; find . -type d -mindepth 5 -maxdepth 6 -print; find . -type d -mindepth 6 -maxdepth 7 -print; find . -type d -mindepth 7 -maxdepth 8 -print; find . -type d -mindepth 8 -maxdepth 9 -print; find . -type d -mindepth 9 -maxdepth 10 -print; find . -type d -mindepth 10 -maxdepth 11 -print; find . -type d -mindepth 11 -maxdepth 12 -print; find . -type d -mindepth 12 -maxdepth 13 -print; find . -type d -mindepth 13 -maxdepth 14 -print; find . -type d -mindepth 14 -maxdepth 15 -print; '
export FZF_ALT_C_COMMAND='find . -follow -type d -maxdepth 1 -print; find . -follow -type d -mindepth 2 -maxdepth 2 -print; find . -follow -type d -mindepth 3 -maxdepth 3 -print; find . -follow -type d -mindepth 4 -maxdepth 4 -print; find . -follow -type d -mindepth 5 -maxdepth 5 -print; find . -follow -type d -mindepth 6 -maxdepth 6 -print; find . -follow -type d -mindepth 7 -maxdepth 7 -print; find . -follow -type d -mindepth 8 -maxdepth 8 -print; find . -follow -type d -mindepth 9 -maxdepth 9 -print; find . -follow -type d -mindepth 10 -maxdepth 10 -print; find . -follow -type d -mindepth 11 -maxdepth 11 -print; find . -follow -type d -mindepth 12 -maxdepth 12 -print; find . -follow -type d -mindepth 13 -maxdepth 13 -print; find . -follow -type d -mindepth 14 -maxdepth 14 -print; find . -follow -type d -mindepth 15 -maxdepth 15 -print; '
export FZF_ALT_C_OPTS='--preview "tree -C {} | head -200" --bind "shift-up:preview-page-up,shift-down:preview-page-down"'
# export PATH="$HOME/local/rust/bin:$PATH"
# export PATH="$HOME/local/bin:$PATH"

#######################################################################################
# Additional Environment Vars
export ANT=/opt/dvt_20.1.31/AMIQ/eclipse/plugins/org.apache.ant_1.10.1.v20170504-0840/bin/ant

# ctrl + backspace & ctrl + del keybindings
bindkey '^H' backward-kill-word
bindkey '^[[3;5~' kill-word

export VISUAL="nano"
export EDITOR="nano"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
#[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# fzf 
export FZF_DEFAULT_COMMAND='find ./ -follow -type f'
#~ export FZF_DEFAULT_COMMAND='recursive_find_depth .'
export FZF_CTRL_T_COMMAND='find . -follow -type f -maxdepth 1 -print; find . -follow -type f -mindepth 2 -maxdepth 2 -print; find . -follow -type f -mindepth 3 -maxdepth 3 -print; find . -follow -type f -mindepth 4 -maxdepth 4 -print; find . -follow -type f -mindepth 5 -maxdepth 5 -print; find . -follow -type f -mindepth 6 -maxdepth 6 -print; find . -follow -type f -mindepth 7 -maxdepth 7 -print; find . -follow -type f -mindepth 8 -maxdepth 8 -print; find . -follow -type f -mindepth 9 -maxdepth 9 -print; find . -follow -type f -mindepth 10 -maxdepth 10 -print; find . -follow -type f -mindepth 11 -maxdepth 11 -print; find . -follow -type f -mindepth 12 -maxdepth 12 -print; find . -follow -type f -mindepth 13 -maxdepth 13 -print; find . -follow -type f -mindepth 14 -maxdepth 14 -print; find . -follow -type f -mindepth 15 -maxdepth 15 -print; '
# export FZF_CTRL_T_COMMAND='find . -follow -type f -maxdepth 1 -print; find . -follow -type f -mindepth 1 -maxdepth 2 -print; find . -follow -type f -mindepth 2 -maxdepth 3 -print; find . -follow -type f -mindepth 3 -maxdepth 4 -print; find . -follow -type f -mindepth 4 -maxdepth 5 -print; find . -follow -type f -mindepth 5 -maxdepth 6 -print; find . -follow -type f -mindepth 6 -maxdepth 7 -print; find . -follow -type f -mindepth 7 -maxdepth 8 -print; find . -follow -type f -mindepth 8 -maxdepth 9 -print; find . -follow -type f -mindepth 9 -maxdepth 10 -print; find . -follow -type f -mindepth 10 -maxdepth 11 -print; find . -follow -type f -mindepth 11 -maxdepth 12 -print; find . -follow -type f -mindepth 12 -maxdepth 13 -print; find . -follow -type f -mindepth 13 -maxdepth 14 -print; find . -follow -type f -mindepth 14 -maxdepth 15 -print; '
export FZF_CTRL_T_OPTS="--preview='cat {}' --bind shift-up:preview-page-up,shift-down:preview-page-down"
#~ export FZF_CTRL_T_OPTS=""
# export FZF_CTRL_T_OPTS="--preview='bat --style=numbers --color=always --line-range :500 {}' --bind shift-up:preview-page-up,shift-down:preview-page-down"
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
alias pf="fzf ${FZF_CTRL_T_OPTS}"

# prevent cd from autopushing to dir stack 
unsetopt autopushd 

# PROMPT='%{$fg[yellow]%}[%D{%f/%m/%y} %D{%L:%M:%S}] '$PROMPT

