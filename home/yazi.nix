# Yazi terminal file manager. Theme lives in yazi/theme.toml.
# Run `y` instead of `yazi` to cd into the folder you were in when you quit.
{ lib, ... }:
{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    # ~/.config/yazi/yazi.toml
    settings = {
      mgr = {
        ratio = [ 1 3 4 ]; # parent / current / preview column widths
        sort_by = "natural"; # file2 before file10
        sort_dir_first = true;
        linemode = "size"; # show file size on the right
        show_hidden = false; # toggle with `.`
        show_symlink = true;
        scrolloff = 5;
      };
      preview = {
        wrap = "no";
        tab_size = 2;
        max_width = 1200;
        max_height = 1800;
      };
    };

    # ~/.config/yazi/keymap.toml (added on top of the defaults)
    keymap.mgr.prepend_keymap = [
      { on = [ "g" "n" ]; run = "cd ~/nixos-config"; desc = "Go to nixos-config"; }
      { on = [ "g" "p" ]; run = "cd ~/Pictures"; desc = "Go to Pictures"; }
    ];

    # ~/.config/yazi/theme.toml
    theme = lib.importTOML ./yazi/theme.toml;
  };
}
