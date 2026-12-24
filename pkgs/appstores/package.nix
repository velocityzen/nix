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
  pname = "appstores";
  inherit (release) version src;

  # The archive holds the binary alone, at its top.
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 appstores "$out/bin/appstores"
    runHook postInstall
  '';

  # The macOS binary is signed and each Linux one is static, so fixup must
  # not change them.
  dontFixup = true;

  # appstores --version must print the version. The macOS binary runs on
  # macOS 27 or later alone, so on an older Mac this check fails.
  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "Releases, downloads, crashes and reviews of all your App Store apps";
    inherit (release) homepage platforms;
    mainProgram = "appstores";
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
