{
  lib,
  stdenvNoCC,
  callPackage,
  versionCheckHook,
}:

let
  release = callPackage ../../lib/github-release.nix { } ./sources.json;
in
stdenvNoCC.mkDerivation {
  pname = "runners";
  inherit (release) version src;

  # The archive holds the binary alone, at its top.
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 runners "$out/bin/runners"
    runHook postInstall
  '';

  # The macOS binary is signed and each Linux one is static, so fixup must
  # not change them.
  dontFixup = true;

  # runners --version must print the version. The macOS binary runs on
  # macOS 27 or later alone, so on an older Mac this check fails.
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "See every CI run that is still going, down to the job and its runner";
    inherit (release) homepage platforms;
    mainProgram = "runners";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
