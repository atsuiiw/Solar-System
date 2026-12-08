# HP Victus 16 laptop (Intel Iris Xe + RTX 3050 Mobile), used as a Minecraft
# server. Shared settings are in modules/common.nix; only what is specific to
# this machine goes here.
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/nvidia.nix
  ];

  networking.hostName = "saturn";
  services.tailscale.enable = true;

  # Hybrid graphics: the Intel iGPU drives the screen, the NVIDIA GPU is used
  # on demand (run apps with `nvidia-offload <app>`). Bus IDs from `lspci`.
  hardware.nvidia.prime = {
    offload.enable = true;
    offload.enableOffloadCmd = true;
    intelBusId = "PCI:0:2:0"; # 00:02.0
    nvidiaBusId = "PCI:1:0:0"; # 01:00.0
  };

  # Keep running with the lid closed, since this machine is a server.
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Steam via the NixOS module (installs steam-hardware udev rules so Steam Input can identify controllers)
  programs.steam.enable = true;

  services.openssh.enable = true;

  # Apps only this machine gets, on top of those in modules/common.nix
  environment.systemPackages = with pkgs; [
    spotify
    zed-editor
    protonplus
    discord
    ffmpeg
    obs-studio
    prismlauncher
    nodejs
    openjdk25
  ];

  # Keeps defaults compatible with existing data. This is not the installed
  # version, so don't change it when upgrading.
  system.stateVersion = "26.11";
}
