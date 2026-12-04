_: {
  flake.nixosModules.forgejo-dawnwine-runner =
    {
      config,
      pkgs,
      ...
    }:
    let
      serverShared = "${pkgs.secrets}/share/secrets/server-shared.yaml";
    in
    {
      # Packages needed for some runner actions
      environment.systemPackages = with pkgs; [
        nodejs_22
      ];

      systemd.services.forgejo-dawnwine-runner = {
        wantedBy = [ "multi-user.target" ];
        wants = [
          "network-online.target"
          "sops-install-secrets.service"
        ];
        after = [
          "network-online.target"
          "sops-install-secrets.service"
        ];
        serviceConfig = {
          User = config.users.users.forgejo-runner.name;
          StateDirectory = "forgejo-dawnwine-runner";
          WorkingDirectory = "/var/lib/forgejo-dawnwine-runner";
          ExecStart = "${pkgs.forgejo-runner}/bin/forgejo-runner daemon --config /run/secrets/rendered/forgejo-dawnwine-runner.yaml";
        };
      };

      sops.secrets."forgejo/dawn-wine/runner/token" = {
        mode = "0400";
        owner = config.users.users.forgejo-runner.name;
        group = config.users.users.forgejo-runner.group;
        sopsFile = serverShared;
      };

      sops.templates."forgejo-dawnwine-runner.yaml" = {
        mode = "0400";
        owner = config.users.users.forgejo-runner.name;
        restartUnits = [ "forgejo-dawnwine-runner.service" ];
        content = ''
          log:
            level: info

          runner:
            labels:
              - nix:host
            envs:
              PATH: /run/current-system/sw/bin:/run/wrappers/bin:/usr/bin:/bin

          host:
            workdir_parent: /var/lib/forgejo-dawnwine-runner/act

          cache:
            enabled: true
            dir: /var/lib/forgejo-dawnwine-runner/act-cache

          container:
            network: host

          server:
            connections:
              dawn:
                url: https://dawn.wine/
                uuid: f594ac32-f236-444f-89e3-e996fbfa20cb
                token: ${config.sops.placeholder."forgejo/dawn-wine/runner/token"}
        '';
      };

      users.users.forgejo-runner = {
        isSystemUser = true;
        group = "forgejo-runner";
        home = "/var/lib/forgejo-dawnwine-runner";
      };

      users.groups.forgejo-runner = { };
    };
}
