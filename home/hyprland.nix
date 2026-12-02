# User side of the desktop: Hyprland config and desktop apps.
# The system side is in modules/hyprland.nix.
{ pkgs, ... }:
{
  wayland.windowManager.hyprland = {
    enable = true;

    # modules/hyprland.nix already installs these, so don't install them twice.
    package = null;
    portalPackage = null;

    # Adds hyprland.lua to ~/.config/hypr/hyprland.lua.
    configType = "lua";
    extraConfig = builtins.readFile ./hyprland.lua;
  };

  # Used by the keybinds in hyprland.lua
  home.packages = with pkgs; [
    hyprlauncher
    hyprsunset
  ];

  # Terminal. Home Manager generates kitty.conf, so add ours to it.
  programs.kitty = {
    enable = true;
    extraConfig = builtins.readFile ./kitty/kitty.conf;
  };

  programs.fuzzel.enable = true; # app launcher

  # Status bar. systemd starts it, so don't start it from hyprland.lua too.
  programs.waybar = {
    enable = true;
    systemd.enable = true;
  };

  services.mako.enable = true; # notifications

  # Wallpaper, configured in hypr/hyprpaper.conf. systemd starts it, so don't
  # start it from hyprland.lua too.
  services.hyprpaper = {
    enable = true;
    systemdTarget = "hyprland-session.target"; # not in Plasma
  };
  # Don't let systemd block restarts after several quick reloads.
  systemd.user.services.hyprpaper.Unit.StartLimitIntervalSec = 0;

  # Dotfiles linked into ~/.config
  xdg.configFile = {
    "hypr/hyprpaper.conf".source = ./hypr/hyprpaper.conf;
    "hypr/hyprlock.conf".source = ./hypr/hyprlock.conf;
    "hypr/hypridle.conf".source = ./hypr/hypridle.conf;
    "kitty/current-theme.conf".source = ./kitty/current-theme.conf;
    "rofi/config.rasi".source = ./rofi/config.rasi;
    "waybar" = {
      source = ./waybar;
      recursive = true; # link each file, not the whole folder
    };
  };

  # Power menu (Super+M)
  programs.wlogout = {
    enable = true;
    style = ./wlogout/style.css;
    layout = [
      {
        label = "lock";
        text = "Lock";
        keybind = "l";
        action = "pidof hyprlock >/dev/null || hyprlock";
      }
      {
        label = "logout";
        text = "Logout";
        keybind = "e";
        action = "hyprctl dispatch 'hl.dsp.exit()'";
      }
      {
        label = "suspend";
        text = "Suspend";
        keybind = "s";
        action = "systemctl suspend";
      }
      {
        label = "hibernate";
        text = "Hibernate";
        keybind = "h";
        action = "systemctl hibernate";
      }
      {
        label = "shutdown";
        text = "Shutdown";
        keybind = "u";
        action = "systemctl poweroff";
      }
      {
        label = "reboot";
        text = "Reboot";
        keybind = "r";
        action = "systemctl reboot";
      }
    ];
  };
}
