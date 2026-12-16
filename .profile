# POSIX sh only (dash reads this on Debian/Ubuntu logins): no [[ ]], arrays, or other bashisms.
# Single source of truth for env + PATH. Sourced by .zshenv (zsh), .bashrc (bash) and read directly
# by sh/bash login shells, so every shell, including agents and scanners, gets the same tools.
# Interactive-only setup lives in ~/.shrc (aliases, lazy nvm/sdk/rbenv; shared by zsh and bash),
# ~/.zshrc and ~/.bashrc (prompt, history, completion).
#
# This runs for every shell, so it must stay fork-free (corporate AV scans every exec):
# no uname, no `brew shellenv`, no command substitution outside the bash-only node lookup below.

export EDITOR=nvim
export NVM_DIR="$HOME/.nvm"
export SDKMAN_DIR="$HOME/.sdkman"
export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
export DENO_INSTALL="$HOME/.deno"
export BUN_INSTALL="$HOME/.bun"
export NODE_COMPILE_CACHE="$HOME/.cache/nodejs-compile-cache"

# OS, without forking uname (dash has no $OSTYPE). Other files test $DOTFILES_OS.
if [ -d /System/Library ]; then DOTFILES_OS=darwin; else DOTFILES_OS=linux; fi
export DOTFILES_OS

# Homebrew (macOS Apple Silicon, or Linuxbrew): the same vars `brew shellenv` sets, minus the forks.
# Its bin/sbin go on PATH below.
for _b in /opt/homebrew /home/linuxbrew/.linuxbrew; do
  if [ -x "$_b/bin/brew" ]; then
    export HOMEBREW_PREFIX="$_b" HOMEBREW_CELLAR="$_b/Cellar"
    if [ -d "$_b/Homebrew" ]; then export HOMEBREW_REPOSITORY="$_b/Homebrew"; else export HOMEBREW_REPOSITORY="$_b"; fi
    export MANPATH="$_b/share/man${MANPATH+:$MANPATH}:"
    export INFOPATH="$_b/share/info:${INFOPATH:-}"
    break
  fi
done
unset _b

# pnpm (its global bin dir goes on PATH below)
if [ "$DOTFILES_OS" = darwin ]; then export PNPM_HOME="$HOME/Library/pnpm"; else export PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm"; fi

# Machine-specific / private env (untracked; gitignored): project dirs, work settings, build flags, etc.
# It can also set LOCAL_PATH (inserted before Homebrew and $JAVA_HOME/bin) and LOCAL_PATH_TAIL (appended last)
# for machine-specific PATH entries.
[ -r "$HOME/.profile.local" ] && . "$HOME/.profile.local"

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"
export PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true

# Earlier entries win. Re-sourcing is safe (.zshenv dedupes via typeset -U).
PATH="$HOME/.local/bin:$HOME/.opencode/bin:$BUN_INSTALL/bin:$DENO_INSTALL/bin:$PNPM_HOME/bin:${LOCAL_PATH:+$LOCAL_PATH:}${HOMEBREW_PREFIX:+$HOMEBREW_PREFIX/bin:$HOMEBREW_PREFIX/sbin:}$JAVA_HOME/bin:$HOME/.rbenv/shims:$PATH:${GOPATH:-$HOME/go}/bin:$HOME/.zig:$HOME/.nimble/bin${LOCAL_PATH_TAIL:+:$LOCAL_PATH_TAIL}"
export PATH
unset LOCAL_PATH LOCAL_PATH_TAIL

# node: nvm's default alias. zsh does this natively in .zshenv; this is the bash/sh version.
if [ -z "$ZSH_VERSION" ]; then
  { read -r _nvm_v < "$NVM_DIR/alias/default"; } 2>/dev/null
  _nvm_n=$(ls -d "$NVM_DIR/versions/node/${_nvm_v:-v}"* 2>/dev/null | sort -V | tail -1)
  [ -n "$_nvm_n" ] && PATH="$_nvm_n/bin:$PATH"
  unset _nvm_v _nvm_n
fi

# bash/sh have no `typeset -U path`: drop duplicate PATH entries (first wins) so nested shells don't grow PATH.
if [ -z "$ZSH_VERSION" ]; then
  _np=""; _ifs=$IFS; IFS=:
  for _d in $PATH; do
    case ":$_np:" in *":$_d:"*) ;; *) _np="${_np:+$_np:}$_d" ;; esac
  done
  IFS=$_ifs; PATH=$_np; export PATH
  unset _np _ifs _d
fi
