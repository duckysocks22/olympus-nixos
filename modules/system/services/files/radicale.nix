_: {
  flake.nixosModules.radicale =
    {
      config,
      ...
    }:
    {
      services.radicale = {
        enable = true;
        settings = {
          server.hosts = [ "127.0.0.1:5232" ];

          auth = {
            type = "htpasswd";
            htpasswd_filename = config.sops.secrets."radicale/htpasswd".path;
            htpasswd_encryption = "bcrypt";
          };

          storage.filesystem_folder = "/media/hdd1/services/radicale/collections";
        };
      };

      sops.secrets."radicale/htpasswd" = {
        owner = "radicale";
        group = "radicale";
        mode = "0400";
      };

      users.users.radicale = {
        isSystemUser = true;
        group = "radicale";
      };

      systemd.tmpfiles.rules = [
        "Z /media/hdd1/services/radicale 0700 radicale radicale"
      ];
    };
}
