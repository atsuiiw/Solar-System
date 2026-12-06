# System account for atsuiiw. Included on every host that lists "atsuiiw" in
# flake.nix. Set the password with `sudo passwd atsuiiw`; it is not stored here.
{ pkgs, ... }:
{
  users.users.atsuiiw = {
    isNormalUser = true;
    description = "atsuiiw";
    extraGroups = [ "wheel" "networkmanager" ]; # wheel = sudo
    packages = [ pkgs.kdePackages.kate ];
  };
}
