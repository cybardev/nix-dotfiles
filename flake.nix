{
  description = "cybardev/nix-dotfiles";

  outputs =
    args:
    let
      inputs = import ./.tack;
      inherit (inputs) nixpkgs home-manager nix-darwin;
      lib = nixpkgs.lib;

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

      mkSys =
        userConfig: sysFunc:
        let
          useHM = builtins.functionArgs sysFunc ? extraSpecialArgs;
          key = if useHM then "${userConfig.username}@${userConfig.hostname}" else userConfig.hostname;
          module = if useHM then ./hosts/${userConfig.hostname}/home.nix else ./hosts/${userConfig.hostname};
          sysArgs = {
            modules = [
              module
              { inherit userConfig; }
            ];
            ${if useHM then "extraSpecialArgs" else "specialArgs"} = { inherit inputs; };
          }
          // lib.optionalAttrs useHM {
            pkgs = nixpkgs.legacyPackages.${userConfig.system};
          };
        in
        {
          ${key} = sysFunc sysArgs;
        };

      mkSystems = sysFunc: sysConfs: lib.mergeAttrsList (map (sysConf: mkSys sysConf sysFunc) sysConfs);
    in
    {
      homeConfigurations = mkSystems home-manager.lib.homeManagerConfiguration [
        darwinConfig
        linuxConfig
        # t2Config
      ];

      darwinConfigurations = mkSystems nix-darwin.lib.darwinSystem [
        darwinConfig
      ];

      nixosConfigurations = mkSystems nixpkgs.lib.nixosSystem [
        linuxConfig
        t2Config
      ];
    };
}
