{
  description = "cybardev/nix-dotfiles";

  outputs =
    _:
    let
      mkSystems = import ./sys/mkSystems.nix {
        inputs = import ./.tack;
      };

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
      homeConfigurations = mkSystems "home" [
        darwinConfig
        linuxConfig
        # t2Config
      ];

      darwinConfigurations = mkSystems "darwin" [
        darwinConfig
      ];

      nixosConfigurations = mkSystems "nixos" [
        linuxConfig
        t2Config
      ];
    };
}
