# Runtime-switchable colour theme for waybar, swaync, rofi and eww.
#
# Each palette in palettes.nix becomes ~/.config/theme/themes/<name>/ with a
# GTK colors.css (@define-color), a rofi colors.rasi and an eww colors.scss. The apps' styles
# import ~/.config/theme/current/, a symlink that Home Manager doesn't own:
# `switch-theme` repoints it, so the choice survives rebuilds.
{ lib, pkgs, ... }:
let
  palettes = import ./palettes.nix;
  defaultTheme = "midnight";

  gtkColors =
    p: lib.concatStrings (lib.mapAttrsToList (name: value: "@define-color ${name} ${value};\n") p);

  # rofi can't apply alpha to a variable, so bake the translucent ones here.
  rasiColors = p: ''
    * {
        bg:       ${p.bg}e6;
        bg-alt:   ${p.bg_alt}ff;
        border:   ${p.border}ff;
        fg:       ${p.fg}ff;
        fg-alt:   ${p.fg_bright}ff;
        selected: ${p.accent}40;
    }
  '';

  # SCSS variables for eww ($bg: #...;), imported by its eww.scss.
  scssColors = p: lib.concatStrings (lib.mapAttrsToList (name: value: "$" + "${name}: ${value};\n") p);

  themeFiles = lib.concatMapAttrs (name: p: {
    "theme/themes/${name}/colors.css".text = gtkColors p;
    "theme/themes/${name}/colors.rasi".text = rasiColors p;
    "theme/themes/${name}/colors.scss".text = scssColors p;
  }) palettes;

  switch-theme = pkgs.writeShellApplication {
    name = "switch-theme";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
    ];
    text = builtins.readFile ./switch-theme.sh;
  };
in
{
  xdg.configFile = themeFiles;

  home.packages = [ switch-theme ];

  # First run, or the selected theme was removed: point at the default.
  home.activation.themeCurrent = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    theme_dir="''${XDG_CONFIG_HOME:-$HOME/.config}/theme"
    if [ ! -e "$theme_dir/current" ]; then
      run ln -sfn "themes/${defaultTheme}" "$theme_dir/current"
    fi
  '';
}
