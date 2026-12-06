if [[ -o interactive && -z "$TMUX" ]] \
  && command -v tmux >/dev/null 2>&1 \
  && typeset -f is_terminal_emulator >/dev/null \
  && is_terminal_emulator; then
  tmux new -t default -A -P
fi
