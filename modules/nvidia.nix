# NVIDIA driver for the RTX 2060.
# On a PC without an NVIDIA card, remove this file from the imports in
# configuration.nix.
{
  # Selects the NVIDIA driver, including for Wayland. Despite its name, this
  # doesn't turn on an X11 desktop.
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics.enable = true;

  hardware.nvidia = {
    modesetting.enable = true; # needed for Wayland
    open = true; # open kernel modules; the rest of the driver is unfree
    branch = "stable";
  };
}
