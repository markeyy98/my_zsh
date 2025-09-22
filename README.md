# ZSH Setup (including oh-my-zsh themes)

The provided .zshrc can be used directly. 
In case you your own config already simply merge to match your needs.

- clone the repo
- copy .oh_my_zsh directory into $HOME
- copy .zshrc file into $HOME (if already exisiting append/copy relevant settings)
	- alternatively you can also create a symlink ~/.zshrc -> /home/eggerfeiel/zsh_setup/.zshrc	
- execute zsh in your shell 

## VSCode
In order to have vscode also working out of the box (using code_setup and code_dvt_prepare aliases)
simply clone https://bitbucket.vih.infineon.com/users/eggerfeiel/repos/vscode_setup/browse into /home/$USER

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
- Ctrl+T: Start standard fuzzy search 
- Ctrl+R: Starts fuzzy search in command history 

## TMUX setup
In case you also want to use tmux: 
- Copy .tmux.conf into $HOME. 
- Start a new tmux session: tmux new -s "session_name"

## Fonts 
For proper representation of special characters in this setup install powerline font.
- execute install.sh within font_master 
- change terminal font (Edit->Preferences->Appearance) to e.g. Meslo LG M DZ for Powerline Regular

## Symlinks 
For the best experience you could simply create symlinks to all files within /zsh_setup instead of copying them to $HOMe 
- e.g. ln -s /home/$USER/zsh_setup/.zshrc /home/$USER/.zshrc 
