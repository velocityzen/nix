{ callPackage }:

callPackage ../../lib/mac-app.nix { } {
  pname = "wool";
  app = "Wool.app";
  sources = ./sources.json;
  meta.description = "Locks the screen and keyboard while you clean them";
}
