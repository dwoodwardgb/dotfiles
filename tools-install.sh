#!/usr/bin/env bash
# Bootstrap the tools whose PATH entries live in ~/.profile, ~/.zshenv and ~/.zshrc.
# Plain and sequential. Safe to re-run: a step is skipped when its tool is already there.
#
# Needs: curl git tar unzip zip. Everything installs under $HOME; no sudo.
# Same PATH/env the shells get (sets NVM_DIR, SDKMAN_DIR, BUN_INSTALL, DENO_INSTALL, ...).
# Sourced before `set -e` on purpose: it has commands that are allowed to fail.
[ -r "$HOME/.profile" ] && . "$HOME/.profile"

set -eo pipefail   # no -u: nvm and sdkman aren't nounset-safe

OS=$(uname -s)
skipped=
step() { printf '\n==> %s\n' "$*"; }

missing=()
for c in curl git tar unzip zip; do command -v "$c" >/dev/null || missing+=("$c"); done
if [ ${#missing[@]} -gt 0 ]; then
  echo "Missing prerequisites: ${missing[*]}" >&2
  exit 1
fi

# Several installers append to shell rc files, which are tracked in git. Each is told not to
# below where it has a flag; as a backstop, snapshot the rc files now and restore any that changed.
TMP=$(mktemp -d)
RC_FILES=(.zshrc .zshenv .zprofile .bashrc .bash_profile .profile)
for f in "${RC_FILES[@]}"; do
  if [ -f "$HOME/$f" ]; then cp -p "$HOME/$f" "$TMP/$f"; fi
done
restore_rc() {
  for f in "${RC_FILES[@]}"; do
    if [ -f "$TMP/$f" ] && ! cmp -s "$TMP/$f" "$HOME/$f"; then
      cp -p "$TMP/$f" "$HOME/$f"
      echo "note: an installer edited ~/$f; restored it"
    fi
  done
  rm -rf "$TMP"
}
trap restore_rc EXIT

# ~/.opencode/bin
step "opencode"
if [ ! -x "$HOME/.opencode/bin/opencode" ]; then
  curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path
fi

# $BUN_INSTALL/bin (no flag to skip the rc edit; restore_rc undoes it)
step "bun"
if [ ! -x "$BUN_INSTALL/bin/bun" ]; then
  curl -fsSL https://bun.sh/install | bash
fi

# $DENO_INSTALL/bin
step "deno"
if [ ! -x "$DENO_INSTALL/bin/deno" ]; then
  curl -fsSL https://deno.land/install.sh | sh -s -- --no-modify-path
fi

# $JAVA_HOME = $SDKMAN_DIR/candidates/java/current
step "sdkman + java"
if [ ! -s "$SDKMAN_DIR/bin/sdkman-init.sh" ] && [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
  echo "SKIPPED sdkman: its installer needs Bash 4+, this is Bash $BASH_VERSION." >&2
  echo "  macOS: brew install bash, then re-run with: /opt/homebrew/bin/bash $0" >&2
  skipped=1
else
  if [ ! -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]; then
    curl -fsSL "https://get.sdkman.io?rcupdate=false" | bash
  fi
  if [ ! -e "$SDKMAN_DIR/candidates/java/current" ]; then
    # Subshell: sdkman's scripts aren't `set -e` safe. 'Y' answers "set as default?".
    ( set +e; . "$SDKMAN_DIR/bin/sdkman-init.sh"; printf 'Y\n' | sdk install java )
  fi
fi

# ~/.rbenv/shims. The installer clones rbenv + ruby-build; ~/.rbenv/bin must be on PATH to run rbenv.
step "rbenv"
if [ ! -d "$HOME/.rbenv" ]; then
  curl -fsSL https://github.com/rbenv/rbenv-installer/raw/HEAD/bin/rbenv-installer | PATH="$HOME/.rbenv/bin:$PATH" bash
fi

# Node via nvm; .zshenv/.profile put the default alias's node on PATH.
step "nvm + node"
if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  nvm_ver=$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest \
    | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p')
  nvm_ver=${nvm_ver:-v0.42.0}
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$nvm_ver/install.sh" | PROFILE=/dev/null bash
fi
if [ -z "$(ls "$NVM_DIR/versions/node" 2>/dev/null)" ]; then
  # Latest LTS, default alias set to its major (e.g. v24), which is what .zshenv globs on.
  ( set +e; . "$NVM_DIR/nvm.sh"; nvm install --lts && nvm alias default "$(nvm current | cut -d. -f1)" )
fi

# $PNPM_HOME/bin. Same location .zshrc uses.
step "pnpm"
case "$OS" in
  Darwin) PNPM_HOME="$HOME/Library/pnpm" ;;
  *) PNPM_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/pnpm" ;;
esac
export PNPM_HOME
if [ ! -d "$PNPM_HOME" ]; then
  curl -fsSL https://get.pnpm.io/install.sh | PNPM_NO_MODIFY_PATH=1 sh -
fi

# TypeScript tooling, installed globally (they were npm globals). `typescript` is TS 7 (native):
# `tsc --lsp --stdio` is its language server. The other servers are the Node-based ones.
# Subshell re-sources ~/.profile so the node nvm just installed is on PATH for the servers' shebangs.
step "pnpm globals (typescript, language servers)"
( set +e; . "$HOME/.profile"; export PATH="$PNPM_HOME/bin:$PATH"
  pnpm add -g typescript typescript-language-server @vtsls/language-server @astrojs/language-server )

if [ -n "$skipped" ]; then
  echo "Finished, but some steps were skipped (see SKIPPED above)." >&2
  exit 1
fi
step "Done. Open a new shell."
