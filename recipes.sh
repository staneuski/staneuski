#!/usr/bin/env bash

export PREFIX=${PREFIX:-$HOME/.local}
export TMPDIR=${TMPDIR:-/tmp}

export STOW_PKGS=${STOW_PKGS:-$PREFIX/stow}
export SPACK_ROOT=${SPACK_ROOT:-$PREFIX/opt/spack}

export BASH_COMPLETION_USER_DIR=${BASH_COMPLETION_USER_DIR:-$PREFIX/share/bash-completion/completions}

mkdir -p "${PREFIX}/"{bin,etc/profile.d,include,lib{,64},opt,share/{applications,doc,icons,fonts,man/man{1,2,3,4,5,6,7,8,9}},state/{ba,z}sh}/ \
  "${BASH_COMPLETION_USER_DIR}" "${STOW_PKGS}"

#: stow
(
  set -euo pipefail
  PKG=stow
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${SRC}/"
  curl -sL 'http://ftp.gnu.org/gnu/stow/stow-latest.tar.gz' |
    tar -C "${SRC}/" --strip-components=1 -xz

  cd "${SRC}"
  "${SRC}/configure" --prefix="${DST}"
  make install

  ./bin/stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
  rm -rf "${SRC}"
)

#: CoolProp
(
  set -euo pipefail
  VER=8.0.0
  PKG=CoolProp
  PLATFORM=$(uname -s)
  DST="${STOW_PKGS}/${PKG}"

  SRC="https://sourceforge.net/projects/coolprop/files/CoolProp/${VER}/shared_library"

  curl -sLO "${SRC}/CoolPropLib.h" --output-dir "${DST}/include" --create-dirs
  curl -sLO "${SRC}/${PLATFORM}/64bit/libCoolProp.so" --output-dir "${DST}/lib" --create-dirs

  chmod +x "${DST}/lib/libCoolProp.so"
  ln -sf libCoolProp.so "${DST}/lib/libCoolProp.so.${VER}"
  ln -sf libCoolProp.so "${DST}/lib/libCoolProp.so.${VER%%.*}"

  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
  # https://coolprop.org/coolprop/wrappers/SharedLibrary/index.html#linux
  # g++ -std=c++23 -Wall -O0 -o main -DCOOLPROP_LIB -I"${PREFIX}/include" main.cpp "${PREFIX}/lib/libCoolProp.so" -ldl
)

#: doublecmd
(
  set -euo pipefail
  VER=1.2.8
  PKG=doublecmd
  ARCH=$(uname -m)
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${DST}/bin/"
  curl -sL "https://github.com/${PKG}/${PKG}/releases/download/v${VER}/${PKG}-${VER}.gtk2.${ARCH}.tar.xz" |
    tar -C "${DST}" --strip-components 1 -xJ
  curl -sLO "https://github.com/${PKG}/${PKG}/raw/refs/heads/master/install/linux/${PKG}.desktop" \
    --output-dir "${DST}/share/applications/" --create-dirs

  ln -sf "../${PKG}" "${DST}/bin/${PKG}"
  command -v desktop-file-edit >/dev/null &&
    desktop-file-install --dir="${DST}/share/applications" \
      --set-icon="${DST}/pixmaps/mainicon/alt/256px-doublecmd.png" \
      --set-key=Exec --set-value="${DST}/doublecmd %f" \
      "${DST}/share/applications/doublecmd.desktop"

  printf '^(?!/(bin|share)($|/)).*\n' >"${DST}/.stow-local-ignore"
  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
)

#: entr
(
  set -euo pipefail
  VER=5.8
  PKG=entr
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${SRC}/"
  curl -sL "https://github.com/eradman/entr/archive/refs/tags/${VER}.tar.gz" |
    tar -C "${SRC}/" --strip-components=1 -xz

  cd "${SRC}"
  ./configure
  PREFIX="${DST}" make install

  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
  rm -rf "${SRC}"
)

#: kitty
(
  set -euo pipefail
  PKG=kitty.app
  DST="${STOW_PKGS}/${PKG}"

  curl -sL 'https://sw.kovidgoyal.net/kitty/installer.sh' |
    sh /dev/stdin dest="${STOW_PKGS}"

  sed -i "s|Icon=kitty|Icon=${STOW_PKGS}/${PKG}/share/icons/hicolor/256x256/apps/kitty.png|g" \
    "${STOW_PKGS}/${PKG}/share/applications/kitty"*.desktop
  sed -i "s|Exec=kitty|Exec=${STOW_PKGS}/${PKG}/bin/kitty|g" \
    "${STOW_PKGS}/${PKG}/share/applications/kitty"*.desktop
  echo 'kitty.desktop' >~/.config/xdg-terminals.list

  # ln -sf "${STOW_PKGS}/${PKG}/bin/kitt"{en,y} "${PREFIX}/bin/"
  # ln -sf "${STOW_PKGS}/${PKG}/share/applications/"*.desktop "${PREFIX}/share/applications/"
  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
)

#: helix
(
  set -euo pipefail
  VER=25.07.1
  PKG=helix
  PLATFORM=$(uname -s | tr '[:upper:]' '[:lower:]')
  ARCH=$(uname -m)
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${DST}/"{bin,share/{bash-completion/completions,zsh/site-functions}}/
  curl -sL "https://github.com/${PKG}-editor/${PKG}/releases/latest/download/${PKG}-${VER}-${ARCH}-${PLATFORM}.tar.xz" |
    tar -C "${DST}" --strip-components 1 -xJ

  ln -sf "../hx" "${DST}/bin/hx"
  mv -f "${DST}/contrib/completion/hx.bash" "${DST}/share/bash-completion/completions/"
  mv -f "${DST}/contrib/completion/hx.zsh" "${DST}/share/zsh/site-functions/_hx"

  printf '^(?!/(bin|share)($|/)).*\n' >"${DST}/.stow-local-ignore"
  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
)

#: NerdFonts
(
  set -euo pipefail
  PKG=NerdFonts
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${STOW_PKGS}/${PKG}/share/fonts"

  mkdir -p "${DST}"
  for font in JetBrainsMono; do
    curl -sLO "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${font}.zip" \
      --output-dir "${SRC}" --create-dirs
    unzip -ojq "${SRC}/${font}.zip" -d "${DST}"
  done

  stow --dir="${STOW_PKGS}" --target="${PREFIX}" --restow "${PKG}"
  rm -rf "${SRC}/${PKG}"
)

#: nnn
(
  set -euo pipefail
  VER=5.3
  PKG=nnn
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${SRC}/"
  curl -sL "https://github.com/jarun/${PKG}/archive/refs/tags/v${VER}.tar.gz" |
    tar -C "${SRC}/" --strip-components=1 -xz

  cd "${SRC}"
  PREFIX="${DST}" make O_NERD=1 install

  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
  rm -rf "${SRC}"
)

#: nvm
(
  set -euo pipefail
  VER=0.40.6
  NVM_DIR=${NVM_DIR:-${PREFIX}/opt/nvm}

  mkdir -p "${NVM_DIR}"
  curl -so- "https://raw.githubusercontent.com/nvm-sh/nvm/v${VER}/install.sh" |
    PROFILE=/dev/null NVM_DIR="${NVM_DIR}" bash
)

#: paraview
(
  set -euo pipefail
  VER=6.1.1
  PKG="paraview-${VER%.*}"
  PLATFORM=$(uname -s)
  ARCH=$(uname -m)
  PY=3.12
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${DST}"
  curl -sL "https://www.paraview.org/files/v${VER%.*}/ParaView-${VER}-MPI-${PLATFORM}-Python${PY}-${ARCH}.tar.gz" |
    tar -C "${DST}" --strip-components 1 -xz
  command -v desktop-file-edit >/dev/null && desktop-file-edit \
    --set-name="ParaView v${VER}" \
    --set-icon="${DST}/share/icons/hicolor/96x96/apps/paraview.png" \
    --set-key=Exec --set-value="${DST}/bin/paraview %f" \
    --set-key=TryExec --set-value="${DST}/bin/paraview" \
    --set-key=StartupWMClass --set-value="${DST}/bin/paraview" \
    "${DST}/share/applications/org.paraview.ParaView.desktop"

  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
)

#: REFPROP
(
  set -euo pipefail
  PKG=REFPROP
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${PREFIX}/opt/${PKG}"

  # There should be REFPROP.tar.xz at the destination with REFPROP/FORTRAN/ inside
  tar -C $(dirname "${DST}") -xJf "${DST}.tar.xz"
  git clone --recurse-submodules https://github.com/usnistgov/REFPROP-cmake.git "${SRC}"
  stow --dir="${DST}" --target="${SRC}" .

  mkdir -p "${SRC}/build"
  cd "${SRC}/build"

  source "${SPACK_ROOT}/share/spack/setup-env.sh"
  spack load cmake python py-numpy py-six

  cmake .. -DCMAKE_BUILD_TYPE=Release
  cmake --build . --config Release

  mv -f librefprop.* *.h "${DST}/"
  rm -rf "${SRC}"
)

#: spack
(
  set -euo pipefail
  VER=1.2.0

  mkdir -p "${SPACK_ROOT}"
  curl -sL "https://github.com/spack/spack/releases/download/v${VER}/spack-${VER}.tar.gz" |
    tar -C "${SPACK_ROOT}" --strip-components 1 -xz

  source "${SPACK_ROOT}/share/spack/setup-env.sh"
  # module load triton/2025.1-gcc gcc/13.3.0 openmpi/5.0.3 patch/2.7.6 flex/2.6.4
  spack compiler find
)

#: vscode
(
  set -euo pipefail
  PKG=code
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${DST}/share/"{bash-completion/completions,zsh/site-functions}/
  curl -sL 'https://code.visualstudio.com/sha/download?build=stable&os=linux-x64' |
    tar -C "${DST}" --strip-components 1 -xz
  curl -sLO "https://github.com/microsoft/vscode/raw/refs/heads/main/resources/linux/${PKG}.desktop" \
    --output-dir "${DST}/share/applications/" --create-dirs

  mv -f "${DST}/resources/completions/bash/${PKG}" "${DST}/share/bash-completion/completions/${PKG}.bash"
  mv -f "${DST}/resources/completions/zsh/"* "${DST}/share/zsh/site-functions/"
  sed -i "
    s|@@NAME_LONG@@|Visual Studio Code|g
    s|@@NAME@@|code|g
    s|@@NAME_SHORT@@|Code|g
    s|@@EXEC@@|${DST}/bin/code --no-sandbox|g
    s|@@ICON@@|${DST}/resources/app/resources/linux/code.png|g
  " "${DST}/share/applications/${PKG}.desktop"

  printf '^(?!/(bin|share)($|/)).*\n' >"${DST}/.stow-local-ignore"
  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
)

#: zsh
(
  set -euo pipefail
  PKG=zsh
  SRC="${TMPDIR}/${USER}/${PKG}"
  DST="${STOW_PKGS}/${PKG}"

  mkdir -p "${SRC}"
  curl -sL "https://sourceforge.net/projects/zsh/files/latest/download" |
    tar -C "${SRC}/" --strip-components 1 -xJ

  cd "${SRC}"
  "${SRC}/configure" --prefix="${DST}"

  make
  mkdir -p "${DST}"
  make install

  stow --dir=$(dirname "${DST}") --target="${PREFIX}" --restow "${PKG}"
  rm -rf "${SRC}"
)
