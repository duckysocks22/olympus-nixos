_: {
  flake.nixosModules.tinyauth =
    {
      config,
      ...
    }:
    {
      services.tinyauth = {
        enable = true;
        user = "tinyauth";
        environmentFile = config.sops.secrets."tinyauth/environment".path;
        settings = {
          APPURL = "https://auth.olympus.moe";
          SERVER_ADDRESS = "127.0.0.1";
          SERVER_PORT = 1412;
          AUTH_TRUSTEDPROXIES = "127.0.0.1";
          OAUTH_PROVIDERS_POCKETID_NAME = "Pocket ID";
          OAUTH_PROVIDERS_POCKETID_AUTHURL = "https://sso.olympus.moe/authorize";
          OAUTH_PROVIDERS_POCKETID_CLIENTID = "b449a2c6-311a-445a-b65c-d6aef36064a3";
          OAUTH_PROVIDERS_POCKETID_TOKENURL = "https://sso.olympus.moe/api/oidc/token";
          OAUTH_PROVIDERS_POCKETID_USERINFOURL = "https://sso.olympus.moe/api/oidc/userinfo";
          OAUTH_PROVIDERS_POCKETID_REDIRECTURL = "https://auth.olympus.moe/api/oauth/callback/pocketid";
          OAUTH_PROVIDERS_POCKETID_SCOPES = "openid email profile groups";
        };
      };

      sops.secrets."tinyauth/environment" = {
        owner = "tinyauth";
        group = "tinyauth";
        mode = "0400";
      };

      users.users.tinyauth = {
        isSystemUser = true;
        group = "tinyauth";
      };

      users.groups.tinyauth = { };

    };
}
