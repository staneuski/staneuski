if [[ $- == *i* ]]; then
  eval -- "$(fzf --bash)"
  bind -x '"\er":   "__fzf_history__"'
  bind -x '"\C-xr": "__fzf_history__"'
fi
