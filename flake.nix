{
  description = "cybardev/nix-dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixpkgs-unstable";

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin?ref=master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager?ref=master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    brew-src = {
      url = "github:Homebrew/brew/main";
      flake = false;
    };

    nix-homebrew = {
      url = "github:zhaofengli/nix-homebrew?ref=main";
      inputs.brew-src.follows = "brew-src";
    };

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    mac-brow-app = {
      url = "github:Mac-Brow-App/homebrew-tap";
      flake = false;
    };

    remove-mac-ai = {
      url = "github:omlahore/homebrew-tap";
      flake = false;
    };

    cypkgs = {
      url = "github:cybardev/nix-channel?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }@inputs:
    let
      linuxConfig = {
        username = "sage";
        hostname = "point";
        system = "x86_64-linux";
      };
      t2Config = linuxConfig // {
        hostname = "metal";
      };
      darwinConfig = linuxConfig // {
        hostname = "blade";
        system = "aarch64-darwin";
      };
    in
    {
      homeConfigurations = {
        "${darwinConfig.username}@${darwinConfig.hostname}" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${darwinConfig.system};
          modules = [
            ./pkg/darwin.nix
            { userConfig = darwinConfig; }
          ];
          extraSpecialArgs = { inherit inputs; };
        };
        "${linuxConfig.username}@${linuxConfig.hostname}" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${linuxConfig.system};
          modules = [
            ./pkg/linux.nix
            { userConfig = linuxConfig; }
          ];
          extraSpecialArgs = { inherit inputs; };
        };
      };

      darwinConfigurations.${darwinConfig.hostname} = nix-darwin.lib.darwinSystem {
        modules = [
          ./sys/configuration-darwin.nix
          { userConfig = darwinConfig; }
        ];
        specialArgs = { inherit inputs; };
      };

      nixosConfigurations = {
        "${linuxConfig.hostname}" = nixpkgs.lib.nixosSystem {
          modules = [
            ./sys/configuration.nix
            { userConfig = linuxConfig; }
          ];
          specialArgs = { inherit inputs; };
        };
        "${t2Config.hostname}" = nixpkgs.lib.nixosSystem {
          modules = [
            ./sys/configuration-t2.nix
            { userConfig = t2Config; }
          ];
          specialArgs = {
            inputs = import ./.tack;
          };
        };
      };
    };
}
