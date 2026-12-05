{
  description = "NixOS configurations for venus and neptune";

  # Dependencies. Exact versions are recorded in flake.lock.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Keep this release matched with nixpkgs.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs"; # share one nixpkgs
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
    let
      # Builds one machine from hosts/<hostName>/configuration.nix plus the
      # shared Home Manager setup. `hostName` is also passed to every module
      # (system and home) so they can adjust per machine if needed.
      mkHost = hostName: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit hostName; };
        modules = [
          # System settings
          ./hosts/${hostName}/configuration.nix

          # User settings, built together with the system
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true; # use the system's pkgs and allowUnfree
              useUserPackages = true; # install via users.users.<name>.packages
              backupFileExtension = "hm-backup"; # back up conflicting dotfiles
              extraSpecialArgs = { inherit hostName; };
              users.atsuiiw = import ./home/home.nix;
            };
          }
        ];
      };
    in
    {
      # One entry per machine. Select one with `--flake .#<name>`.
      nixosConfigurations = {
        venus = mkHost "venus"; # desktop PC
        neptune = mkHost "neptune"; # old laptop
      };
    };
}
