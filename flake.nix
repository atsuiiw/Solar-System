{
  description = "NixOS configurations for my setups";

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
      # Builds one machine from hosts/<hostName>/configuration.nix plus, for
      # each name in `users`, users/<name>/system.nix (the account) and
      # users/<name>/home.nix (their Home Manager config). `hostName` is also
      # passed to every module (system and home) so they can adjust per
      # machine if needed.
      mkHost = hostName: users: nixpkgs.lib.nixosSystem {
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
              users = nixpkgs.lib.genAttrs users (user: import ./users/${user}/home.nix);
            };
          }
        ] ++ map (user: ./users/${user}/system.nix) users;
      };
    in
    {
      # One entry per machine: mkHost "<host>" [ <users> ].
      # Select one with `--flake .#<name>`.
      nixosConfigurations = {
        venus = mkHost "venus" [ "atsuiiw" ]; # desktop PC
        neptune = mkHost "neptune" [ "atsuiiw" ]; # old laptop
        saturn = mkHost "saturn" [ "atsuiiw" ]; # minecraft server
      };
    };
}
