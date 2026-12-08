_: {
  flake.nixosModules.nextcloud =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      services.nextcloud = {
        enable = true;
        package = pkgs.nextcloud35;
        hostName = "cloud.olympus.moe";
        https = true;
        database.createLocally = true;
        extraAppsEnable = true;

        extraApps = {
          inherit (config.services.nextcloud.package.packages.apps)
            news
            contacts
            calendar
            tasks
            onlyoffice
            ;
        };

        config = {
          adminuser = "foxtrot";
          adminpassFile = config.sops.secrets."nextcloud/admin/pass".path;
          dbtype = "pgsql";
        };

        settings = {
          trusted_proxies = [ "127.0.0.1" ];
          maintenance_window_start = 1;
          default_phone_region = "US";
          log_type = "systemd";
          serverid = 0;
        };
      };

      services.postgresql = {
        ensureDatabases = [ "nextcloud" ];
        ensureUsers = [
          {
            name = "nextcloud";
            ensureDBOwnership = true;
          }
        ];
      };

      # module adds nginx here, but nginx is force-disabled on this host; caddy serves static app files
      users.groups.nextcloud.members = [ "caddy" ];

      services.phpfpm.pools.nextcloud.settings = {
        "listen.owner" = "caddy";
        "listen.group" = "caddy";
      };

      systemd.services =
        lib.genAttrs [ "phpfpm-nextcloud" "nextcloud-setup" "nextcloud-update-db" "nextcloud-cron" ] (_: {
          serviceConfig.BindReadOnlyPaths = [ "/dev/null:/etc/ld-nix.so.preload" ];
        })
        // {
          nextcloud-custom-config = {
            path = [ config.services.nextcloud.occ ];
            after = [ "nextcloud-setup.service" ];
            wantedBy = [ "multi-user.target" ];

            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              BindReadOnlyPaths = [ "/dev/null:/etc/ld-nix.so.preload" ];
            };

            script = ''
              nextcloud-occ theming:config name "Olympus Cloud"
              nextcloud-occ theming:config url "https://cloud.olympus.moe";
              nextcloud-occ theming:config color "#3253a5";
            '';
          };
        };

      sops.secrets."nextcloud/admin/pass" = { };
    };
}
