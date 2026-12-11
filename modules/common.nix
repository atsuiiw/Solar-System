# Settings shared by every machine. Each host imports this from
# hosts/<name>/configuration.nix and adds its own hardware and extra apps.
{ pkgs, ... }:
{
  imports = [
    ./hyprland.nix
  ];

  # Boot (UEFI)
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10; # generations in boot menu
  boot.loader.efi.canTouchEfiVariables = true;

  # Network. The hostname is set per host.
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
  nixpkgs.config.allowUnfree = true; # NVIDIA, Spotify, Discord, ...

  # Weekly cleanup of old generations so /nix/store doesn't keep growing.
  # Generations from the last 14 days stay available to roll back to.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true; # hard-link identical files in the store

  # User accounts live in users/<name>/system.nix; flake.nix picks which
  # users each host gets.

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

  services.printing.enable = true;
  services.fstrim.enable = true; # SSD upkeep; does nothing on a hard drive
  
  # Tailscale
  services.tailscale.enable = true;

  programs.localsend = {
    enable = true;
    openFirewall = true;
  };

  # Packages on every machine. Hosts add their own on top; NixOS merges the
  # lists.
  environment.systemPackages = with pkgs; [
    git
    brightnessctl
    vim
    neovim
    wget
    bitwarden-desktop
    cava
    htop
    gcc
    imv
    vlc
    kitty
    zip
    rofi
    claude-code
    usbutils
    libnotify
  ];
}
