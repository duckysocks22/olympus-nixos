_: {
  flake.nixosModules.netbirdClient =
    {
      config,
      pkgs-unstable,
      pkgs,
      ...
    }:
    let
      hostUsers = {
        athena-nixos = "foxtrot";
        circe-nixos = "foxtrot";
        dionysus-nixos = "deck";
        ariadne-nixos = "deck";
        nyx-nixos = "server";
        aether-nixos = "server";
      };
    in
    {
      services.netbird = {
        package = pkgs-unstable.netbird;

        clients.wt0 = {
          config.ManagementURL = {
            Scheme = "https";
            Host = "netbird.olympus.moe:443";
          };
          config.DisableFirewall = true;

          login = {
            enable = true;
            setupKeyFile = config.sops.secrets."netbird/setupKey/${config.networking.hostName}".path;
            systemdDependencies = [ "sops-install-secrets.service" ];
          };

          port = 51821;
          ui.enable = true;
          openFirewall = true;
          openInternalFirewall = false;
        };
      };

      systemd.services.netbird-wt0.restartTriggers = [
        config.environment.etc."netbird-wt0/config.d/50-nixos.json".text
      ];

      # DisableFirewall removes the firewall manager, so netbird can no longer
      # DNAT its fallback :5053 resolver onto :53; let it bind :53 directly.
      systemd.services.netbird-wt0.serviceConfig.AmbientCapabilities = [
        "CAP_NET_BIND_SERVICE"
      ];

      users.users.${hostUsers.${config.networking.hostName}}.extraGroups = [ "netbird-wt0" ];

      sops.secrets."netbird/setupKey/${config.networking.hostName}" = {
        sopsFile = "${pkgs.secrets}/share/secrets/${config.networking.hostName}.yaml";
        mode = "640";
        owner = "netbird-wt0";
        group = "netbird-wt0";
        restartUnits = [ "netbird-wt0.service" ];
      };
    };
}
