# A package's file from its GitHub release, for the system that the package
# is built for. The package's sources.json names the repo and the release,
# and gives each system's file and its hash. scripts/bump writes it.
{
  lib,
  fetchurl,
  stdenvNoCC,
}:

sources:
let
  release = lib.importJSON sources;
  inherit (stdenvNoCC.hostPlatform) system;
  file =
    release.files.${system}
      or (throw "${release.repo} ${release.version} has no file for ${system}");
  # A file's name can have the version in it, as {version}.
  name = lib.replaceStrings [ "{version}" ] [ release.version ] file.name;
in
{
  inherit (release) version;
  homepage = "https://github.com/${release.repo}";
  platforms = lib.attrNames release.files;
  src = fetchurl {
    url = "https://github.com/${release.repo}/releases/download/${release.tag}/${name}";
    inherit (file) hash;
  };
}
