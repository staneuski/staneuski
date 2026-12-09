bindkey -e

#: Open buffer line in editor
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^Xe' edit-command-line
bindkey '^X^E' edit-command-line

bindkey '^[[3~' delete-char # https://superuser.com/a/1078653
bindkey '^[w' kill-region

#: https://sheerun.net/2014/03/21/how-to-boost-your-vim-productivity/ (VII)
function __fancy-ctrl-z() {
  if [[ $#BUFFER -eq 0 ]]; then
    BUFFER='fg'
    zle accept-line
  else
    zle push-input
    zle clear-screen
  fi
}
zle -N __fancy-ctrl-z
bindkey '^Z' __fancy-ctrl-z
