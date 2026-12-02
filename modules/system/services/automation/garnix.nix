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
      dummySecret = name: contents: pkgs.writeText "garnix-${name}" contents;
      serverShared = ../../../../secrets/server-shared.yaml;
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
        maxConcurrentBuilds = 2;

        forges."dawn.wine" = {
          kind = "gitea";
          webUrl = "https://dawn.wine";
          apiUrl = "https://dawn.wine/api/v1";
          oauthClientId = "af6672ff-69a3-4b81-a78a-1791829ecf4b";
          admins = [
            "foxtrottt"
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
          githubAccessTokenPath = config.sops.secrets."garnix/github-access-token".path;

          # The following secrets are unused but required for garnix to run, set to random valid values.
          githubWebhookSecretPath = "${dummySecret "webhook" "3b1271a510952a8cde6f5f45f11f929ad6b634a70218881d6982c4dc9e11d128"}";
          githubClientSecretPath = "${dummySecret "clientSecret" "71fdbdfdb0e722cda09dcb9b14235488bc5f3baab900f7087a0f56904a5e79c2"}";
          githubClientIdPath = "${dummySecret "clientId" "7e681ad07ee36f4ae9a30f7e14353652"}";
          githubAppIdPath = "${dummySecret "appId" "1"}";
          githubAppPkPath = "${dummySecret "appPk" ''
            -----BEGIN RSA PRIVATE KEY-----
            MIIEowIBAAKCAQEAkXPuthBBGI52vwL9+MWlncpBYw3hJ/eAh/ZBpSHYr8MCQR1Z
            aS+uUXA9SI5Z+8oaaV+VM8YFI+0VI4xH3Aws1+VQ0cOMLa1xO48E3WaPw7tCiZLO
            2D3joP9WPvtm/Gcfdy+UHLBRtBDRr+4GBzQT4WBMKsQKda8PR7TBi+piXuD+1bav
            kLiZLIl4yXkQCnSxzRn2JcM0Gw60lh9MKsO9KyjK7R+f7x25DplXLK5fxflg+7Be
            8m0FiytXJKM2p/9vfWIY5zrEzZ/I83YqZOJ6BsRiyroO+PBJvc5XwPsU3njGTwN8
            q5ZB/QACC7HbO58E8lEkqj47qESyKe6Iygiu1wIDAQABAoIBACTe84MZabb03isb
            cg/u4kW2cI7QhOPhvKY6iXd3tfsP/vFMpE6itJiWUCKlWzAVkk5l2WePadwqjDI/
            rDOerntn+O3DmTQ3BD4pyfzps8XVIU/IdECip6I3N8Ctb/TJm1NWL0B6faucm9ry
            Bnsq+2MlSwmIOnKMlt4BdxKlrpwIIRxO3S7Bt1j/sVBsyb+9imTpH0239uhnBpIC
            YPP4q+Qr4j6KdighiPWAP4dmq1NQL3Vth5kj2IhpNdTCbd6Ku3Prmhn7Ya7NvRot
            q2RdZJ+qj9IRB6pJFr1l3CngGY38MrV31V/0NIwz+4ddg80PGgbWkVliubTbwFaf
            7WNcmgECgYEAwV3nsiaJstsFwi4eO4/887xD4lr25kmrwjbcD4D8Z2Kb/FC7KXfq
            wQ8uvf6xVtSs6zp1jYESB54bv9ND1KexXYKyrPL+WjV2p0lxoLLWw0+DJ28Qi9Yb
            hrLFeHw6L6MURWiaDr985YwN4qM9tszY09Zvppir4byOaBBmfcxVGwECgYEAwJD5
            DPQZ0VW8clsYWafURm8Ww3rNdygBR/DyKuP4nf7LnDr2QgCMvmlS0iOVeJnXWbMp
            NFy7A6eJYo5IZbsTYATW3rdEoodH2CVn87KehXc9ip2OVXUDrwygxYH8vWGkoK4I
            +6XWcd6jgccVXt9fr4u29YJiZSU2tc6i9p10AdcCgYAMZSGaCOBgx6tp1Bz6AnPb
            h+DuHJihEG3jKDMZB1KmqeqH1QD6WoaA06FSaoYho8Zl2bx5UqG+PUNYG4nIkutK
            rDsZ3QWy8KRnesy+2Vfs8ybcG0F7RUFEdCc2Xvg334NII7lkYp/18vFc6svk8OKh
            SaikjDrQYI7cWtjHDZcTAQKBgExDXg8OQYdRQC+9+hfPytcWOdqzMNpHArLeLtpj
            rNvNxA+cnlinZRYoGj/VDeZUbyA8P05Yh0w8NsHMfcmkXFkDsaFEza7cisyEi/XM
            wNE01y+llHAtxoa2JpnyEAlkuVFVe4NGO3afaPwFv2Xyay/X0l7LA3LxWQiJzKqE
            0yPDAoGBAJaMJjFwyWy5IZP0To1+A8IQvBVf+aH3jhwY4HOOaVQoFIFspxq9Giws
            P4J/BV3Dxiq0wns6TtllkzyCGB/+VrrSTveMbyK+Y3EUdb8ypSt81UzVjuTZ5B9w
            5K77lNfKwNIqIHwufbu0+fJcTZhVnYe6eltgINsMDKTbJnyfmLEq
            -----END RSA PRIVATE KEY-----
          ''}";
        };
      };

      garnix.actionRunner.authorizedKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDhrPKe6gA8vFbkLkQNNBxBijgHtMETVIQ/d3rjNqZR/ garnix-action-runner";
      garnix.fluent-bit.opensearch = {
        port = 9200;
        tls = false;
      };

      systemd.services.garnixServer.environment."GARNIX_NIX_EVALK_POOL_SIZE" = "4";
      systemd.services.garnixServer.environment."GARNIX_BUILD_TIMEOUT_MINUTES" = "180";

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

        "garnix/github-access-token" = {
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
