{ inputs }:

sysFuncType: sysConfs:

let
  inherit (inputs) nixpkgs home-manager nix-darwin;
  lib = nixpkgs.lib;

  sysFunc =
    if sysFuncType == "nixos" then
      nixpkgs.lib.nixosSystem
    else if sysFuncType == "darwin" then
      nix-darwin.lib.darwinSystem
    else if sysFuncType == "home" then
      home-manager.lib.homeManagerConfiguration
    else
      null;

  mkSys =
    userConfig:
    let
      useHM = sysFuncType == "home";
      key = if useHM then "${userConfig.username}@${userConfig.hostname}" else userConfig.hostname;
      module = if useHM then ../hosts/${userConfig.hostname}/home.nix else ../hosts/${userConfig.hostname};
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

lib.mergeAttrsList (map (sysConf: mkSys sysConf) sysConfs)
