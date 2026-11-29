{
  description = "cybardev/nix-dotfiles";

  outputs =
    args:
    let
      inputs = import ./.tack;
      inherit (inputs) nixpkgs home-manager nix-darwin;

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
            ./hosts/${darwinConfig.hostname}/home.nix
            { userConfig = darwinConfig; }
          ];
          extraSpecialArgs = { inherit inputs; };
        };
        "${linuxConfig.username}@${linuxConfig.hostname}" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${linuxConfig.system};
          modules = [
            ./hosts/${linuxConfig.hostname}/home.nix
            { userConfig = linuxConfig; }
          ];
          extraSpecialArgs = { inherit inputs; };
          # "${t2Config.username}@${t2Config.hostname}" = home-manager.lib.homeManagerConfiguration {
          #   pkgs = nixpkgs.legacyPackages.${t2Config.system};
          #   modules = [
          #     ./hosts/${t2Config.hostname}/home.nix
          #     { userConfig = t2Config; }
          #   ];
          #   extraSpecialArgs = { inherit inputs; };
        };
      };

      darwinConfigurations.${darwinConfig.hostname} = nix-darwin.lib.darwinSystem {
        modules = [
          ./hosts/${darwinConfig.hostname}
          { userConfig = darwinConfig; }
        ];
        specialArgs = { inherit inputs; };
      };

      nixosConfigurations = {
        "${linuxConfig.hostname}" = nixpkgs.lib.nixosSystem {
          modules = [
            ./hosts/${linuxConfig.hostname}
            { userConfig = linuxConfig; }
          ];
          specialArgs = { inherit inputs; };
        };
        "${t2Config.hostname}" = nixpkgs.lib.nixosSystem {
          modules = [
            ./hosts/${t2Config.hostname}
            { userConfig = t2Config; }
          ];
          specialArgs = { inherit inputs; };
        };
      };
    };
}
