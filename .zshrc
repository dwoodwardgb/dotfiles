# Interactive shells only. Env + PATH live in ~/.profile (loaded from .zshenv).

unset zle_bracketed_paste
bindkey -e

HISTFILE=~/.zsh_history
HISTSIZE=10000000
SAVEHIST=10000000

# Aliases first, then untracked per-machine/OS overrides (can replace any alias above), all before compinit
# so the local file can extend fpath. Put macOS-only things (ls -G, open -b aliases, Homebrew fpath) there.
alias gs="git status"
alias fh="cat ~/.zsh_history | grep "
alias gfpl="git fetch && git pull "
alias ls="ls --color=auto"
alias vimdiff="nvim -d"
alias serve="deno run --allow-net --allow-read jsr:@std/http/file-server"

alias n=nvim

[[ -r ~/.zshrc.local ]] && . ~/.zshrc.local

# Completions: a single compinit. The dump is rebuilt (and rewritten) at most once a day;
# otherwise -C skips the audit and the rewrite. Delete ~/.zcompdump to force a rebuild now.
fpath=(~/.zsh/completions ~/.docker/completions ~/.bun $fpath)
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime
zstat -A _zcd +mtime ~/.zcompdump 2>/dev/null
autoload -Uz compinit
if (( EPOCHSECONDS - ${_zcd[1]:-0} > 86400 )); then compinit; else compinit -C; fi
unset _zcd

# Heavy tool inits load on first use. The binaries are already on PATH via ~/.profile.
nvm()   { unfunction nvm;   . "$NVM_DIR/nvm.sh" --no-use; nvm "$@"; }
sdk()   { unfunction sdk;   . "$SDKMAN_DIR/bin/sdkman-init.sh"; sdk "$@"; }
rbenv() { unfunction rbenv; eval "$(command rbenv init - zsh)"; rbenv "$@"; }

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

# pnpm
if [[ $OSTYPE == darwin* ]]; then export PNPM_HOME="$HOME/Library/pnpm"; else export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"; fi
case ":$PATH:" in
  ":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac
# pnpm end

