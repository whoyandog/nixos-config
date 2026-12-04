{pkgs, ...}: {
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  security.polkit.enable = true;

  programs.ydotool.enable = true;
  hardware.i2c.enable = true;
  services.udev.packages = [pkgs.brightnessctl];
}

