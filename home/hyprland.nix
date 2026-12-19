# User side of the desktop: Hyprland config and desktop apps.
# The system side is in modules/hyprland.nix.
{ pkgs, lib, config, ... }:
let
  # Power menu (Super+M), a rofi list. See rofi/power-menu.sh.
  power-menu = pkgs.writeShellApplication {
    name = "power-menu";
    text = builtins.readFile ./rofi/power-menu.sh;
  };

  # Function menu (Super+F), a rofi list. See rofi/function-menu.sh.
  function-menu = pkgs.writeShellApplication {
    name = "function-menu";
    text = builtins.readFile ./rofi/function-menu.sh;
  };

  # Connectivity panel (waybar network icon), an eww popup. See eww/eww.yuck.
  connectivity-panel = pkgs.writeShellApplication {
    name = "connectivity-panel";
    runtimeInputs = with pkgs; [
      eww
      gnugrep
      coreutils
    ];
    text = builtins.readFile ./eww/connectivity-panel.sh;
  };
in
{
  # Switchable colours for waybar, swaync and rofi.
  imports = [ ./theme ];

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
    imagemagick # hyprlock music card: converts album art to PNG
    power-menu
    function-menu
    eww
    connectivity-panel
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

  # Automount USB drives, with a notification via swaync. Hyprland only:
  # Plasma has its own device notifier. No tray icon (waybar has no tray).
  services.udiskie = {
    enable = true;
    tray = "never";
  };
  systemd.user.services.udiskie = {
    Unit.PartOf = lib.mkForce [ "hyprland-session.target" ];
    Unit.After = lib.mkForce [ "hyprland-session.target" ];
    Install.WantedBy = lib.mkForce [ "hyprland-session.target" ];
  };

  # Notifications + control center. systemd starts it; style in swaync/style.css.
  # Toggle the panel with: swaync-client -t
  services.swaync = {
    enable = true;
    style = ./swaync/style.css;
    settings = {
      positionX = "right";
      positionY = "top";
      layer = "overlay";
      cssPriority = "user";

      # Popups
      notification-window-width = 380;
      notification-icon-size = 48;
      notification-body-image-height = 100;
      notification-body-image-width = 200;
      timeout = 6;
      timeout-low = 4;
      timeout-critical = 0; # stay until dismissed
      fit-to-screen = false;
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      transition-time = 200;
      hide-on-clear = false;
      hide-on-action = true;

      # Side panel
      control-center-width = 400;
      control-center-height = 600;
      control-center-margin-top = 10;
      control-center-margin-right = 10;
      control-center-margin-bottom = 10;
      control-center-margin-left = 10;

      widgets = [
        "title"
        "dnd"
        "mpris"
        "notifications"
      ];
      widget-config = {
        title = {
          text = "Notifications";
          clear-all-button = true;
          button-text = "Clear";
        };
        dnd.text = "Do Not Disturb";
        mpris = {
          image-size = 64;
          image-radius = 10;
        };
      };
    };
  };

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
    "hypr/hyprlock-1080p.conf".source = ./hypr/hyprlock-1080p.conf; # picked by lock.sh on 1080p screens
    "hyprlock/scripts" = {
      source = ./hyprlock/scripts; # used by hypr/hyprlock.conf
      recursive = true;
    };
    "hypr/hypridle.conf".source = ./hypr/hypridle.conf;
    "kitty/current-theme.conf".source = ./kitty/current-theme.conf;
    "rofi/config.rasi".source = ./rofi/config.rasi;
    "waybar" = {
      source = ./waybar;
      recursive = true; # link each file, not the whole folder
    };

    # eww connectivity panel. The style imports the switch-theme palette by
    # absolute path, so eww.scss is built here from eww/panel.scss.
    "eww/eww.yuck".source = ./eww/eww.yuck;
    "eww/scripts" = {
      source = ./eww/scripts;
      recursive = true;
    };
    "eww/eww.scss".text = ''
      @import "${config.xdg.configHome}/theme/current/colors";
    '' + builtins.readFile ./eww/panel.scss;

    # The panel's Wi-Fi button: pick networks with rofi (default is dmenu,
    # which isn't installed). compact drops the blank separator rows it
    # otherwise puts between sections; format keeps the columns aligned
    # (compact's default format doesn't pad them).
    "networkmanager-dmenu/config.ini".text = ''
      [dmenu]
      dmenu_command = rofi -dmenu -i
      wifi_chars = ▂▄▆█
      compact = True
      format = {name:<{max_len_name}s}  {sec:<{max_len_sec}s} {bars:>4}
    '';
  };
}
