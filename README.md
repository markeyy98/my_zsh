# ZSH Setup for FCV

The provided .zshrc can be used directly. 
In case you have your own config already simply merge to match your needs.
Otherwise just execute the following commands:

```
cd $HOME
git clone ssh://git@bitbucket.vih.infineon.com:7999/~klatzer/zsh_fcv_setup.git

cp -r $HOME/zsh_fcv_setup/.oh-my-zsh/ .oh-my-zsh/ 
ln -s $HOME/zsh_fcv_setup/.zshrc $HOME/.zshrc
ln -s $HOME/zsh_fcv_setup/.fzf.zsh $HOME/.fzf.zsh
ln -s $HOME/zsh_fcv_setup/.tmux.conf $HOME/.tmux.conf
ln -s $HOME/zsh_fcv_setup/fzf $HOME/fzf
ln -s $HOME/zsh_fcv_setup/.vimrc $HOME/.vimrc
mkdir -p HOME/.config/terminator
ln -s $HOME/zsh_fcv_setup/terminator/config $HOME/.config/terminator/config
```

To execute, use command "zsh" in your terminal.

## Themes 
If you want a different theme checkout https://github.com/ohmyzsh/ohmyzsh/wiki/Themes 
Get your favourit theme and copy it into .oh-my-zsh/themes. 
Change  line ZSH_THEME="gnzh" in .zshrc to match your favorite theme.

## Plugins 
Similar to themes. Checkout https://github.com/ohmyzsh/ohmyzsh/wiki/Plugins. 
Get your additional plugins and copy them into .oh-my-zsh/plugins. 
Adapt the line plugins=(git zsh-git-prompt zsh-autosuggestions zsh-syntax-highlighting) in .zshrc.

## FZF setup
Very handy super fast fuzzy finder for your terminal. 
Copy the fzf directory to $HOME. 
Copy .fzf.zsh into $HOME.
In the given example .zshrc the fzf related settings are on the bottom. 
- Ctrl-T : Start standard fuzzy search 
- Ctrl-R : Starts fuzzy search in command history
- Alt-C  : Starts fuzzy search for directories + cd

## Terminator
Terminal emulator for multiplexing
- alias: tm
- Ctrl-Shift-O: Split horizontally
- Ctrl-Shift-E: Split vertically
- Ctrl-Shift-W: Close window
- Ctrl-Q: Close terminator
Customize on right click > Preferences or in config file

## TMUX setup
In case you also want to use tmux: 
- Start a new tmux session: tmux new -s "session_name"
- Key binding is reset from Ctrl-B to Ctrl-X
- Starting guide for tmux commands:
	- Ctrl-X + " : Split terminal horizontally
	- Ctrl-X + % : Split terminal vertically
	- Ctrl-X + M : Enter mouse mode
	- Ctrl-X + m : Exit mouse mode
	- Ctrl-X + d : Suspend session
	- tmux a     : Attach to most recent session
	- Ctrl-X + s : List sessions
	- Ctrl-X + x : Kill panes (and ultimately sessions)
- For full functionality reset terminal after suspending or exiting tmux (command: reset)

## Fonts 
For proper representation of special characters in this setup install powerline font.
- execute install.sh within font_master 
- change terminal font (Edit->Preferences->Appearance) to e.g. Meslo LG M DZ for Powerline Regular

## Additional Features and Aliases
Included features of this zsh configuration are
- Autocompletion matching latest commands (up-key)
- Autocompletion matching files and directories (tab)
- Color coded spell checking for commands
- Git-info of branch and status
- Pwd included
- Fancy git log (alias: gitl)
- Color coded git status (alias: gits) and git diff
- Common FCV aliases (fcvj, fcvp, fcvs)
- Delete words (Ctrl-Back, Ctrl-Del)

## Alias Summary
- gitst : colored git status
- gitl  : colored git log incl. branch diagram
- fcvp  : fcv -xavcs PEDING 
- fcvj  : fcv -xavcs JOBS 
- fcvs  : fcv -xavcs SUM
Feel free to add your own in ~/.zshrc
