# Interactive shells only. Env + PATH live in ~/.profile (loaded from .zshenv).

unset zle_bracketed_paste
bindkey -e

HISTFILE=~/.zsh_history
HISTSIZE=10000000
SAVEHIST=10000000
setopt SHARE_HISTORY      # all open shells read/write the same history as you type (implies append + timestamps)
setopt HIST_IGNORE_DUPS   # don't record a command identical to the previous one

# Aliases + lazy nvm/sdk/rbenv, shared with bash (OS differences branch on $DOTFILES_OS inside).
# Sourced before compinit so ~/.shrc.local can extend fpath.
. ~/.shrc

# Completions: a single compinit. The dump is rebuilt (and rewritten) at most once a day;
# otherwise -C skips the audit and the rewrite. Delete ~/.zcompdump to force a rebuild now.
[[ -n $HOMEBREW_PREFIX && -d $HOMEBREW_PREFIX/share/zsh/site-functions ]] && fpath=($HOMEBREW_PREFIX/share/zsh/site-functions $fpath)
fpath=(~/.zsh/completions ~/.docker/completions ~/.bun $fpath)
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime
zstat -A _zcd +mtime ~/.zcompdump 2>/dev/null
autoload -Uz compinit
if (( EPOCHSECONDS - ${_zcd[1]:-0} > 86400 )); then compinit; else compinit -C; fi
unset _zcd

setopt prompt_subst
autoload -Uz vcs_info

zstyle ':vcs_info:*' enable git svn
zstyle ':vcs_info:git*' formats "%b"

precmd() {
    vcs_info
    # node version read from PATH (no fork); follows `nvm use`
    _nv=${${(M)path:#*/.nvm/versions/node/*/bin}[1]:h:t}
}

PROMPT=$'%U%{\e[K%}%u\n%? %3~ (${vcs_info_msg_0_}) (node ${_nv})%# '

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"


