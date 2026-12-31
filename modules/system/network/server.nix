_: {
  flake.nixosModules.serverNetwork =
    {
      inputs,
      config,
      lib,
      ...
    }:
    let
      IPv4Address = {
        "nyx-nixos" = "172.17.100.1/16";
        "aether-nixos" = "107.174.36.56/24";
      };
      adapter = {
        "nyx-nixos" = "enp34s0";
        "aether-nixos" = "ens3";
      };
      gateway = {
        "nyx-nixos" = "172.17.0.254";
      };
      useDhcp = {
        "nyx-nixos" = false;
        "aether-nixos" = true;
      };
      nyxInterfaces = {
        "enp34s0" = {
          allowedTCPPorts = [
            80
            443
            139
            445
            631
            853
            854
            1823
            1824
            3003
            3005
            5006
            7989
            8123
            8384
            5357
            22000
            25665
            25765
            25865
            25965
            26065
          ];
          allowedUDPPorts = [
            137
            138
            631
            853
            3702
            21027
            22000
          ];
        };
        "nb-wt0" = {
          allowedTCPPorts = [
            853
            1823
            1824
            8123
            8384
            22000
          ];
          allowedUDPPorts = [
            853
            21027
            22000
          ];
        };
        "wg-relay" = {
          allowedTCPPorts = [
            80
            443
            33080
            25665
            25765
            25865
            25965
            26065
          ];
          allowedUDPPorts = [ ];
        };
      };
    in
    {
      imports = [
        inputs.self.nixosModules.aetherIngress
        inputs.self.nixosModules.netbirdClient
      ];

      systemd.network = {
        enable = true;
        networks."${adapter.${config.networking.hostName}}" = {
          matchConfig.Name = adapter.${config.networking.hostName};
          networkConfig = {
            DHCP = if useDhcp.${config.networking.hostName} then "yes" else "no";
            DNS = "9.9.9.9";
          }
          // lib.optionalAttrs (!useDhcp.${config.networking.hostName}) {
            Address = IPv4Address.${config.networking.hostName};
            Gateway = gateway.${config.networking.hostName};
          };
          linkConfig.RequiredForOnline = "yes";
        };
      };

      networking.useDHCP = false;

      networking.firewall = {
        checkReversePath = "loose";
        allowedTCPPorts = [
          22
          53
        ];
        allowedUDPPorts = [ 53 ];
      }
      // lib.optionalAttrs (config.networking.hostName == "nyx-nixos") {
        interfaces = nyxInterfaces;
      };

      services.fail2ban = {
        enable = true;
        maxretry = 5;

        ignoreIP = lib.optionals (IPv4Address ? ${config.networking.hostName}) [
          IPv4Address.${config.networking.hostName}
        ];

        bantime = "24h";

        bantime-increment = {
          enable = true;
          formula = "ban.Time * math.exp(float(ban.Count+1)*banFactor)/math.exp(1*banFactor)";
          # multipliers = "1 2 4 8 16 32 64";
          maxtime = "168h";
          overalljails = true;
        };

        jails = {
          sshd.settings = {
            enabled = true;
          };
        };
      };
    };
}
