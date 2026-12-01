![](docs/workstation-helios-cover.png)

The `/config/root` and `/config/home` (Home Manager) manage a hosts rootfiles and dotfiles respectively,  
through the same path logic as with 'GNU stow', managing symlinks  
opposed to writing config sytnax

## What is this?
1) Dotfiles, using GNU stow
2) Boostrapping, for installing essential AND/OR extra packages

## Build
```bash
# Build
sudo nixos-rebuild switch --flake .#workstation-helios

# Update
nix flake update; sudo nixos-rebuild switch --upgrade --flake .#workstation-helios
```

# 📂 Filestructure

```text
.
├── assets/
│   ├── images/                   # wallpapers / reference images
│   ├── sounds/
│   └── video/
├── config/
│   ├── home/                     # Home Manager managed (GNU Stow structure)
│   │   └── sv/
│   │       ├── default.nix
│   │       ├── bash/
│   │       ├── hypr/
│   │       ├── waybar/
│   │       └── ...              
│   └── root/                     # NixOS module + GNU Stow structure
│       ├── default.nix
│       ├── sddm/
│       └── ...
├── hosts/
│   ├── servers/                 
│   ├── vms/                     
│   └── workstations/
│       ├── README.md
│       ├── helios/
│       │   ├── default.nix
│       │   ├── hardware-configuration.nix
│       │   └── packages.nix       # environment.systemPackages
│       ├── hyperion/            
│       └── ...   
├── modules/
│   ├── anycubic-slicer-next/
│   │   ├── flake.nix
│   │   └── package.nix
│   ├── default.nix
│   └── system-packages.nix
├── docs/                        # empty
├── flake.lock
├── flake.nix
└── README.md
```

---

## 👤 Config
Dotfile structure based on **symlink farm manager [GNU Stow](https://www.gnu.org/software/stow/)**.<br>
Watch [this video](https://youtu.be/NoFiYOqnC4o?si=IwDg7Sd0f2mg0v-r&t=480) to get a brief explanation on how to use `stow`.

For every warning you get per target file **stow** wants to replace with a symlink:
* Remove target
* Temporarily move target
* Adapt your file into mine, then delete target  
```bash
stow -d config/home/sv -t ~ */                 # All package dirs
stow -d config/home/sv -t ~ hypr waybar        # Selection based
```

---

## 🧩 Modules
Packages / Software not from Nix repos.  
Like: .deb, .exe, .appimage, .flat etc.  
WIP

---

## 🖥️ Hosts
### Workstations
#### Helios: Lenove Legion 5 Pro laptop
- CPU: AMD Ryzen 7 5800H
- GPU: Nvidia RTX 3070 Mobile

#### Hyperion: ?
- CPU: ?
- GPU: ?