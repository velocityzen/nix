# velocityzen/nix

Nix packages for velocityzen's apps. This repository is a Nix flake: a project that names its packages in `flake.nix`. It does for Nix what [velocityzen/homebrew-tap](https://github.com/velocityzen/homebrew-tap) does for Homebrew.

Each package below names the systems that it is for. Nix does not compare your macOS version with the version that an app needs, so make sure that your Mac has that version. `nix profile` puts each app in `~/.nix-profile/Applications`.

## Contents

- [Plays](#plays)
- [Wool](#wool)
- [Archives](#archives)
- [Runners](#runners)
- [App Stores](#app-stores)
- [Files](#files)
- [Use the flake in your configuration](#use-the-flake-in-your-configuration)
- [Apps that update themselves](#apps-that-update-themselves)
- [A new release](#a-new-release)
- [A new nixpkgs](#a-new-nixpkgs)
- [A new package](#a-new-package)

## Plays

<img src="https://raw.githubusercontent.com/velocityzen/Plays/main/docs/images/icon.png" width="96" alt="Plays">

[Plays](https://github.com/velocityzen/Plays) is a video and audio player that plays many files at once, side by side.

```bash
nix profile install github:velocityzen/nix#plays
```

For Apple silicon with macOS 11 or later. On Linux, use the flake in the Plays repository, which builds Plays from source:

```bash
nix profile install github:velocityzen/Plays
```

## Wool

<img src="https://raw.githubusercontent.com/velocityzen/Wool/main/docs/images/icon.png" width="96" alt="Wool">

[Wool](https://github.com/velocityzen/Wool) is a menu bar app that locks your screen and keyboard while you clean them.

```bash
nix profile install github:velocityzen/nix#wool
```

For Apple silicon with macOS 26 or later.

## Archives

<img src="https://raw.githubusercontent.com/velocityzen/Archives/main/docs/images/icon.png" width="96" alt="Archives">

[Archives](https://github.com/velocityzen/Archives) is an app that extracts ZIP, 7-Zip, RAR, TAR and other archives with the macOS libarchive library.

```bash
nix profile install github:velocityzen/nix#archives
```

For Apple silicon with macOS 27 or later.

## Runners

<img src="docs/images/runners.svg" width="96" alt="Runners">

[Runners](https://github.com/velocityzen/Runners) is a command line tool that shows each active CI run, with its jobs and runners.

```bash
nix profile install github:velocityzen/nix#runners
```

To run it once without installing it:

```bash
nix run github:velocityzen/nix#runners
```

For Apple silicon with macOS 27 or later, and for Linux on x86_64 and aarch64. On an older Mac, the build fails, because its last step runs `runners --version`.

## App Stores

<img src="docs/images/appstores.svg" width="96" alt="App Stores">

[App Stores](https://github.com/velocityzen/appstores) is a command line tool that shows the releases, downloads, crashes and reviews of all your App Store apps.

```bash
nix profile install github:velocityzen/nix#appstores
```

To run it once without installing it:

```bash
nix run github:velocityzen/nix#appstores
```

For Apple silicon with macOS 27 or later, and for Linux on x86_64 and aarch64. On an older Mac, the build fails, because its last step runs `appstores --version`.

## Files

<img src="docs/images/files.svg" width="96" alt="Files">

[Files](https://github.com/velocityzen/files) is a command line tool that compares, copies and syncs folders, and sorts photos, music and videos by their tags.

```bash
nix profile install github:velocityzen/nix#files
```

To run it once without installing it:

```bash
nix run github:velocityzen/nix#files
```

For Apple silicon with macOS 27 or later, and for Linux on x86_64 and aarch64. On an older Mac, the build fails, because its last step runs `files --version`.

## Use the flake in your configuration

Add the flake as an input of your own flake:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    velocityzen.url = "github:velocityzen/nix";
    velocityzen.inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

Then add its overlay to nixpkgs. The overlay gives `pkgs` the packages `plays`, `wool`, `archives`, `runners`, `appstores` and `files`. This nix-darwin module gets `inputs` from `specialArgs`:

```nix
{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.velocityzen.overlays.default ];
  environment.systemPackages = with pkgs; [
    plays
    wool
    archives
    runners
    appstores
    files
  ];
}
```

nix-darwin puts the apps in `/Applications/Nix Apps`.

## Apps that update themselves

Plays, Wool and Archives update themselves. The Nix store is read-only, so an app that Nix installed cannot replace itself. Update the apps with Nix:

```bash
nix profile upgrade --all
```

## A new release

Each day, the Bump workflow points each package at the newest release of its app, and commits each change. Then it starts the Check workflow, which builds the packages. To bump at once, run the workflow by hand: Actions → Bump → Run workflow.

You can also bump on your Mac. You need `jq`, and `gh` signed in to GitHub.

```bash
scripts/latest runners
scripts/bump runners 0.5.0
git commit -S -am "Runners 0.5.0"
git push
```

`scripts/bump` takes each hash from the SHA-256 that GitHub gives for the file. If GitHub has no SHA-256 for a file, the script downloads the file and hashes it.

## A new nixpkgs

`flake.lock` pins nixpkgs to one commit of nixpkgs-unstable, so each build uses the same build tools. Each Monday, the Lock workflow points `flake.lock` at the newest nixpkgs-unstable. It runs the Check workflow with the new `flake.lock` first. If each package builds with it, the workflow commits the new `flake.lock`. To update at once, run the workflow by hand: Actions → Lock → Run workflow.

## A new package

1. Make a folder in `pkgs` with the package's name. The flake finds each package there.
2. Write its `package.nix`. For a macOS app in a DMG, call `lib/mac-app.nix`, as `pkgs/wool/package.nix` does.
3. Write its `sources.json` with the repository, the release tag, the version and the file for each system. Leave each hash empty.
4. If a file's name has the version in it, write `{version}` there, as `pkgs/plays/sources.json` does.
5. Run `scripts/bump NAME TAG` to fill in the hashes.
6. Add the package to the build matrix in `.github/workflows/check.yml`.
