{ callPackage }:

callPackage ../../lib/mac-app.nix { } {
  pname = "archives";
  app = "Archives.app";
  sources = ./sources.json;
  meta.description = "Archive extractor";
}
