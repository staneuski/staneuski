#: ohmyzsh/plugins/kitty
if [ ${TERM} == 'xterm-kitty' ]; then
  alias kssh='kitty +kitten ssh'
  alias kssh-slow='infocmp -a xterm-kitty | ssh myserver tic -x -o \~/.terminfo /dev/stdin'
  alias kitty-theme='kitty +kitten themes'
fi
