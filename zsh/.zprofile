eval "$(/opt/homebrew/bin/brew shellenv)"

path+=(
  /usr/local/bin
  $HOME/Library/pnpm
  $HOME/go/bin
  $HOME/.local/scripts
)

export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${XDG_CONFIG_HOME}/nvm")"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
