{
  description = "NixOS configuration for venus";

  # Dependencies. Exact versions are recorded in flake.lock.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Keep this release matched with nixpkgs.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs"; # share one nixpkgs
    };
  };

  # What this flake builds: one NixOS system named "venus".
  outputs = { nixpkgs, home-manager, ... }: {
    nixosConfigurations.venus = nixpkgs.lib.nixosSystem {
      modules = [
        # System settings
        ./hosts/venus/configuration.nix

        # User settings, built together with the system
        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true; # use the system's pkgs and allowUnfree
            useUserPackages = true; # install via users.users.<name>.packages
            backupFileExtension = "hm-backup"; # back up conflicting dotfiles
            users.atsuiiw = import ./home/home.nix;
          };
        }
      ];
    };
  };
}
