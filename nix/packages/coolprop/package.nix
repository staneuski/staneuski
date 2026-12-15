{
  lib,
  stdenv,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
}:

let
  version = "8.1.0";
  baseUrl = "https://sourceforge.net/projects/coolprop/files/CoolProp/${version}/shared_library";

  header = fetchurl {
    url = "${baseUrl}/CoolPropLib.h";
    hash = "sha256-5Gvx9qaeItJ54k39qrYM16aZ1/QZDiGp2FP8Azv18WQ=";
  };

  libName = "libCoolProp${stdenv.hostPlatform.extensions.sharedLibrary}";

  library =
    if stdenv.hostPlatform.isDarwin then
      fetchurl {
        url = "${baseUrl}/Darwin/64bit/${libName}";
        hash = "sha256-AV3Q+xNwb00pZRe8Bv23t2BKRG5ppngxLDuOpzYqaPY=";
      }
    else
      fetchurl {
        url = "${baseUrl}/Linux/64bit/${libName}";
        hash = "sha256-xfz86FQSCofY+4fCQTsqGEhRLPYIEM6zGEu9pYTG3Rc=";
      };
in
stdenvNoCC.mkDerivation {
  pname = "coolprop";
  inherit version;

  dontUnpack = true;
  dontBuild = true;

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/include/CoolProp/" "$out/lib"
    cp ${header} "$out/include/CoolProp/CoolPropLib.h"

    cp ${library} "$out/lib/${libName}"
    chmod +x "$out/lib/${libName}"
  '' + lib.optionalString stdenv.hostPlatform.isLinux ''
    # the prebuilt library's SONAME is libCoolProp.so.<major>
    ln -s "${libName}" "$out/lib/${libName}.${lib.versions.major version}"
  '' + lib.optionalString stdenv.hostPlatform.isDarwin ''
    install_name_tool -id "$out/lib/${libName}" "$out/lib/${libName}"
  '' + ''

    runHook postInstall
  '';

  meta = with lib; {
    description = "Open-source thermophysical property library (prebuilt shared library, not compiled from source)";
    homepage = "https://coolprop.org";
    license = licenses.mit;
    platforms = platforms.unix;
    sourceProvenance = with sourceTypes; [ binaryNativeCode ];
  };
}
