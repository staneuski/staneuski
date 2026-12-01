[ ! -z ${HOMEBREW_PREFIX+x} ] && [ -z ${HOMEBREW_CELLAR+x} ] && [ -f "${HOMEBREW_PREFIX}/bin/brew" ] &&
  eval -- "$(${HOMEBREW_PREFIX}/bin/brew shellenv)"
