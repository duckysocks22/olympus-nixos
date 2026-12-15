_: {
  flake.nixosModules.vanilla-forever =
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

      cfg = config.server.minecraft.servers.vanilla-forever;
    in
    {
      options.server.minecraft.servers.vanilla-forever = mkOption {
        type = types.submodule { options.enable = mkEnableOption "vanilla-forever"; };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          systemd.services.mc-forever = util.functions.mkSimpleService {
            description = "Minecraft Vanilla";
            ExecStart = pkgs.writeShellScript "start.sh" ''
              set -e

              cd /media/hdd1/game-servers/minecraft/forever_vanilla

              SERVER_JAR="server.jar"

              echo $$ > /run/mc-forever/server.pid

              exec ${pkgs.jdk25}/bin/java -Xms4G -Xmx8G -jar "$SERVER_JAR" nogui
            '';

            user = "minecraft";
            serviceConfig = {
              RuntimeDirectory = "mc-forever";
              RuntimeDirectoryMode = "0750";
              ExecStop = "${pkgs.coreutils}/bin/kill -CONT $MAINPID";
            };
          };

          systemd.services.mc-forever-idle = util.functions.mc-server-idle {
            server-service-name = "mc-forever";
            server-name = "Vanilla Forever";
            mc-server-dir = "/media/hdd1/game-servers/minecraft/forever_vanilla";
            listen-port = 25865;
            backend-port = 25866;
          };

          networking.firewall.allowedTCPPorts = [ 25865 ];
        })
      ];
    };
}
