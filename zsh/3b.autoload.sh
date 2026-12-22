autoload -Uz edit-command-line
zle -N edit-command-line

autoload -Uz add-zsh-hook

function chpwd-python-venv() {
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

function chpwd-spack-env() {
  if [[ -n "${SPACK_ENV}" ]]; then
    [[ "${PWD:A}" != "${SPACK_ENV:A}" && "${PWD:A}" != "${SPACK_ENV:A}"/* ]] && (( $+functions[deactivate] )) &&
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

function chpwd-nix-develop() {
  if [[ -n "${NIX_DEVELOP_DIR}" ]]; then
    if [[ "${PWD:A}" != "${NIX_DEVELOP_DIR:A}" && "${PWD:A}" != "${NIX_DEVELOP_DIR:A}"/* ]]; then
      [[ -n "${NIX_DEVELOP_PWD_FILE}" ]] &&
        print -r -- "${PWD}" >|"${NIX_DEVELOP_PWD_FILE}"
      exit
    fi
    return
  fi
  [[ -n "${IN_NIX_SHELL}" ]] || (( ! $+commands[nix] )) &&
    return

  local d="${PWD}"
  while true; do
    if [[ -r "${d}/flake.nix" ]] && grep -q 'devShell' "${d}/flake.nix"; then
      local f="$(mktemp)"
      NIX_DEVELOP_DIR="${d}" NIX_DEVELOP_PWD_FILE="${f}" nix develop "${d}" --command zsh
      local p="$(<"${f}")"
      rm -f "${f}"
      [[ -n "${p}" ]] &&
        cd "${p}"
      return
    fi
    [[ "${d}" == "/" ]] &&
      return
    d="${d:h}"
  done
}

add-zsh-hook chpwd chpwd-python-venv
add-zsh-hook chpwd chpwd-spack-env
add-zsh-hook chpwd chpwd-nix-develop
