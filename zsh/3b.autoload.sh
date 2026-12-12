autoload -Uz add-zsh-hook

function __chpwd-python-venv() {
  if [[ -n "${VIRTUAL_ENV}" ]]; then
    [[ "${PWD:A}" != "${VIRTUAL_ENV:h:A}" && "${PWD:A}" != "${VIRTUAL_ENV:h:A}"/* ]] && (( $+functions[deactivate] )) && 
      deactivate
    return
  fi

  local d="${PWD}"
  while true; do
    if [[ -r "${d}/.venv/bin/activate" ]]; then
      source "${d}/.venv/bin/activate"
      return
    fi
    [[ "${d}" == "/" ]] &&
      return
    d="${d:h}"
  done
}

function __chpwd-spack-env() {
  if [[ -n "${SPACK_ENV}" ]]; then
    [[ "${PWD:A}" != "${SPACK_ENV:A}" && "${PWD:A}" != "${SPACK_ENV:A}"/* ]] &&
      spack env deactivate
    return
  fi

  local d="${PWD}"
  while true; do
    if [[ -d "${d}/.spack-env" ]]; then
      if (( ! $+functions[spack] )); then
        [[ -r "${SPACK_ROOT}/share/spack/setup-env.sh" ]] ||
          return
        source "${SPACK_ROOT}/share/spack/setup-env.sh"
      fi
      spack env activate "${d}"
      return
    fi
    [[ "${d}" == "/" ]] &&
      return
    d="${d:h}"
  done
}

add-zsh-hook chpwd __chpwd-python-venv
add-zsh-hook chpwd __chpwd-spack-env
