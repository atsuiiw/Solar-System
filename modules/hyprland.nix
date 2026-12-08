# System side of the desktop: Hyprland, Plasma, login screen, portals and fonts.
# The user side is in home/hyprland.nix.
{ pkgs, ... }:
let
  # Login background. It must be a file inside this folder: flakes can't read
  # paths like ~/Pictures.
  sddmTheme = ./sddm-theme;
  sddmWallpaper = sddmTheme + "/wallpaper.jpg";

  sddmMainQml = pkgs.replaceVars (sddmTheme + "/Main.qml") {
    wallpaper = "${sddmWallpaper}";
  };

  hyprlockSddmTheme = pkgs.runCommand "hyprlock-sddm-theme" { } ''
    mkdir -p $out/share/sddm/themes/hyprlock
    cp -r ${sddmTheme}/* $out/share/sddm/themes/hyprlock/
    chmod u+w $out/share/sddm/themes/hyprlock/Main.qml
    cp ${sddmMainQml} $out/share/sddm/themes/hyprlock/Main.qml
  '';
in
{
  # Installs Hyprland, its portal and its login session.
  programs.hyprland.enable = true;

  security.polkit.enable = true;
  systemd.packages = [ pkgs.hyprpolkitagent ]; # service started by hyprland.lua
  security.pam.services.hyprlock = { }; # lets hyprlock check your password

  # Password store (Secret Service) for apps like Discord, browsers and git
  # credential helpers. Unlocked at login: SDDM's PAM includes `login`, which
  # this enables the keyring for. Seahorse (in the package list below) views
  # and edits it; it's a plain package because programs.seahorse clashes with
  # Plasma over the SSH password prompt.
  services.gnome.gnome-keyring.enable = true;

  # Removable drives and phones: udisks2 does the mounting (udiskie in
  # home/hyprland.nix automounts), gvfs lets file managers browse them (MTP).
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Graphical login screen, styled like hyprlock.
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "hyprlock";
    extraPackages = [ pkgs.qt6.qt5compat ];
  };

  # The theme has no session picker, and Plasma would otherwise be the default.
  services.displayManager.defaultSession = "hyprland";

  services.desktopManager.plasma6.enable = true;

  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      variant = "";
    };
  };

  # Adds a file picker. Hyprland's portal handles screen sharing.
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  environment.systemPackages = with pkgs; [
    hyprlockSddmTheme

    # Hyprland session
    hyprpaper
    hyprlock
    hypridle
    hyprpolkitagent
    grim
    slurp
    swappy
    cliphist
    wl-clipboard
    qt6.qtwayland
    wofi
    nwg-look
    pamixer
    seahorse # keyring manager
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    jetbrains-mono
    nerd-fonts.jetbrains-mono # includes icons
    nerd-fonts.fira-code
    nerd-fonts.droid-sans-mono
  ];
}
