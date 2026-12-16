{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  zstd,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "baku";
  version = "0.7.2";

  src = fetchurl {
    url = "https://github.com/anomalyco/baku/releases/download/v${finalAttrs.version}/baku-${finalAttrs.version}-linux-x64.tar.zst";
    hash = "sha256-xggDumU39+TfuM/ha83U5EwKKbDR1PDzPULfqzOfwMc=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    zstd
  ];

  buildInputs = [ stdenv.cc.cc.lib ];

  # Only bundled libraries that ba does not link (MaterialX GL, GPU denoisers) miss anything
  autoPatchelfIgnoreMissingDeps = [ "*" ];

  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir $out
    cp -r bin lib skills $out
    rm $out/lib/lib/libSDL3.so* # unused, and its dlopen notes crash autoPatchelf
    runHook postInstall
  '';

  # The bundled Vulkan loader does not search the NixOS driver path
  postFixup = ''
    wrapProgram $out/bin/ba \
      --suffix XDG_DATA_DIRS : /run/opengl-driver/share
  '';

  meta = {
    description = "Headless Blender for AI agents";
    homepage = "https://github.com/anomalyco/baku";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "ba";
  };
})
