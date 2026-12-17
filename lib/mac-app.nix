# A macOS app from the DMG of its GitHub release, in $out/Applications. The
# release built, signed and notarized the app, so nothing here changes it.
{
  lib,
  stdenvNoCC,
  callPackage,
  _7zz,
}:

{
  pname,
  # The app's folder in the DMG, such as Wool.app.
  app,
  # The package's sources.json.
  sources,
  meta ? { },
}:
let
  release = callPackage ./github-release.nix { } sources;
in
stdenvNoCC.mkDerivation {
  inherit pname;
  inherit (release) version src;

  nativeBuildInputs = [ _7zz ];

  # The DMG is APFS, which undmg cannot read, so 7-Zip opens it. The DMG's
  # link to /Applications points out of the build folder, so it stays out.
  # 7-Zip exits with 1 for a warning alone, such as data after the end of
  # the image: the install phase fails if the app is not there.
  unpackPhase = ''
    runHook preUnpack
    7zz x -y -bd '-xr!Applications' "$src" || [ $? -eq 1 ]
    runHook postUnpack
  '';

  # 7-Zip can put the app in a folder named for the volume.
  installPhase = ''
    runHook preInstall
    found=$(find . -maxdepth 2 -type d -name '${app}' -print -quit)
    if [ -z "$found" ]; then
      echo "The DMG has no ${app}." >&2
      exit 1
    fi
    mkdir -p "$out/Applications"
    cp -R "$found" "$out/Applications/"
    runHook postInstall
  '';

  # Fixup would change files in the signed app.
  dontFixup = true;

  meta = {
    inherit (release) homepage platforms;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  }
  // meta;
}
