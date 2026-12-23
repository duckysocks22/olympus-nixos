{ inputs, ... }:
{
  flake.nixosModules.minecraft =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib)
        mkIf
        mkOption
        mkMerge
        mkEnableOption
        types
        ;

      cfg = config.server.minecraft;
    in
    {
      imports = [
        inputs.self.nixosModules.vanilla-forever
        inputs.self.nixosModules.ntnh
        inputs.self.nixosModules.star-technology
        inputs.self.nixosModules.monifactory
        inputs.self.nixosModules.create-above-beyond
      ];

      options = {
        server.minecraft = mkOption {
          type = types.submodule {
            options = {
              enable = mkEnableOption "minecraft";

              servers = mkOption {
                type = types.submodule { };
              };
            };
          };
        };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          users.users.minecraft = {
            isSystemUser = true;
            group = "minecraft";
          };

          users.groups.minecraft = { };

          systemd.tmpfiles.rules = [
            "Z /media/hdd1/game-servers/minecraft 0700 minecraft minecraft"
          ];

          environment.systemPackages = with pkgs; [
            rcon-cli
          ];
        })
      ];
    };
}
