# Env + PATH live in ~/.profile (every bash gets them, interactive or not).
. "$HOME/.profile"

# Everything below is interactive-only (ssh commands and scripts stop here).
case $- in *i*) ;; *) return ;; esac

# Aliases + lazy nvm/sdk/rbenv, shared with zsh (see ~/.shrc).
. "$HOME/.shrc"

# History: big, no consecutive/old duplicates, shared between open shells.
HISTFILE=~/.bash_history
HISTSIZE=1000000
HISTFILESIZE=1000000
HISTCONTROL=ignoredups:erasedups
shopt -s histappend

# Prompt: "<exit status> <dir> (<git branch>) (node <version>) $" like the zsh one.
# Values go in variables so a hostile branch name is never re-expanded as prompt/shell text.
PROMPT_DIRTRIM=3
__prompt() {
  _rc=$?
  _br=$(git branch --show-current 2>/dev/null)
  _nv=
  case $PATH in */.nvm/versions/node/*) _nv=${PATH#*/.nvm/versions/node/}; _nv=${_nv%%/*} ;; esac
  history -a; history -n   # write this shell's new lines, read other shells' new lines
}
PROMPT_COMMAND=__prompt
PS1='\n${_rc} \w (${_br}) (node ${_nv})\$ '

# Completion (Debian/Ubuntu path, then Homebrew's bash-completion@2 if installed).
for _f in /usr/share/bash-completion/bash_completion /etc/bash_completion \
          "${HOMEBREW_PREFIX:-/nonexistent}/etc/profile.d/bash_completion.sh"; do
  if [ -r "$_f" ]; then . "$_f"; break; fi
done
unset _f
