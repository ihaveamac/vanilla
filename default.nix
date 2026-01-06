{ pkgs ? import <nixpkgs> {} }:

{
  vanilla = pkgs.callPackage ./package.nix {};
}
