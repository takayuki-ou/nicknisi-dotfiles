if [[ -o interactive && -z "$TMUX" ]] \
  && command -v tmux >/dev/null 2>&1 \
  && [[ "${ZSH_RICH_UI:-0}" == 1 ]]; then
  tmux new -t default -A -P
fi
