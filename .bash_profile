# bash login shells read this INSTEAD of .profile, so chain to .bashrc (which sources .profile).
# Sourcing only .bashrc keeps env/PATH setup to a single pass.
[ -r "$HOME/.bashrc" ] && . "$HOME/.bashrc"
