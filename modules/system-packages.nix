# Split `environment.systemPackages` by where each package comes from.
#
# NixOS declares `environment.systemPackages` as `types.listOf types.package`,
# a single flat list, so it cannot be given sub-attributes of its own
# (`environment.systemPackages.stable = ...` is not a valid option path).
# These two options are the equivalent split:
#
#   systemPackages.stable   <- built with `pkgs`, the channel set
#   systemPackages.unstable <- built with the `unstable` set from nixpkgs-unstable
#
# Both are plain lists, concatenated into the real option below.
{ config, lib, ... }:
{
  options.systemPackages = {
    stable = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "System packages taken from the stable channel's `pkgs`.";
    };

    unstable = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "System packages taken from the nixpkgs-unstable package set.";
    };
  };

  config.environment.systemPackages =
    config.systemPackages.stable ++ config.systemPackages.unstable;
}
