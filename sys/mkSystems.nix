{ inputs }:

sysFuncType: sysConfs:

let
  inherit (inputs) nixpkgs home-manager nix-darwin;
  inherit (nixpkgs) lib;

  sysFunc =
    {
      nixos = nixpkgs.lib.nixosSystem;
      darwin = nix-darwin.lib.darwinSystem;
      home = home-manager.lib.homeManagerConfiguration;
    }
    .${sysFuncType};

  mkSys =
    userConfig:
    let
      useHM = sysFuncType == "home";
      key = if useHM then "${userConfig.username}@${userConfig.hostname}" else userConfig.hostname;
      module =
        if useHM then ../hosts/${userConfig.hostname}/home.nix else ../hosts/${userConfig.hostname};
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
in

lib.mergeAttrsList (map mkSys sysConfs)
