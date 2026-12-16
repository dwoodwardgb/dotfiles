# macOS /etc/zprofile runs path_helper after .zshenv, which moves system dirs ahead of ours
# (e.g. /usr/bin/java stub beating sdkman). Re-apply so login shells match non-login ones.
# Harmless on Linux (no path_helper there; this just re-runs the same idempotent setup).
_zsh_env
