# Home Manager: programs and settings for atsuiiw.
{ pkgs, ... }:
let
  myAliases = {
    ll = "ls -l";
    ".." = "cd ..";
  };
in
{
  # Shared Home Manager modules from home/. Another user can import a
  # different set.
  imports = [
    ../../home/hyprland.nix
    ../../home/yazi.nix
  ];

  home.username = "atsuiiw";
  home.homeDirectory = "/home/atsuiiw";

  # Apps to install without managing their config
  home.packages = with pkgs; [
    firefox
    ripgrep
    hello
    fzf
    fd
    bat
    eza
    btop
    fastfetch
    networkmanager_dmenu

    # Used by the Waybar scripts and media keys
    playerctl
    jq
  ];

  # programs.<name> modules can also manage an app's config.
  programs.bash = {
    enable = true;
    shellAliases = myAliases;
  };
  programs.zsh = {
    enable = true;
    shellAliases = myAliases;
  };
  programs.git.enable = true;

  # Optional: set your Git identity.
  # programs.git.settings.user = {
  #   name = "Your Name";
  #   email = "you@example.com";
  # };

  # Like system.stateVersion, don't change this when upgrading.
  home.stateVersion = "26.11";
}
