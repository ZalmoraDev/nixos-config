{
  description = "Nixos setup for building my host specific setups with stable/unstable packages.
  Dotfiles aren't nix declared but are re-used from normal system configs. Not everything is flake based. ";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11"; # '_' prefix name for `packages.nix` files
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable"; # 'U' prefix name for `packages.nix` files

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

# TODO: Research & document this @inputs syntax logic
  outputs = { nixpkgs, ... }@inputs:
  let
    # Function naming an creating host-based builds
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
