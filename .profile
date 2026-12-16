# POSIX sh only (dash reads this on Debian/Ubuntu logins): no [[ ]], arrays, or other bashisms.
# Single source of truth for env + PATH. Sourced by .zshenv (zsh), .bashrc (bash) and read directly
# by sh/bash login shells, so every shell, including agents and scanners, gets the same tools.
# Interactive-only setup (prompt, completions, lazy nvm/sdk/rbenv) lives in .zshrc.

export EDITOR=nvim
export NVM_DIR="$HOME/.nvm"
export SDKMAN_DIR="$HOME/.sdkman"
export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
export DENO_INSTALL="$HOME/.deno"
export BUN_INSTALL="$HOME/.bun"
export VCPKG_DISABLE_METRICS=1
export NODE_COMPILE_CACHE="$HOME/.cache/nodejs-compile-cache"
# Machine-specific / private env (untracked; gitignored): VCPKG_ROOT, KOTLIN_LSP_DIR, work settings, etc.
# It can also set LOCAL_PATH (inserted before $JAVA_HOME/bin) and LOCAL_PATH_TAIL (appended last) for OS/machine-specific PATH entries.
[ -r "$HOME/.profile.local" ] && . "$HOME/.profile.local"

export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"
export PUPPETEER_SKIP_CHROMIUM_DOWNLOAD=true

# Earlier entries win. Re-sourcing is safe (.zshenv dedupes via typeset -U).
PATH="$HOME/.local/bin:$HOME/.opencode/bin:$BUN_INSTALL/bin:$DENO_INSTALL/bin:${VCPKG_ROOT:+$VCPKG_ROOT:}${LOCAL_PATH:+$LOCAL_PATH:}$JAVA_HOME/bin:$HOME/.rbenv/shims:$PATH:${GOPATH:-$HOME/go}/bin:$HOME/.zig:$HOME/.nimble/bin${LOCAL_PATH_TAIL:+:$LOCAL_PATH_TAIL}"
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
