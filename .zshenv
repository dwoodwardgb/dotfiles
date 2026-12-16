# Runs for EVERY zsh (agents, scanners, scripts). Keep it fast: no forks, no tool init.
# Env + PATH: ~/.profile. Interactive setup: .zshrc.
typeset -U path

_zsh_env() {
  setopt local_options numeric_glob_sort
  . ~/.profile

  # node = nvm's default alias, newest installed match (v24 -> v24.14.1). No fork, no symlink.
  local v='v*' node
  [[ -r $NVM_DIR/alias/default ]] && v=$(<$NVM_DIR/alias/default)
  node=( $NVM_DIR/versions/node/${~v}(|.*)(N/on[-1]) )
  (( $#node )) || node=( $NVM_DIR/versions/node/v*(N/on[-1]) )
  (( $#node )) && path=( $node[1]/bin $path )
}
_zsh_env
