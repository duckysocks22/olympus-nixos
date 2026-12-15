_: {
  flake.nixosModules.simpleService =
    { pkgs, inputs, ... }:
    {
      _module.args.util.functions = {
        mkSimpleService =
          {
            description ? "a description",
            ExecStart,
            type ? "simple",
            user ? "root",
            serviceConfig ? { },
          }:
          {
            description = "${description}";
            wantedBy = [ "multi-user.target" ];
            after = [ "network.target" ];
            serviceConfig = {
              ExecStart = "${ExecStart}";
              Type = "${type}";
              User = "${user}";
              Restart = "always";
            }
            // serviceConfig;
          };

        mc-server-idle =
          {
            description ? "Idle service for a minecraft server",
            server-service-name,
            server-name ? server-service-name,
            mc-server-dir,
            listen-port,
            backend-port,
          }:
          {
            inherit description;
            wantedBy = [ "multi-user.target" ];
            after = [
              "network.target"
              "${server-service-name}.service"
            ];

            environment = {
              MC_SERVER_DIR = mc-server-dir;
              MC_PID_FILE = "/run/${server-service-name}/server.pid";
              MC_LISTEN_PORT = toString listen-port;
              MC_BACKEND_PORT = toString backend-port;
              MC_NAME = server-name;
            };

            serviceConfig = {
              User = "minecraft";
              ExecStart = "${pkgs.python3}/bin/python3 ${
                inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.assets
              }/share/assets/minecraft/server-idle.py";
              Restart = "always";
              RestartSec = 2;
              NoNewPrivileges = true;
              PrivateTmp = true;
              ProtectSystem = "strict";
              ProtectHome = true;
              CapabilityBoundingSet = "";
            };
          };
      };
    };
}
