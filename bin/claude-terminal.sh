#!/bin/bash
# Launched by the "Claude Terminal" Steam shortcut: shows the Claude
# session picked in the plugin full-screen. Detach with Ctrl-b d (Claude keeps running).
# Steam's PATH has no ~/.local/bin, where tmux may be on systems without their own
PATH="$PATH:$HOME/.local/bin"
SOCK="/run/user/$(id -u)/decky-claude.sock"
# the session picked in the plugin, otherwise the first one
view=$(tmux -S "$SOCK" show-options -gqv @view 2>/dev/null)
for s in "$view" $(tmux -S "$SOCK" list-sessions -F '#{session_name}' 2>/dev/null | grep -E '^claude(-[0-9]+)?$'); do
  if [ -n "$s" ] && tmux -S "$SOCK" has-session -t "=$s" 2>/dev/null; then
    exec tmux -S "$SOCK" attach -t "=$s"
  fi
done
echo
echo "  No Claude session is running."
echo
echo "  Start one from Quick Access (…) → Claude Remote, then launch this again."
echo
read -n1 -r -s -p "  Press any key to close."
