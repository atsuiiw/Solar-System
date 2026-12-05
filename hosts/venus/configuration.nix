# Main system settings for venus.
{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/hyprland.nix
    ../../modules/nvidia.nix
  ];

  # Boot (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10; # generations in boot menu
  boot.loader.efi.canTouchEfiVariables = true;

  # Network
  networking.hostName = "venus";
  networking.networkmanager.enable = true;

  # Region and console keyboard
  # The Hyprland keyboard layout is set separately in home/hyprland.lua.
  time.timeZone = "Asia/Bangkok";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "th_TH.UTF-8";
    LC_IDENTIFICATION = "th_TH.UTF-8";
    LC_MEASUREMENT = "th_TH.UTF-8";
    LC_MONETARY = "th_TH.UTF-8";
    LC_NAME = "th_TH.UTF-8";
    LC_NUMERIC = "th_TH.UTF-8";
    LC_PAPER = "th_TH.UTF-8";
    LC_TELEPHONE = "th_TH.UTF-8";
    LC_TIME = "th_TH.UTF-8";
  };
  console.keyMap = "us";

  # Nix
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true; # needed for NVIDIA

  # User account. Set the password during install; it is not stored here.
  users.users.atsuiiw = {
    isNormalUser = true;
    description = "atsuiiw";
    extraGroups = [ "wheel" "networkmanager" ]; # wheel = sudo
    packages = [ pkgs.kdePackages.kate ];
  };

  # Audio
  services.pulseaudio.enable = false; # PipeWire replaces it
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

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

  services.printing.enable = true;
  services.fstrim.enable = true; # SSD upkeep

  # Steam via the NixOS module (installs steam-hardware udev rules so Steam Input can identify controllers)
  programs.steam.enable = true;

  # Packages available to every user
  environment.systemPackages = with pkgs; [
    git
    vim
    neovim
    wget
    localsend
    bitwarden-desktop
    cava
    htop
    gcc
    imv
    spotify
    vlc
    zed-editor
    kitty
    rofi
    protonplus
    claude-code
    usbutils
    libnotify
    discord
    ffmpeg
    obs-studio
  ];

  # Keeps defaults compatible with existing data. This is not the installed
  # version, so don't change it when upgrading.
  system.stateVersion = "26.11";
}
