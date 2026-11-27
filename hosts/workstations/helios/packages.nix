{ pkgs, ... }:
let
  _ = pkgs.unstable;
  anycubic-slicer-next =
    _.callPackage ../../../modules/anycubic-slicer-next/package.nix {
      version = "1:2.0.0.6";
      srcPath = "pool/main/a/anycubicslicernext/AnycubicSlicerNext_linux-v2.0.0.6-20261030105113.deb";
      srcHash = "sha256-/bE0pOEfrX55XI1CVSDOEwUyHMwL8TdaZRoVE/iFRng=";
    };

  pureref = pkgs.callPackage ../../../modules/pureref/package.nix { };
in
{
  fonts.packages = with pkgs;[
    nerd-fonts.jetbrains-mono
    noto-fonts-color-emoji
    noto-fonts
    font-awesome
    liberation_ttf
  ];

  #####################################################################################################################
  # region Stable Packages

  # Legend (ISO 8601, YYYY-MM-DD):
  # Col1: Day package was added
  # Col2: Day package was removed (reset to 12 spaces '            ' (2 padding L+R & 10 char) if package is uncommented again)
  environment.systemPackages = with pkgs; [
    # External imports
    anycubic-slicer-next                  # 2026-11-18 |            | Anycubic's OrcaSlicer fork (flake, FHS-wrapped .deb)
    pureref                               # 2026-11-26 |            | imageboard for art references (AppImage)

    # ABCD
    #alsa-utils                           # 2026-09-08 | 2026-11-26 | provides `arecord` voice recording command, used by Whisper for STT <Not actively using STT keybind>
    anki                                  # 2026-09-08 |            | Flashcard Spaced-repetition
    audacity                              # 2026-09-08 |            | simple audio recorder/editor

    bat                                   # 2026-09-10 |            | Improved cat
    blanket                               # 2026-09-08 |            | Whitenoise audio
    _.blender                             # 2026-09-08 |            | 3D modeller
    bluetui                               # 2026-09-08 |            | Bluetooth TUI
    brave                                 # 2026-09-08 |            | Privacy centric chromium-based webbrowser
    brightnessctl                         # 2026-09-08 |            | Used by hyprland to change laptop brightness
    btop                                  # 2026-09-08 |            | Improved top, real-time process statistics

    cliphist                              # 2026-09-08 |            | Clipboard history
    cmake                                 # 2026-09-08 |            | c/c++ build configuration system
    contrast                              # 2026-09-08 |            | WCAG color contrast testing tool

    _.davinci-resolve                     # 2026-09-08 |            | Video editor
    discord                               # 2026-09-08 |            | Degenerate gamer communication platform
    docker                                # 2026-09-08 |            | Container management tool
    _.drawio                              # 2026-09-08 |            | ERD/UML diagram drawing

    ###########################################################################
    # EFGH
    efibootmgr                            # 2026-10-11 |            | EFI boot management tool

    fastfetch                             # 2026-09-08 |            | Display system info
    file                                  # 2026-09-24 |            | Basic Linux util for file type identificaition
    _.freecad                             # 2026-11-24 |            | General purpose Open Source 3D CAD/MCAD/CAx/CAE/PLM modeler

    ghostty                               # 2026-09-08 |            | Terminal emulator (main)
    git                                   # 2026-09-08 |            | Version control system
    git-fame                              # 2026-09-11 |            | Git contribution statistic
    gource                                # 2026-09-11 |            | Git contribution timeline visualizer

    hyprland                              # 2026-09-08 |            | Hyprland, Tiling window manager
    hypridle                              # 2026-09-08 |            | Hyprland sleep
    hyprlock                              # 2026-09-08 |            | Hyprland screenlock
    hyprpaper                             # 2026-09-08 |            | Hyprland wallpaper
    hyprpicker                            # 2026-10-09 |            | Hyprland colorpicker
    hyprshot                              # 2026-09-08 |            | Hyprland screenshots
    hyprsunset                            # 2026-09-08 |            | Hyprland bluelight/brightness adjustmento

    ###########################################################################
    # IJKL
    _.jetbrains.webstorm                  # 2026-09-08 |            | JetBrains IDE Node
    #_.jetbrains.clion                    # 2026-09-08 | 2026-11-26 | JetBrains IDE C/C++  <temp removal due to deps on unmaintained components (security issue): https://github.com/NixOS/nixpkgs/issues/590447 >
    _.jetbrains.phpstorm                  # 2026-09-08 |            | JetBrains IDE PHP
    _.jetbrains.rust-rover                # 2026-10-04 |            | JetBrains IDE Rust

    kdePackages.ark                       # 2026-10-03 |            | File archiver by KDE (extract options in Dolphin for .zip files)
    kdePackages.dolphin                   # 2026-09-08 |            | File manager
    kdePackages.ffmpegthumbs              # 2026-09-24 |            | Video thumbnails (mp4, mkv, webm...)
    kdePackages.filelight                 # 2026-09-08 |            | Disk use visualizer
    kdePackages.kalm                      # 2026-09-08 |            | BREATHING
    kdePackages.kate                      # 2026-09-08 |            | Textfile viewer
    kdePackages.kcalc                     # 2026-09-08 |            | Calculator
    kdePackages.kdegraphics-thumbnailers  # 2026-09-24 |            | PDF/PS previews, RAW camera images
    kdePackages.kimageformats             # 2026-09-24 |            | Image thumbnails (webp, tiff...)
    kdePackages.kio-extras                # 2026-09-24 |            | broader KIO previews/protocols, general polish
    kdePackages.okular                    # 2026-09-08 |            | PDF viewer
    kdePackages.qtimageformats            # 2026-10-04 |            | KDE Dolphin previews: WebP, TIFF, TGA, MNG
    kitty                                 # 2026-09-08 |            | Terminal emulator (backup for Ghostty)
    _.krita                               # 2026-09-08 |            | Digital art tool

    _.libreoffice                         # 2026-09-08 |            | Office application suite
    lshw                                  # 2026-09-08 |            | list hardware info, lsusb & lspci
    lutris                                # 2026-10-16 |            | Gaming platform for Ubisoft Connect games
    lxmenu-data                           # 2026-10-04 |            | lxde data, needed for mimeapps associations (few KB, menu XML + directory files)

    ###########################################################################
    # MNOP
    nfs-utils                             # 2026-11-16 |            | Linux user-space NFS (Network File System) utilities
    nodejs                                # 2026-09-24 |            | JS execution outside of browser engines
    nomacs                                # 2026-09-08 |            | image viewer
    nssTools                              # 2026-10-02 |            | CLI utils for Mozilla’s NSS crypto library (certutil, pk12util etc.)
    numlockx                              # 2026-09-18 |            | set numlock on by default

    obsidian                              # 2026-09-08 |            | Note taking app
    obs-studio                            # 2026-09-08 |            | Screenrecording
    #openai-whisper                       # 2026-09-08 | 2026-11-26 | Speach-to-Text <Not actively using STT keybind>
    openssl                               # 2026-09-24 |            | Secure communications and random hex generation
    pavucontrol                           # 2026-09-08 |            | PulseAudio volume control
    pciutils                              # 2026-09-08 |            | lsusb command for USB devices
    php                                   # 2026-11-09 |            | HTML-embedded scripting language
    phpPackages.composer                  # 2026-10-04 |            | Dependency Manager for PHP
    pipewire                              # 2026-09-24 |            | Linux audio
    playerctl                             # 2026-09-08 |            | Used by hyprland to control MPRIS-enabled media (spotify pause/resume)
    pnpm                                  # 2026-09-24 |            | parallel npm
    _.prismlauncher                       # 2026-10-15 |            | launcher for Minecraft
    proton-vpn-cli                        # 2026-09-08 |            | VPN client
    python3                               # 2026-09-08 |            | Python interpreter

    ###########################################################################
    # QRST
    rofi                                  # 2026-09-08 |            | Dynamic menu for app lauching
    rofimoji                              # 2026-09-08 |            | Rofi clipboard & emoji list

    scrcpy                                # 2026-09-08 |            | Display & Control Android Devices
    _.spotify                             # 2026-09-08 |            | Music streaming client
    sqlite                                # 2026-11-25 |            | Christian RDBMS SQL database tool
    starship                              # 2026-09-08 |            | Prompt string replacer
    _.steam                               # 2026-09-08 |            | PC Games
    swaynotificationcenter                # 2026-09-08 |            | Sway notification manager

    tailscale                             # 2026-10-12 |            | Mesh VPN built on WireGuard
    tmux                                  # 2026-09-08 |            | Terminal Multiplexer
    tree                                  # 2026-09-10 |            | ls as tree view

    ###########################################################################
    # UVWXYZ
    unzip                                 # 2026-10-30 |            | Extraction utility for archives compressed in .zip format
    usbutils                              # 2026-09-08 |            | lspci command for PCIe devices

    virtualbox                            # 2026-09-08 |            | VM management tool
    vim                                   # 2026-10-16 |            | Text editor
    _.vlc                                 # 2026-09-08 |            | VLC media player

    waybar                                # 2026-09-08 |            | Wayland taskbar
    wine                                  # 2026-10-15 |            | Windows API on top of X, OpenGL, and Unix
    wl-clipboard                          # 2026-09-08 |            | Command-line copy/paste util (used by scripts, like whisper STT)

    xnconvert                             # 2026-09-08 |            | Bulk image converter
    xrandr                                # 2026-10-22 |            | CLI to edit x11 behavior (meant for xwayland)

    zip                                   # 2026-10-30 |            | Compressor/archiver for creating and modifying zipfiles
  ];
}
