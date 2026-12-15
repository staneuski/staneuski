{
  lib,
  openfoam-unwrapped,
  fetchFromGitHub,
  nix-update-script,

  flex, metis, mpi, parmetis, scotch, zlib,

  version ? "14",
  rev ? "e6a60ffdbde578fc62e62449e04659b7612dca26",
  hash ? "sha256-gfAK9adIMD9YHdp1VVDh3FuAgIP9dkqUxSEn7tF6nC4=",
}:
openfoam-unwrapped.overrideAttrs (
  finalAttrs: prev: {
    pname = "openfoam";
    inherit version;

    meta = prev.meta // {
      description = "Open source computational fluid dynamics toolkit";
      homepage = "https://openfoam.org";
      downloadPage = "https://github.com/OpenFOAM/OpenFOAM-${version}";
      changelog = "https://openfoam.org/release/${version}";
      maintainers = with lib.maintainers; [ staneuski ];
      platforms = [ "x86_64-linux" ];
    };

    src = fetchFromGitHub {
      owner = "OpenFOAM";
      repo = "OpenFOAM-${version}";
      inherit rev hash;
    };

    passthru.updateScript = nix-update-script { };

    nativeBuildInputs = [ flex mpi mpi.dev ];
    buildInputs = [ flex metis parmetis (scotch.override { withPtScotch = true; }) zlib ];
    propagatedBuildInputs = [ mpi mpi.dev ];
    propagatedUserEnvPkgs = [ mpi mpi.dev ];
    dontFixup = false;

    patchPhase = ''
      runHook prePatch

      patchShebangs --build source
      (
        cd source
        ./bin/tools/foamConfigurePaths \
          --dependency METIS=system \
          --dependency PARMETIS=system \
          --dependency ParaView=none \
          --dependency SCOTCH=system \
          --dependency ZOLTAN=none
      )

      # the store is read-only, collect user builds elsewhere
      substituteInPlace source/wmake/wmake --replace-fail \
        'WM_COLLECT_DIR=$WM_PROJECT_DIR/platforms/' \
        'WM_COLLECT_DIR=''${TMPDIR:-/tmp}/wmakeCollect/'

      export HOME="$PWD/builduser"
      mkdir -p "$HOME/OpenFOAM"
      mv source "$HOME/OpenFOAM/OpenFOAM-${version}"

      runHook postPatch
    '';

    postInstall = ''
      substituteInPlace $OUT_DIR/etc/bashrc --replace-fail \
        'WM_THIRD_PARTY_DIR=$WM_PROJECT_INST_DIR/$WM_THIRD_PARTY-$WM_PROJECT_VERSION' \
        'WM_THIRD_PARTY_DIR=$HOME/.local/share/OpenFOAM/ThirdParty'

      mkdir -p $out/etc/profile.d
      cat > $out/etc/profile.d/foam.sh <<EOF
      foam${version}() {
        export PATH="${mpi}/bin:\$PATH"
        [ -n "\$ZSH_VERSION" ] &&
          setopt local_options no_nomatch
        source "$OUT_DIR/etc/bashrc"
      }
      EOF
    '';
  }
)
