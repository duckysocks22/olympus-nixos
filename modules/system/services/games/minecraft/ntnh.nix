_: {
  flake.nixosModules.ntnh =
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

      cfg = config.server.minecraft.servers.ntnh;
    in
    {
      options.server.minecraft.servers.ntnh = mkOption {
        type = types.submodule { options.enable = mkEnableOption "ntnh"; };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          systemd.services.mc-ntnh = util.functions.mkSimpleService {
            description = "Minecraft Nuclear Tech New Horizons Server";
            ExecStart = pkgs.writeShellScript "start.sh" ''
              set -e

              cd /media/hdd1/game-servers/minecraft/ntnh-server

              echo $$ > /run/mc-ntnh/server.pid

              SERVER_JAR="forge-1.7.10-10.13.4.1614-1.7.10-universal.jar"

              exec ${pkgs.jdk8}/bin/java -Xms4G -Xmx8G -XX:+UseG1GC -XX:+UnlockExperimentalVMOptions -XX:MaxGCPauseMillis=100 -jar "$SERVER_JAR" nogui

            '';

            user = "minecraft";
            serviceConfig = {
              RuntimeDirectory = "mc-ntnh";
              RuntimeDirectoryMode = "0750";
              ExecStop = "${pkgs.coreutils}/bin/kill -CONT $MAINPID";
            };
          };

          systemd.services.mc-ntnh-idle = util.functions.mc-server-idle {
            server-service-name = "mc-ntnh";
            server-name = "Nuclear Tech: New Horizons";
            mc-server-dir = "/media/hdd1/game-servers/minecraft/ntnh-server";
            listen-port = 25665;
            backend-port = 25666;
          };

          networking.firewall.allowedTCPPorts = [ 25665 ];
        })
      ];
    };
}
