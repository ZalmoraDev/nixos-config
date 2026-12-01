{ pkgs, ... }:
let
  _ = pkgs;
  U = pkgs.unstable;
  anycubic-slicer-next =
    U.callPackage ../../../modules/anycubic-slicer-next/package.nix {
      version = "1:2.0.0.6";
      srcPath = "pool/main/a/anycubicslicernext/AnycubicSlicerNext_linux-v2.0.0.6-20261030105113.deb";
      srcHash = "sha256-/bE0pOEfrX55XI1CVSDOEwUyHMwL8TdaZRoVE/iFRng=";
    };

  pureref = _.callPackage ../../../modules/pureref/package.nix { };
in
{
  fonts.packages = [
    _.nerd-fonts.jetbrains-mono
    _.noto-fonts-color-emoji
    _.noto-fonts
    _.font-awesome
    _.liberation_ttf
  ];

  #####################################################################################################################
  # region Stable Packages

  # Legend (ISO 8601, YYYY-MM-DD):
  # Col1: Day package was added
  # Col2: Day package was removed (reset to 12 spaces '            ' (2 padding L+R & 10 char) if package is uncommented again)
  environment.systemPackages = [
    # External imports
    anycubic-slicer-next                    # 2026-11-18 |            | Anycubic's OrcaSlicer fork (flake, FHS-wrapped .deb)
    pureref                                 # 2026-11-26 |            | imageboard for art references (AppImage)

    # ABCD
    #_.alsa-utils                           # 2026-09-08 | 2026-11-26 | provides `arecord` voice recording command, used by Whisper for STT <Not actively using STT keybind>
    _.anki                                  # 2026-09-08 |            | Flashcard Spaced-repetition
    _.audacity                              # 2026-09-08 |            | simple audio recorder/editor

    _.bat                                   # 2026-09-10 |            | Improved cat
    _.blanket                               # 2026-09-08 |            | Whitenoise audio
    U.blender                               # 2026-09-08 |            | 3D modeller
    _.bluetui                               # 2026-09-08 |            | Bluetooth TUI
    _.brave                                 # 2026-09-08 |            | Privacy centric chromium-based webbrowser
    _.brightnessctl                         # 2026-09-08 |            | Used by hyprland to change laptop brightness
    _.btop                                  # 2026-09-08 |            | Improved top, real-time process statistics

    _.cliphist                              # 2026-09-08 |            | Clipboard history
    _.cmake                                 # 2026-09-08 |            | c/c++ build configuration system
    _.contrast                              # 2026-09-08 |            | WCAG color contrast testing tool

    U.davinci-resolve                       # 2026-09-08 |            | Video editor
    U.discord                               # 2026-09-08 |            | Degenerate gamer communication platform
    _.docker                                # 2026-09-08 |            | Container management tool
    U.drawio                                # 2026-09-08 |            | ERD/UML diagram drawing

    ###########################################################################
    # EFGH
    _.efibootmgr                            # 2026-10-11 |            | EFI boot management tool

    _.fastfetch                             # 2026-09-08 |            | Display system info
    _.file                                  # 2026-09-24 |            | Basic Linux util for file type identificaition
    U.freecad                               # 2026-11-24 |            | General purpose Open Source 3D CAD/MCAD/CAx/CAE/PLM modeler

    _.ghostty                               # 2026-09-08 |            | Terminal emulator (main)
    _.git                                   # 2026-09-08 |            | Version control system
    _.git-fame                              # 2026-09-11 |            | Git contribution statistic
    _.gource                                # 2026-09-11 |            | Git contribution timeline visualizer

    _.hyprland                              # 2026-09-08 |            | Hyprland, Tiling window manager
    _.hypridle                              # 2026-09-08 |            | Hyprland sleep
    _.hyprlock                              # 2026-09-08 |            | Hyprland screenlock
    _.hyprpaper                             # 2026-09-08 |            | Hyprland wallpaper
    _.hyprpicker                            # 2026-10-09 |            | Hyprland colorpicker
    _.hyprshot                              # 2026-09-08 |            | Hyprland screenshots
    _.hyprsunset                            # 2026-09-08 |            | Hyprland bluelight/brightness adjustmento

    ###########################################################################
    # IJKL
    _.jetbrains.webstorm                    # 2026-09-08 |            | JetBrains IDE Node
    #_.jetbrains.clion                    # 2026-09-08 | 2026-11-26 | JetBrains IDE C/C++  <temp removal due to deps on unmaintained components (security issue): https://github.com/NixOS/nixpkgs/issues/590447 >
    _.jetbrains.phpstorm                    # 2026-09-08 |            | JetBrains IDE PHP
    _.jetbrains.rust-rover                  # 2026-10-04 |            | JetBrains IDE Rust

    _.kdePackages.ark                       # 2026-10-03 |            | File archiver by KDE (extract options in Dolphin for .zip files)
    _.kdePackages.dolphin                   # 2026-09-08 |            | File manager
    _.kdePackages.ffmpegthumbs              # 2026-09-24 |            | Video thumbnails (mp4, mkv, webm...)
    _.kdePackages.filelight                 # 2026-09-08 |            | Disk use visualizer
    _.kdePackages.kalm                      # 2026-09-08 |            | BREATHING
    _.kdePackages.kate                      # 2026-09-08 |            | Textfile viewer
    _.kdePackages.kcalc                     # 2026-09-08 |            | Calculator
    _.kdePackages.kdegraphics-thumbnailers  # 2026-09-24 |            | PDF/PS previews, RAW camera images
    _.kdePackages.kimageformats             # 2026-09-24 |            | Image thumbnails (webp, tiff...)
    _.kdePackages.kio-extras                # 2026-09-24 |            | broader KIO previews/protocols, general polish
    _.kdePackages.okular                    # 2026-09-08 |            | PDF viewer
    _.kdePackages.qtimageformats            # 2026-10-04 |            | KDE Dolphin previews: WebP, TIFF, TGA, MNG
    _.kitty                                 # 2026-09-08 |            | Terminal emulator (backup for Ghostty)
    U.krita                                 # 2026-09-08 |            | Digital art tool

    U.libreoffice                           # 2026-09-08 |            | Office application suite
    _.lshw                                  # 2026-09-08 |            | list hardware info, lsusb & lspci
    _.lutris                                # 2026-10-16 |            | Gaming platform for Ubisoft Connect games
    _.lxmenu-data                           # 2026-10-04 |            | lxde data, needed for mimeapps associations (few KB, menu XML + directory files)

    ###########################################################################
    # MNOP
    _.nfs-utils                             # 2026-11-16 |            | Linux user-space NFS (Network File System) utilities
    _.nodejs                                # 2026-09-24 |            | JS execution outside of browser engines
    _.nomacs                                # 2026-09-08 |            | image viewer
    _.nssTools                              # 2026-10-02 |            | CLI utils for Mozilla’s NSS crypto library (certutil, pk12util etc.)
    _.numlockx                              # 2026-09-18 |            | set numlock on by default

    _.obsidian                              # 2026-09-08 |            | Note taking app
    _.obs-studio                            # 2026-09-08 |            | Screenrecording
    #_.openai-whisper                       # 2026-09-08 | 2026-11-26 | Speach-to-Text <Not actively using STT keybind>
    _.openssl                               # 2026-09-24 |            | Secure communications and random hex generation
    _.pavucontrol                           # 2026-09-08 |            | PulseAudio volume control
    _.pciutils                              # 2026-09-08 |            | lsusb command for USB devices
    _.php                                   # 2026-11-09 |            | HTML-embedded scripting language
    _.phpPackages.composer                  # 2026-10-04 |            | Dependency Manager for PHP
    _.pipewire                              # 2026-09-24 |            | Linux audio
    _.playerctl                             # 2026-09-08 |            | Used by hyprland to control MPRIS-enabled media (spotify pause/resume)
    _.pnpm                                  # 2026-09-24 |            | parallel npm
    U.prismlauncher                         # 2026-10-15 |            | launcher for Minecraft
    _.proton-vpn-cli                        # 2026-09-08 |            | VPN client
    _.python3                               # 2026-09-08 |            | Python interpreter

    ###########################################################################
    # QRST
    _.rar                                   # 2026-11-27 |            | Utility for RAR archives
    _.rofi                                  # 2026-09-08 |            | Dynamic menu for app lauching
    _.rofimoji                              # 2026-09-08 |            | Rofi clipboard & emoji list

    _.scrcpy                                # 2026-09-08 |            | Display & Control Android Devices
    U.spotify                               # 2026-09-08 |            | Music streaming client
    _.sqlite                                # 2026-11-25 |            | Christian RDBMS SQL database tool
    _.starship                              # 2026-09-08 |            | Prompt string replacer
    U.steam                                 # 2026-09-08 |            | PC Games
    _.swaynotificationcenter                # 2026-09-08 |            | Sway notification manager

    _.tailscale                             # 2026-10-12 |            | Mesh VPN built on WireGuard
    _.tmux                                  # 2026-09-08 |            | Terminal Multiplexer
    _.tree                                  # 2026-09-10 |            | ls as tree view

    ###########################################################################
    # UVWXYZ
    _.unzip                                 # 2026-10-30 |            | Extraction utility for archives compressed in .zip format
    _.usbutils                              # 2026-09-08 |            | lspci command for PCIe devices

    _.virtualbox                            # 2026-09-08 |            | VM management tool
    _.vim                                   # 2026-10-16 |            | Text editor
    U.vlc                                   # 2026-09-08 |            | VLC media player

    _.waybar                                # 2026-09-08 |            | Wayland taskbar
    _.wev                                   # 2026-11-30 |            | Wayland event viewer
    _.wine                                  # 2026-10-15 |            | Windows API on top of X, OpenGL, and Unix
    _.wl-clipboard                          # 2026-09-08 |            | Command-line copy/paste util (used by scripts, like whisper STT)

    _.xnconvert                             # 2026-09-08 |            | Bulk image converter
    _.xrandr                                # 2026-10-22 |            | CLI to edit x11 behavior (meant for xwayland)

    _.zip                                   # 2026-10-30 |            | Compressor/archiver for creating and modifying zipfiles
  ];
}
