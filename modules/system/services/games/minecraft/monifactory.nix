_: {
  flake.nixosModules.monifactory =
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

      cfg = config.server.minecraft.servers.monifactory;
    in
    {
      options.server.minecraft.servers.monifactory = mkOption {
        type = types.submodule { options.enable = mkEnableOption "monifactory"; };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          systemd.services.mc-monifactory = util.functions.mkSimpleService {
            description = "Minecraft Monofactory Server";
            ExecStart = pkgs.writeShellScript "start.sh" ''
              set -e

              cd /media/hdd1/game-servers/minecraft/monifactory

              echo $$ > /run/mc-monifactory/server.pid

              exec ${pkgs.jdk17}/bin/java -Xms2500M -Xmx6G @libraries/net/minecraftforge/forge/1.20.1-47.4.13/unix_args.txt "$@"
            '';

            user = "minecraft";
            serviceConfig = {
              RuntimeDirectory = "mc-monifactory";
              RuntimeDirectoryMode = "0750";
              ExecStop = "${pkgs.coreutils}/bin/kill -CONT $MAINPID";
            };
          };

          systemd.services.mc-monifactory-idle = util.functions.mc-server-idle {
            server-service-name = "mc-monifactory";
            server-name = "Monifactory";
            mc-server-dir = "/media/hdd1/game-servers/minecraft/monifactory";
            listen-port = 25965;
            backend-port = 25966;
          };

          networking.firewall.allowedTCPPorts = [ 25965 ];
        })
      ];
    };
}
