{
  lib,
  stdenv,
  fetchFromGitHub,
  fetchurl,
  makeWrapper,
  patchelf,
  clang,
  lld,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bloodlang";
  version = "0.0.19";

  src = fetchurl {
    url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-HtnBoi8mpd4EkBoM0qxOXchvx03BFRIx0wzAH4ihucg=";
  };

  source = fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    tag = "v${finalAttrs.version}";
    hash = "sha256-fkkoHXXP4HP/PY4C1gzUXuVzPj5fdqMgUkXZyRf23iE=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    makeWrapper
    patchelf
    clang
    lld
  ];

  # The std-store is tied to the hash of the blood executable, so patching the
  # interpreter invalidates the bundled one and it has to be rebuilt
  buildPhase = ''
    runHook preBuild
    for bin in blood blood-dev; do
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" $bin
    done

    rm -r std-store
    cp -r --no-preserve=mode $source checkout
    root=$PWD
    (
      cd checkout
      HOME=$(mktemp -d) BLOOD_DAEMON=0 BLOOD_CC=${lib.getExe clang} \
        $root/blood build --std-store $root/std-store
    )
    runHook postBuild
  '';

  # blood looks for std-store and share next to its own executable, and GNU ld
  # cannot link its objects
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/blood
    cp -r blood blood-dev std-store share $out/lib/blood
    for bin in blood blood-dev; do
      makeWrapper $out/lib/blood/$bin $out/bin/$bin \
        --set-default BLOOD_CC ${lib.getExe clang} \
        --suffix PATH : ${lib.makeBinPath [ lld ]}
    done
    runHook postInstall
  '';

  # Fixup must not change the executable after the std-store is built
  dontStrip = true;
  dontPatchELF = true;

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    (
      export HOME=$(mktemp -d) BLOOD_DAEMON=0
      cd $HOME
      $out/bin/blood new hello
      cd hello
      $out/bin/blood test
    )
    runHook postInstallCheck
  '';

  meta = {
    description = "Systems language that compiles to native code and WebAssembly";
    homepage = "https://blood-lang.org";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "blood";
  };
})
