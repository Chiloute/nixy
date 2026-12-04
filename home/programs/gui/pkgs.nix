{
  pkgs,
  config,
  lib,
  ...
}:
{
  home.packages = with pkgs; [
    firefox

    # Backup
    thunar
    veracrypt
    gnome-text-editor
    obsidian
    zathura
  ];
}
