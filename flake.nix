# flake.nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, ... }@inputs:
  let
    mkHost = { path, system ? "x86_64-linux" }: nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        path
        ./modules
        { nixpkgs.overlays = [ self.overlays.default ]; }
      ];
    };
  in {
    overlays.default = import ./overlays { inherit inputs; };

    nixosConfigurations = {
      hetzner  = mkHost { path = ./hosts/servers/hetzner; };
      helios   = mkHost { path = ./hosts/workstations/helios; };
      hyperion = mkHost { path = ./hosts/workstations/hyperion; };
      centos   = mkHost { path = ./hosts/vms/centos; };
    };
  };
}