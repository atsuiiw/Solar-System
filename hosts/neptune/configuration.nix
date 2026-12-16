# Older laptop. Shared settings are in modules/common.nix; only what is
# specific to this machine goes here.
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    # Add ../../modules/nvidia.nix only if this laptop has an NVIDIA GPU.
  ];

  networking.hostName = "neptune";
  programs.steam.enable = true;

  # nouveau oopses on the MX250 (GP108M) at boot and then hangs power-off.
  boot.blacklistedKernelModules = [ "nouveau" ];

  # 1TB SATA hard disk (sda) used as a storage disk, found by its label.
  # nofail: boot still continues if the disk is missing or fails.
  fileSystems."/mnt" = {
    device = "/dev/disk/by-label/storage";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  # Laptop power management: better battery life and less heat.
  services.power-profiles-daemon.enable = false; # Plasma enables it; it conflicts with TLP
  services.tlp.enable = true;

  # Apps only this machine gets, on top of those in modules/common.nix
  environment.systemPackages = with pkgs; [
    prismlauncher
    popsicle
    openjdk25
    spotify
  ];

  # Set this to the NixOS release you install neptune with, then never change
  # it when upgrading.
  system.stateVersion = "26.11";
}
