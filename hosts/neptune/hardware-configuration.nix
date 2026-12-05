# PLACEHOLDER. Replace this whole file on the neptune laptop with:
#
#   nixos-generate-config --show-hardware-config > hosts/neptune/hardware-configuration.nix
#
# Never copy venus's file here: its disk IDs would leave neptune unbootable.
# Until it is replaced, building neptune stops with the error below.
{ lib, ... }:
{
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  assertions = [
    {
      assertion = false;
      message = "hosts/neptune/hardware-configuration.nix is a placeholder. Generate it on the laptop with nixos-generate-config (see the comment in that file).";
    }
  ];
}
