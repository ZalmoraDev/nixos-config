{ ... }:
{
  environment.etc = {
    "sddm.conf.d/10-custom.conf".source = ./sddm/etc/sddm.conf.d/10-custom.conf;          # 2026-10-10 | sddm display manager login
    "sddm/themes/silent".source = ./sddm/etc/sddm/themes/silent;                          # 2026-10-10 | sddm display manager login
  };
}
