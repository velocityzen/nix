{ lib, callPackage }:

callPackage ../../lib/mac-app.nix { } {
  pname = "plays";
  app = "Plays.app";
  sources = ./sources.json;
  meta = {
    description = "Video and audio player";
    license = lib.licenses.mit;
  };
}
