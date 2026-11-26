#######################################################################################################################
# region Imports
{ config, pkgs, inputs, ... }:
let
#  comfy-ui = builtins.fetchTarball "https://github.com/utensils/comfyui-nix/archive/main.tar.gz";
  anycubic-slicer-next =
    pkgs.unstable.callPackage ../../../modules/anycubic-slicer-next/package.nix {
      version = "1:2.0.0.6";
      srcPath = "pool/main/a/anycubicslicernext/AnycubicSlicerNext_linux-v2.0.0.6-20261030105113.deb";
      srcHash = "sha256-/bE0pOEfrX55XI1CVSDOEwUyHMwL8TdaZRoVE/iFRng=";
    };
in
{
  networking.hostName = "helios";
  imports =
    [
      ./hardware-configuration.nix
      ../../../config/root
      inputs.home-manager.nixosModules.home-manager
    ];

  #####################################################################################################################
  # region NixOS config
  # sudo nix-channel --add https://channels.nixos.org/nixos-26.05 nixos            CURRENT CHANNEL
  # sudo nix-channel --add https://channels.nixos.org/nixos-26.05-small nixos      -

  # sudo nix-channel --add https://channels.nixos.org/nixos-unstable nixos         -
  # sudo nix-channel --add https://channels.nixos.org/nixos-unstable-small nixos   -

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
  # region systemdboot, sddm & hyprland
  boot = {
    # second LUKS drive, this ISN'T generated in hardware-configuration.nix SO IT MUST BE DESCRIBED HERE
    initrd.luks.devices.cryptdata2.device = "/dev/disk/by-uuid/978907d3-46fb-4e12-a36a-b6f34b7d85e6";

    loader = {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 5;  # ESP is 260MiB, limit to 5 nixos generations
      efi.canTouchEfiVariables = true;
    };
  };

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

  programs.uwsm.enable = true;
  programs.xwayland.enable = true;
  programs.hyprland = {
    enable = true;
    withUWSM = true; # Universal Wayland Session Manager, enables systemd integration
    xwayland.enable = true;
  };


  #####################################################################################################################
  # region GPU Support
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
  # region User & System
  users.groups.plugdev = {};
  users.users."sv" = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "docker" "plugdev" ];
    packages = with pkgs; [];
  };

  #####################################################################################################################
  # region Enable networking & bluetooth
  networking.networkmanager.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true; # PulseAudio support, needed for Kate among others
    jack.enable = true;     # optional, for JACK host in Audacity
  };

  services.udisks2.enable = true; # Required by Dolphin to show mounted devices
  virtualisation.docker.enable = true; # Required to enable docker service


  #####################################################################################################################
  # region Packages
  environment.systemPackages = with pkgs; [
    # Flake imports
    anycubic-slicer-next                  # 2026-11-18 | Anycubic's OrcaSlicer fork (flake, FHS-wrapped .deb)

    # ABCD
    alsa-utils                            # 2026-09-08 | provides `arecord` voice recording command, used by Whisper for STT
    anki                                  # 2026-09-08 | Flashcard Spaced-repetition
    antigravity                           # 2026-10-30 | Agentic development platform from Google
    audacity                              # 2026-09-08 | simple audio recorder/editor

    bat                                   # 2026-09-10 | Improved cat
    blanket                               # 2026-09-08 | Whitenoise audio
    blender                               # 2026-09-08 | 3D modeller
    bluetui                               # 2026-09-08 | Bluetooth TUI
    brave                                 # 2026-09-08 | Privacy centric chromium-based webbrowser
    brightnessctl                         # 2026-09-08 | Used by hyprland to change laptop brightness
    btop                                  # 2026-09-08 | Improved top, real-time process statistics

    cliphist                              # 2026-09-08 | Clipboard history
    cmake                                 # 2026-09-08 | c/c++ build configuration system
    contrast                              # 2026-09-08 | WCAG color contrast testing tool
#    comfy-ui

    davinci-resolve                       # 2026-09-08 | Video editor
    discord                               # 2026-09-08 | Degenerate gamer communication platform
    docker                                # 2026-09-08 | Container management tool
    drawio                                # 2026-09-08 | ERD/UML diagram drawing

    ###########################################################################
    # EFGH
    efibootmgr                            # 2026-10-11 | EFI boot management tool

    fastfetch                             # 2026-09-08 | Display system info
    file                                  # 2026-09-24 | Basic Linux util for file type identificaition
    freecad                               # 2026-11-24 | General purpose Open Source 3D CAD/MCAD/CAx/CAE/PLM modeler

    ghostty                               # 2026-09-08 | Terminal emulator (main)
    git                                   # 2026-09-08 | Version control system
    git-fame                              # 2026-09-11 | Git contribution statistic
    gource                                # 2026-09-11 | Git contribution timeline visualizer

    hyprland                              # 2026-09-08 | Hyprland, Tiling window manager
    hypridle                              # 2026-09-08 | Hyprland sleep
    hyprlock                              # 2026-09-08 | Hyprland screenlock
    hyprpaper                             # 2026-09-08 | Hyprland wallpaper
    hyprpicker                            # 2026-10-09 | Hyprland colorpicker
    hyprshot                              # 2026-09-08 | Hyprland screenshots
    hyprsunset                            # 2026-09-08 | Hyprland bluelight/brightness adjustmento

    ###########################################################################
    # IJKL
    jetbrains.webstorm                    # 2026-09-08 | JetBrains IDE Node
    #jetbrains.clion                       # 2026-09-08 | JetBrains IDE C/C++  temporarily removed due to dependencies on unmaintained components (security issue): https://github.com/NixOS/nixpkgs/issues/590447
    jetbrains.phpstorm                    # 2026-09-08 | JetBrains IDE PHP
    jetbrains.rust-rover                  # 2026-10-04 | JetBrains IDE Rust

    kdePackages.ark                       # 2026-10-03 | File archiver by KDE (extract options in Dolphin for .zip files)
    kdePackages.dolphin                   # 2026-09-08 | File manager
    kdePackages.ffmpegthumbs              # 2026-09-24 | Video thumbnails (mp4, mkv, webm...)
    kdePackages.filelight                 # 2026-09-08 | Disk use visualizer
    kdePackages.kalm                      # 2026-09-08 | BREATHING
    kdePackages.kate                      # 2026-09-08 | Textfile viewer
    kdePackages.kcalc                     # 2026-09-08 | Calculator
    kdePackages.kdegraphics-thumbnailers  # 2026-09-24 | PDF/PS previews, RAW camera images
    kdePackages.kimageformats             # 2026-09-24 | Image thumbnails (webp, tiff...)
    kdePackages.kio-extras                # 2026-09-24 | broader KIO previews/protocols, general polish
    kdePackages.okular                    # 2026-09-08 | PDF viewer
    kdePackages.qtimageformats            # 2026-10-04 | KDE Dolphin previews: WebP, TIFF, TGA, MNG
    kitty                                 # 2026-09-08 | Terminal emulator (backup for Ghostty)
    krita                                 # 2026-09-08 | Digital art tool

    libreoffice                           # 2026-09-08 | Office application suite
    lshw                                  # 2026-09-08 | list hardware info, lsusb & lspci
    lutris                                # 2026-10-16 | Gaming platform for Ubisoft Connect games
    lxmenu-data                           # 2026-10-04 | lxde data, needed for mimeapps associations (few KB, menu XML + directory files)

    ###########################################################################
    # MNOP
    nfs-utils                             # 2026-11-16 | Linux user-space NFS (Network File System) utilities
    nodejs                                # 2026-09-24 | JS execution outside of browser engines
    nomacs                                # 2026-09-08 | image viewer
    nssTools                              # 2026-10-02 | CLI utils for Mozilla’s NSS crypto library (certutil, pk12util etc.)
    numlockx                              # 2026-09-18 | set numlock on by default

    obsidian                              # 2026-09-08 | Note taking app
    obs-studio                            # 2026-09-08 | Screenrecording
    openai-whisper                        # 2026-09-08 | Speach-to-Text
    openssl                               # 2026-09-24 | Secure communications and random hex generation
    pavucontrol                           # 2026-09-08 | PulseAudio volume control
    pciutils                              # 2026-09-08 | lsusb command for USB devices
    php                                   # 2026-11-09 | HTML-embedded scripting language
    phpPackages.composer                  # 2026-10-04 | Dependency Manager for PHP
    pipewire                              # 2026-09-24 | Linux audio
    playerctl                             # 2026-09-08 | Used by hyprland to control MPRIS-enabled media (spotify pause/resume)
    pnpm                                  # 2026-09-24 | parallel npm
    prismlauncher                         # 2026-10-15 | launcher for Minecraft
    proton-vpn-cli                        # 2026-09-08 | VPN client
    #protontricks                          # 2026-10-15 | wrapper for running Winetricks commands for Proton-enabled games
    #pureref                               # 2026-09-08 | imageboard for art references
    python3                               # 2026-09-08 | Python interpreter

    ###########################################################################
    # QRST
    rofi                                  # 2026-09-08 | Dynamic menu for app lauching
    rofimoji                              # 2026-09-08 | Rofi clipboard & emoji list

    scrcpy                                # 2026-09-08 | Display & Control Android Devices
    spotify                               # 2026-09-08 | Music streaming client
    sqlite                                # 2026-11-25 | Christian RDBMS SQL database tool
    starship                              # 2026-09-08 | Prompt string replacer
    steam                                 # 2026-09-08 | PC Games
    swaynotificationcenter                # 2026-09-08 | Sway notification manager

    tailscale                             # 2026-10-12 | Mesh VPN built on WireGuard
    tmux                                  # 2026-09-08 | Terminal Multiplexer
    tree                                  # 2026-09-10 | ls as tree view

    ###########################################################################
    # UVWXYZ
    unzip                                 # 2026-10-30 | Extraction utility for archives compressed in .zip format
    usbutils                              # 2026-09-08 | lspci command for PCIe devices

    virtualbox                            # 2026-09-08 | VM management tool
    vim                                   # 2026-10-16 | Text editor
    vlc                                   # 2026-09-08 | VLC media player

    waybar                                # 2026-09-08 | Wayland taskbar
    wine                                  # 2026-10-15 | Windows API on top of X, OpenGL, and Unix
    wl-clipboard                          # 2026-09-08 | Command-line copy/paste util (used by scripts, like whisper STT)
    wshowkeys                             # 2026-09-08 | Keyboard input UI display

    xnconvert                             # 2026-09-08 | Bulk image converter
    xrandr                                # 2026-10-22 | CLI to edit x11 behavior (meant for xwayland)

    #zen                                   # 2026-09-08 | Privacy centric firefox-based webbrowser # DOESN'T WORK
    zip                                   # 2026-10-30 | Compressor/archiver for creating and modifying zipfiles
  ];

  fonts = {
    enableDefaultPackages = true;   # DejaVu, Liberation, etc.

    fontconfig.defaultFonts = {
      sansSerif = [ "Noto Sans" ];
      monospace = [ "JetBrainsMono Nerd Font" ];
      emoji = [ "Noto Color Emoji" ];
    };

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      noto-fonts-color-emoji
      noto-fonts
      font-awesome
      liberation_ttf
    ];
  };

  # Set your time zone.
  time.timeZone = "Europe/Amsterdam";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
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
}
