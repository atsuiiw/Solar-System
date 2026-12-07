# Colour themes for waybar, swaync and rofi. Switch at runtime with
# `switch-theme` (or the palette button on the bar). To add a theme, copy one
# of these blocks; every key is required.
#
#   bg / bg_alt   island and card backgrounds (bg_alt slightly lighter)
#   border        outlines and separators
#   fg            normal text
#   fg_bright     text on hover / selected / unread
#   fg_dim        paused / do-not-disturb text
#   fg_muted      idle workspace numbers
#   accent        active workspace, hover tint, buttons
#   accent_fg     text drawn on top of accent
#   red/yellow/green   critical, warning, "playing"
{
  midnight = {
    bg = "#141a24";
    bg_alt = "#1b222e";
    border = "#2e3f52";
    fg = "#88a9c9";
    fg_bright = "#ecf0f1";
    fg_dim = "#6b7d91";
    fg_muted = "#45586e";
    accent = "#5e81ac";
    accent_fg = "#0f1620";
    red = "#bf616a";
    yellow = "#ab8a5e";
    green = "#a3be8c";
  };

  catppuccin-mocha = {
    bg = "#181825";
    bg_alt = "#1e1e2e";
    border = "#313244";
    fg = "#bac2de";
    fg_bright = "#cdd6f4";
    fg_dim = "#7f849c";
    fg_muted = "#585b70";
    accent = "#89b4fa";
    accent_fg = "#11111b";
    red = "#f38ba8";
    yellow = "#f9e2af";
    green = "#a6e3a1";
  };

  gruvbox-dark = {
    bg = "#1d2021";
    bg_alt = "#282828";
    border = "#3c3836";
    fg = "#d5c4a1";
    fg_bright = "#fbf1c7";
    fg_dim = "#928374";
    fg_muted = "#665c54";
    accent = "#d79921";
    accent_fg = "#1d2021";
    red = "#fb4934";
    yellow = "#fe8019";
    green = "#b8bb26";
  };

  tokyo-night = {
    bg = "#16161e";
    bg_alt = "#1a1b26";
    border = "#292e42";
    fg = "#a9b1d6";
    fg_bright = "#c0caf5";
    fg_dim = "#737aa2";
    fg_muted = "#565f89";
    accent = "#7aa2f7";
    accent_fg = "#15161e";
    red = "#f7768e";
    yellow = "#e0af68";
    green = "#9ece6a";
  };

  # Matches kitty/current-theme.conf
  ayu-mirage = {
    bg = "#191e2a";
    bg_alt = "#212733";
    border = "#343f4c";
    fg = "#d9d7ce";
    fg_bright = "#ffffff";
    fg_dim = "#8a9199";
    fg_muted = "#5c6773";
    accent = "#ffcc66";
    accent_fg = "#191e2a";
    red = "#f28779";
    yellow = "#ffd580";
    green = "#bae67e";
  };

  nord = {
    bg = "#2e3440";
    bg_alt = "#3b4252";
    border = "#434c5e";
    fg = "#d8dee9";
    fg_bright = "#eceff4";
    fg_dim = "#7b88a1";
    fg_muted = "#4c566a";
    accent = "#88c0d0";
    accent_fg = "#2e3440";
    red = "#bf616a";
    yellow = "#ebcb8b";
    green = "#a3be8c";
  };

  dracula = {
    bg = "#21222c";
    bg_alt = "#282a36";
    border = "#44475a";
    fg = "#f8f8f2";
    fg_bright = "#ffffff";
    fg_dim = "#a4a8c4";
    fg_muted = "#6272a4";
    accent = "#bd93f9";
    accent_fg = "#21222c";
    red = "#ff5555";
    yellow = "#f1fa8c";
    green = "#50fa7b";
  };

  rose-pine = {
    bg = "#191724";
    bg_alt = "#1f1d2e";
    border = "#26233a";
    fg = "#e0def4";
    fg_bright = "#ffffff";
    fg_dim = "#908caa";
    fg_muted = "#6e6a86";
    accent = "#c4a7e7";
    accent_fg = "#191724";
    red = "#eb6f92";
    yellow = "#f6c177";
    green = "#9ccfd8";
  };

  everforest-dark = {
    bg = "#272e33";
    bg_alt = "#2e383c";
    border = "#414b50";
    fg = "#d3c6aa";
    fg_bright = "#fdf6e3";
    fg_dim = "#9da9a0";
    fg_muted = "#7a8478";
    accent = "#a7c080";
    accent_fg = "#272e33";
    red = "#e67e80";
    yellow = "#dbbc7f";
    green = "#83c092";
  };

  kanagawa = {
    bg = "#16161d";
    bg_alt = "#1f1f28";
    border = "#363646";
    fg = "#dcd7ba";
    fg_bright = "#f2ecbc";
    fg_dim = "#a6a69c";
    fg_muted = "#727169";
    accent = "#7e9cd8";
    accent_fg = "#16161d";
    red = "#e82424";
    yellow = "#e6c384";
    green = "#98bb6c";
  };

  one-dark = {
    bg = "#21252b";
    bg_alt = "#282c34";
    border = "#3e4451";
    fg = "#abb2bf";
    fg_bright = "#e6e6e6";
    fg_dim = "#7f848e";
    fg_muted = "#5c6370";
    accent = "#61afef";
    accent_fg = "#21252b";
    red = "#e06c75";
    yellow = "#e5c07b";
    green = "#98c379";
  };

  # The rest mirror the custom nvim colorschemes in ~/.config/nvim/lua/themes.
  # accent/accent_fg follow each one's StatusLine; yellow is its warning colour.
  cyberpunk = {
    bg = "#0b0c14";
    bg_alt = "#12141f";
    border = "#8f1d3a";
    fg = "#d7e3ea";
    fg_bright = "#ffffff";
    fg_dim = "#93a7b5";
    fg_muted = "#647080";
    accent = "#fcee0a";
    accent_fg = "#0b0c14";
    red = "#ff3355";
    yellow = "#ff9a3c";
    green = "#2bff88";
  };

  dark-forest = {
    bg = "#0d1510";
    bg_alt = "#121d16";
    border = "#3f7a52";
    fg = "#d3e0d0";
    fg_bright = "#ffffff";
    fg_dim = "#9db39f";
    fg_muted = "#6b8270";
    accent = "#2f7a47";
    accent_fg = "#ffffff";
    red = "#f2726b";
    yellow = "#e8a85c";
    green = "#6fdc7c";
  };

  macos = {
    bg = "#1f1f24";
    bg_alt = "#292a30";
    border = "#48484a";
    fg = "#dfdfe0";
    fg_bright = "#ffffff";
    fg_dim = "#a1a1a6";
    fg_muted = "#6c6c70";
    accent = "#0a84ff";
    accent_fg = "#ffffff";
    red = "#ff453a";
    yellow = "#ff9f0a";
    green = "#30d158";
  };

  # Light theme: fg_bright is the strongest (darkest) emphasis, blossom pink.
  sakura = {
    bg = "#fff5f8";
    bg_alt = "#ffe8ef";
    border = "#e8709f";
    fg = "#4a2c3a";
    fg_bright = "#c2185b";
    fg_dim = "#75505f";
    fg_muted = "#95707f";
    accent = "#ff8fb8";
    accent_fg = "#4a2c3a";
    red = "#c4161c";
    yellow = "#a84a10";
    green = "#2e7044";
  };

  spiderman = {
    bg = "#0c1222";
    bg_alt = "#111a30";
    border = "#3d5f9e";
    fg = "#dde5f4";
    fg_bright = "#ffffff";
    fg_dim = "#a3b2cf";
    fg_muted = "#6c7c9e";
    accent = "#c4162a";
    accent_fg = "#ffffff";
    red = "#ff5563";
    yellow = "#ffa657";
    green = "#5fdd9d";
  };
}
