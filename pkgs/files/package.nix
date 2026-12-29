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
  pname = "files";
  inherit (release) version src;

  # The archive holds the binary alone, at its top.
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 files "$out/bin/files"
    runHook postInstall
  '';

  # The macOS binary is signed and each Linux one is static, so fixup must
  # not change them.
  dontFixup = true;

  # files --version must print the version. The macOS binary runs on
  # macOS 27 or later alone, so on an older Mac this check fails.
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Compare, copy and sync folders, and sort photos, music and videos by tags";
    inherit (release) homepage platforms;
    mainProgram = "files";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
