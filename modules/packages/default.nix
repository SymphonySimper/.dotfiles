{ inputs, systems, ... }:
let
  inherit (inputs) nixpkgs;

  forAllSystems = nixpkgs.lib.genAttrs systems;
in
forAllSystems (
  system:
  let
    pkgs = import nixpkgs { inherit system; };
  in
  {
    baku = pkgs.callPackage ./baku.nix { };
    bentopdf = pkgs.callPackage ./bentopdf.nix { };
    bloodlang = pkgs.callPackage ./bloodlang.nix { };
    nixpkgs-review-pr = pkgs.callPackage ./nixpkgs-review-pr.nix { };
    ocr = pkgs.callPackage ./ocr.nix { };
    vidconv = pkgs.callPackage ./vidconv.nix { };
  }
)
