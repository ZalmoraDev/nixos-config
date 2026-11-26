{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Outputs: the consumable results of this flake (NixOS host configurations).
  outputs = { nixpkgs, ... }@inputs:
  let
    mkHost = { path, system }: nixpkgs.lib.nixosSystem {
      # Architecture this host is built for.
      inherit system;
      specialArgs = { inherit inputs; };

      # Host module plus the pkgs.unstable namespace from nixpkgs-unstable.
      modules = [ path { nixpkgs.overlays = [
            (_: prev: {
              unstable = import inputs.nixpkgs-unstable { inherit system; config = prev.config; };
            })
          ]; } ];
    };
  in {
    nixosConfigurations = {
      # sudo nixos-rebuild switch --flake .#workstation-helios
      workstation-helios = mkHost { path = ./hosts/workstations/helios; system = "x86_64-linux"; };
    };
  };
}