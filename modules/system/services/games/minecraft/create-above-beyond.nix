_: {
  flake.nixosModules.create-above-beyond =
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

      cfg = config.server.minecraft.servers.create-above-beyond;
    in
    {
      options.server.minecraft.servers.create-above-beyond = mkOption {
        type = types.submodule { options.enable = mkEnableOption "create_above_beyond"; };
      };

      config = mkMerge [
        (mkIf cfg.enable {
          systemd.services.mc-create-above-beyond = util.functions.mkSimpleService {
            description = "Minecraft Create Above and Beyond Server";
            ExecStart = pkgs.writeShellScript "start.sh" ''
              set -e

              cd /media/hdd1/game-servers/minecraft/Create_Above_and_Beyond

              echo $$ > /run/mc-create-above-beyond/server.pid

              exec ${pkgs.jdk8}/bin/java -Xmx6G -Xms4G -Dsun.rmi.dgc.server.gcInterval=2147483646 -XX:+UnlockExperimentalVMOptions -XX:G1NewSizePercent=0 -XX:G1ReservePercent=20 -XX:MaxGCPauseMillis=50 -XX:G1HeapRegionSize=32M -XX:+UseG1GC -jar forge-1.16.5-36.2.26.jar nogui
            '';

            user = "minecraft";
            serviceConfig = {
              RuntimeDirectory = "mc-create-above-beyond";
              RuntimeDirectoryMode = "0750";
              ExecStop = "${pkgs.coreutils}/bin/kill -CONT $MAINPID";
            };
          };

          systemd.services.mc-create-above-beyond-idle = util.functions.mc-server-idle {
            server-service-name = "mc-create-above-beyond";
            server-name = "Create Above and Beyond";
            mc-server-dir = "/media/hdd1/game-servers/minecraft/Create_Above_and_Beyond";
            listen-port = 26065;
            backend-port = 26066;
          };

          networking.firewall.allowedTCPPorts = [ 26065 ];
        })
      ];
    };
}
