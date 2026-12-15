_: {
  flake.nixosModules.star-technology =
    {
      config,
      pkgs,
      util,
      lib,
      ...
    }:
    let
      inherit (lib)
        mkIf
        mkOption
        mkEnableOption
        mkMerge
        types
        ;

      cfg = config.server.minecraft.servers.star-technology;
    in
    {
      options.server.minecraft.servers.star-technology = mkOption {
        type = types.submodule { options.enable = mkEnableOption "star_technology"; };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          systemd.services.mc-star-technology = util.functions.mkSimpleService {
            description = "Minecraft Star Technology Server";
            ExecStart = pkgs.writeShellScript "start.sh" ''
              set -e

              cd /media/hdd1/game-servers/minecraft/Star_Technology

              echo $$ > /run/mc-star-technology/server.pid

              exec ${pkgs.jdk17}/bin/java -Xms2048M -Xmx4G @libraries/net/minecraftforge/forge/1.20.1-47.4.20/unix_args.txt "$@"
            '';

            user = "minecraft";
            serviceConfig = {
              RuntimeDirectory = "mc-star-technology";
              RuntimeDirectoryMode = "0750";
              ExecStop = "${pkgs.coreutils}/bin/kill -CONT $MAINPID";
            };
          };

          systemd.services.mc-star-technology-idle = util.functions.mc-server-idle {
            server-service-name = "mc-star-technology";
            server-name = "Star Technology";
            mc-server-dir = "/media/hdd1/game-servers/minecraft/Star_Technology";
            listen-port = 25765;
            backend-port = 25766;
          };

          networking.firewall.allowedTCPPorts = [ 25765 ];
        })
      ];
    };
}
