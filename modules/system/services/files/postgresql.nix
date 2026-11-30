{ inputs, ... }:
{
  flake.nixosModules.postgresql =
    {
      pkgs,
      ...
    }:
    {
      services.postgresql = {
        enable = true;
        package = pkgs.postgresql_17;

        # both ensureDatabases and ensureUsers are set on a case-by-case bases in service module files.
      };

      systemd.services.postgresql = {
        after = [ "media-hdd1.mount" ];
        requires = [ "media-hdd1.mount" ];
      };

      systemd.tmpfiles.rules = [
        "z /media/hdd1/services/postgresql 0770 postgresql sql"
      ];

      users.users.postgresql = {
        isSystemUser = true;
        group = "postgresql";
        extraGroups = [ "sql" ];
      };

      users.groups.postgresql = { };
      users.groups.sql = { };
    };
}
