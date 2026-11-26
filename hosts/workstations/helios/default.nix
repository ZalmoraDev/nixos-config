#######################################################################################################################
# region Imports
{ config, pkgs, inputs, ... }:
{
  imports =
    [
      ./hardware-configuration.nix                  # Hardware config
      ./packages.nix                                # System packages
      ../../../config/root                          # Root files
      inputs.home-manager.nixosModules.home-manager # Dotfiles
    ];



  #####################################################################################################################
  # region System
  # sudo nix-channel --add https://channels.nixos.org/nixos-26.05 nixos            CURRENT CHANNEL
  # sudo nix-channel --add https://channels.nixos.org/nixos-26.05-small nixos      -

  # sudo nix-channel --add https://channels.nixos.org/nixos-unstable nixos         -
  # sudo nix-channel --add https://channels.nixos.org/nixos-unstable-small nixos   -

  networking.hostName = "helios";
  system.stateVersion = "26.05"; # Do NOT change this value
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  nixpkgs.config.allowUnfree = true;
  programs.nix-ld.enable = true; # Allow running non-nix packaged dynamic libraries

  # Home manager
  home-manager = {
    users.sv = import ../../../config/home/sv;
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "nixos-backup";
  };

  # Set ownership of /etc/nixos to 'users' group, so sudo is not needed for editing
  system.activationScripts.nixosConfigOwnership.text = "chown -R sv:users /etc/nixos; chmod -R g+rwx /etc/nixos";



  #####################################################################################################################
  # region Users
  users.groups.plugdev = {}; # Needed for udev entry
  users.users."sv" = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "docker" "plugdev" ];
    packages = with pkgs; [];
  };



  #####################################################################################################################
  # region Boot
  boot = {
    # second LUKS drive, this ISN'T generated in hardware-configuration.nix SO IT MUST BE DESCRIBED HERE
    initrd.luks.devices.cryptdata2.device = "/dev/disk/by-uuid/978907d3-46fb-4e12-a36a-b6f34b7d85e6";

    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 5;  # ESP is 260MiB, limit to 5 nixos generations
      efi.canTouchEfiVariables = true;
    };
  };



  #####################################################################################################################
  # region Display
  # configuration in ../../../config/root/
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;

    # Required for custom 'silent' theme
    package = pkgs.kdePackages.sddm;
    extraPackages = with pkgs.kdePackages; [ qtsvg qtvirtualkeyboard qtmultimedia ];
  };

  # Configure keymap in X11
  services.xserver = {
    xkb = {
      layout = "us";
      variant = "";
    };

    # Correct displays for SDDM
    displayManager.setupCommands = ''
      ${pkgs.xorg.xrandr}/bin/xrandr \
        --output eDP-1  --mode 2560x1600 --rate 165.02 --scale 0.8x0.8 --pos 0x0 \
        --output HDMI-1 --mode 2560x1440 --rate 143.93 --pos 2048x0 --primary \
        --output DP-1   --mode 1920x1080 --rate 60 --rotate right --pos 4608x0
    '';
  };

  programs.uwsm.enable = true;
  programs.xwayland.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true; # Universal Wayland Session Manager, enables systemd integration
    xwayland.enable = true;
  };



  #####################################################################################################################
  # region GPU
  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
#      powerManagement.finegrained = true;
#      prime = {
#        offload.enable = true;
#        offload.enableOffloadCmd = true;   # nvidia-offload wrapper
#        intelBusId = "PCI:0:2:0";
#        nvidiaBusId = "PCI:1:0:0";
#      };

      open = true;
    };
  };
  services.xserver.videoDrivers = ["nvidia"];



  #####################################################################################################################
  # region Services
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true; # PulseAudio support, needed for Kate among others
    jack.enable = true;     # optional, for JACK host in Audacity
  };

  services.udisks2.enable = true; # Required by Dolphin to show mounted devices
  virtualisation.docker.enable = true; # Required to enable docker service

  # udev rules for flashing custom keyboard with Oryx firmware
  services.udev.extraRules = ''
    # Rules for Oryx web flashing and live training
    KERNEL=="hidraw*", ATTRS{idVendor}=="16c0", MODE="0664", GROUP="plugdev"
    KERNEL=="hidraw*", ATTRS{idVendor}=="3297", MODE="0664", GROUP="plugdev"

    # Legacy rules for live training over webusb (not needed for firmware v21+)
    SUBSYSTEM=="usb", ATTR{idVendor}=="3297", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="3297", ATTR{idProduct}=="1969", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="feed", ATTR{idProduct}=="1307", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="feed", ATTR{idProduct}=="6060", GROUP="plugdev"

    # Wally flashing rules for the Ergodox EZ
    ATTRS{idVendor}=="16c0", ATTRS{idProduct}=="04[789B]?", ENV{ID_MM_DEVICE_IGNORE}="1"
    ATTRS{idVendor}=="16c0", ATTRS{idProduct}=="04[789A]?", ENV{MTP_NO_PROBE}="1"
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="16c0", ATTRS{idProduct}=="04[789ABCD]?", MODE:="0666"
    KERNEL=="ttyACM*", ATTRS{idVendor}=="16c0", ATTRS{idProduct}=="04[789B]?", MODE:="0666"

    # Keymapp / Wally flashing rules for the Moonlander and Planck EZ
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="df11", MODE:="0666", SYMLINK+="stm32_dfu"
    # Keymapp flashing rules for the Voyager
    SUBSYSTEMS=="usb", ATTRS{idVendor}=="3297", MODE:="0666", SYMLINK+="ignition_dfu"
    '';



  #####################################################################################################################
  # region Networking & Bluetooth
  networking.networkmanager.enable = true;
  services.openssh.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };



  #####################################################################################################################
  # region Fonts & locale

  fonts = {
    enableDefaultPackages = true;   # DejaVu, Liberation, etc.
    fontconfig.defaultFonts = {
      sansSerif = [ "Noto Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  time.timeZone = "Europe/Amsterdam";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "nl_NL.UTF-8";
      LC_IDENTIFICATION = "nl_NL.UTF-8";
      LC_MEASUREMENT = "nl_NL.UTF-8";
      LC_MONETARY = "nl_NL.UTF-8";
      LC_NAME = "nl_NL.UTF-8";
      LC_NUMERIC = "nl_NL.UTF-8";
      LC_PAPER = "nl_NL.UTF-8";
      LC_TELEPHONE = "nl_NL.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };
}
