# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
  let
    mkHost = { path, system ? "x86_64-linux" }: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        path
        {
          nixpkgs.overlays = [
            (final: prev: {
              unstable = import inputs.nixpkgs-unstable {
                system = prev.stdenv.hostPlatform.system;
                config = prev.config;
              };
            })
          ];
        }
      ];
    };
  in {
    nixosConfigurations = {
      helios = mkHost { path = ./hosts/workstations/helios; };

      # Add these once each directory has a default.nix:
      # hetzner  = mkHost { path = ./hosts/servers/hetzner-vps; };
      # hyperion = mkHost { path = ./hosts/workstations/hyperion; };
      # centos   = mkHost { path = ./hosts/vms/centos; };
    };
  };
}
