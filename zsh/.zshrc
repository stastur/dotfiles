export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

source $ZSH/oh-my-zsh.sh

bindkey -s ^f "tmux-sessionizer\n"

alias vim="nvim"
alias opencode="OPENCODE_DISABLE_AUTOCOMPACT=true opencode"
