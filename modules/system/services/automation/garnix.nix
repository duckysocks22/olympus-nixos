{ inputs, ... }:
{
  flake.nixosModules.garnix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      serverShared = "${pkgs.secrets}/share/secrets/server-shared.yaml";
    in
    {
      imports = [
        inputs.garnix.nixosModules.garnix
        inputs.self.nixosModules.opensearch
      ];

      services.garnixServer = {
        enable = true;
        hostname = "ci.olympus.moe";
        url = "https://ci.olympus.moe";
        adminGithubLogin = "duckysocks22";
        githubAppName = "olympus-ci-app";
        maxConcurrentBuilds = 2;

        forges."dawn.wine" = {
          kind = "gitea";
          webUrl = "https://dawn.wine";
          apiUrl = "https://dawn.wine/api/v1";
          oauthClientId = "af6672ff-69a3-4b81-a78a-1791829ecf4b";
          admins = [
            "duckysocks22"
          ];
          oauthClientSecretFile = config.sops.secrets."garnix/client-secret".path;
        };

        database = {
          host = "localhost";
          port = 5432;
          user = "garnix";
          name = "garnix";
          ssl.mode = "disable";
        };

        opensearch = {
          url = "http://127.0.0.1:9200/_msearch";
          host = "127.0.0.1";
        };

        secrets = {
          databasePasswordPath = config.sops.secrets."garnix/database-pass".path;
          opensearchCredentialPath = config.sops.secrets."garnix/opensearch-cred".path;
          jwtKeyPath = config.sops.secrets."garnix/jwtKey".path;
          repoSecretsKeyPath = config.sops.secrets."garnix/repo/secret".path;
          repoSecretsPubKeyPath = config.sops.secrets."garnix/repo/pub".path;
          actionRunnerSshPath = config.sops.secrets."garnix/ssh/secret".path;
          githubAccessTokenPath = config.sops.secrets."garnix/github/access-token".path;
          githubWebhookSecretPath = config.sops.secrets."garnix/github/webhook-secret".path;
          githubClientSecretPath = config.sops.secrets."garnix/github/client-secret".path;
          githubClientIdPath = config.sops.secrets."garnix/github/client-id".path;
          githubAppIdPath = config.sops.secrets."garnix/github/app-id".path;
          githubAppPkPath = config.sops.secrets."garnix/github/app-pk".path;
        };
      };

      garnix.actionRunner.authorizedKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDhrPKe6gA8vFbkLkQNNBxBijgHtMETVIQ/d3rjNqZR/ garnix-action-runner";
      garnix.fluent-bit.opensearch = {
        port = 9200;
        tls = false;
      };

      systemd.services.garnixServer.environment."GARNIX_NIX_EVAL_POOL_SIZE" = "2";
      systemd.services.garnixServer.environment."GARNIX_BUILD_TIMEOUT_MINUTES" = "180";
      systemd.services.garnixServer.environment."GARNIX_ALLOWED_LOGINS" =
        "dawn.wine:foxtrottt,github:duckysocks22"; # Seperate with commas

      services.garnixServer.evalMemory.defaultGigabytes = 64;

      services.postgresql.ensureDatabases = [ "garnix" ];
      services.postgresql.ensureUsers = [
        {
          name = "garnix";
          ensureDBOwnership = true;
        }
      ];

      users.users.garnix = {
        isSystemUser = true;
        group = "garnix";
        extraGroups = [ "sql" ];
      };

      users.groups.garnix = { };

      systemd.services.garnixServer = {
        partOf = [ "postgresql.service" ];
        requires = [
          "garnix-db-password.service"
          "postgresql.service"
        ];

        after = [
          "garnix-db-password.service"
          "postgresql.service"
        ];

        serviceConfig = {
          MemoryHigh = "8G";
          MemoryMax = "16G";
        };
      };

      systemd.services.garnix-db-password = {
        description = "Set the garnix PostgreSQL role password";
        after = [
          "postgresql.service"
          "postgresql-setup.service"
        ];
        before = [ "garnixServer.service" ];
        requires = [
          "postgresql.service"
          "postgresql-setup.service"
        ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = false;
          User = "postgres";
          LoadCredential = "dbpass:${config.sops.secrets."garnix/database-pass".path}";
        };

        path = [ config.services.postgresql.package ];
        script = ''
          psql -d postgres -v ON_ERROR_STOP=1 <<SQL
          SET password_encryption = 'md5';
          ALTER ROLE garnix WITH PASSWORD '$(cat "$CREDENTIALS_DIRECTORY/dbpass")';
          SQL
        '';
      };

      sops.secrets = {
        "garnix/database-pass" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/client-secret" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/opensearch-cred" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/jwtKey" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/repo/secret" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/repo/pub" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/ssh/secret" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/access-token" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/client-id" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/client-secret" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/app-id" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/app-pk" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };

        "garnix/github/webhook-secret" = {
          mode = "400";
          owner = config.users.users.garnix.name;
          group = config.users.users.garnix.group;
          sopsFile = serverShared;
        };
      };

      # Fix for stream bug in garnix as of 11/30/26
      virtualisation.containers.policy.default = [ { type = "insecureAcceptAnything"; } ];
      environment.etc."containers/policy.json".text = lib.mkForce null;

      # Garnix forces 'nginx' to be enabled for it's reverse proxy. Force disabling in favor of established caddy.
      services.nginx.enable = lib.mkForce false;
      garnix.fluent-bit.enableNginxLogParsing = lib.mkForce false;
      garnix.custom-gc.enable = lib.mkForce false;
    };
}
