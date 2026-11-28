{
  description = "Native Nix package for the prebuilt Tarn browser";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      tarn = pkgs.callPackage ./nix/package.nix { };
    in
    {
      packages.x86_64-linux = {
        default = tarn;
        inherit tarn;
        tarn-nvidia = tarn.override { nvidiaCompat = true; };
      };
    };
}
