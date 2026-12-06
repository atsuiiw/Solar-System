# Desktop PC (RTX 2060). Shared settings are in modules/common.nix; only what
# is specific to this machine goes here.
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/nvidia.nix
  ];

  networking.hostName = "venus";
  services.tailscale.enable = true;

  # NTFS data partitions on sda (owned by atsuiiw; nofail so boot continues if missing)
  fileSystems."/mnt/hobbies" = {
    device = "/dev/disk/by-uuid/54D0595DD0594680"; # sda2
    fsType = "ntfs3";
    options = [ "uid=1000" "gid=100" "umask=022" "nofail" "x-systemd.device-timeout=5s" ];
  };
  fileSystems."/mnt/education" = {
    device = "/dev/disk/by-uuid/34CC5C81CC5C3EF4"; # sda3
    fsType = "ntfs3";
    options = [ "uid=1000" "gid=100" "umask=022" "nofail" "x-systemd.device-timeout=5s" ];
  };

  # Steam via the NixOS module (installs steam-hardware udev rules so Steam Input can identify controllers)
  programs.steam.enable = true;

  # Heavier apps only this machine gets, on top of those in modules/common.nix
  environment.systemPackages = with pkgs; [
    spotify
    zed-editor
    protonplus
    discord
    ffmpeg
    obs-studio
    prismlauncher
    nodejs
  ];

  # Keeps defaults compatible with existing data. This is not the installed
  # version, so don't change it when upgrading.
  system.stateVersion = "26.11";
}
