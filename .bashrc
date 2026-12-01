# vim:fileencoding=utf-8:foldmethod=marker:ts=2:sw=2:sts=2:expandtab

#: Source global definitions {{{
[ -f /etc/bashrc ] &&
  . /etc/bashrc
[ -f /opt/etc/profile ] &&
  . /opt/etc/profile

[ -f "${HOME}/.zshenv" ] && command -v opt-load &>/dev/null ||
  . "${HOME}/.zshenv"
[ -f "${HOME}/.config/zsh/.zprofile" ] &&
  . "${HOME}/.config/zsh/.zprofile"
#: }}}

#: Integrations {{{
if [ -d "${ZDOTDIR}" ]; then
  for _rc in "${ZDOTDIR}"/*; do
    _command="${_rc##*/}"; _command="${_command#*.}"; _command="${_command%%.*}"
    [ -f "${_rc}" ] && command -v "${_command}" >/dev/null &&
      . "${_rc}"
  done
  unset _rc _command
fi
#: }}}
