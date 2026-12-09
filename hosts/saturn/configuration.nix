# HP Victus 16 laptop (Intel Iris Xe + RTX 3050 Mobile), used as a Minecraft
# server. Shared settings are in modules/common.nix; only what is specific to
# this machine goes here.
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/nvidia.nix
    ../../modules/adguardhome.nix # network-wide DNS ad-blocking
    ../../modules/caddy.nix # reverse proxy: http://home.lan, adguard.lan, paperless.lan, status.lan
    ../../modules/uptime-kuma.nix # down alerts
    ../../modules/homepage.nix # start page for the services
    ../../modules/paperless.nix # document scanning/OCR/search
  ];

  networking.hostName = "saturn";
  services.tailscale.enable = true;

  # Wi-Fi power saving off: this machine is a server, and power saving can
  # drop or delay packets to SSH, Tailscale and Minecraft clients.
  networking.networkmanager.wifi.powersave = false;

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

  # `awake` toggles keep-awake: a user unit holding a logind idle+sleep
  # inhibitor, so hypridle won't lock, blank the screen or suspend. Lasts until
  # toggled off or logout; works over SSH too.
  environment.shellAliases.awake = ''
    if systemctl --user is-active --quiet keep-awake; then
      systemctl --user stop keep-awake && echo "keep-awake: off"
    else
      systemd-run --user --quiet --unit=keep-awake systemd-inhibit --what=idle:sleep --who="Keep awake" --why="awake alias" sleep infinity && echo "keep-awake: on"
    fi'';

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
    dig
    openjdk25
  ];

  # Keeps defaults compatible with existing data. This is not the installed
  # version, so don't change it when upgrading.
  system.stateVersion = "26.11";
}
