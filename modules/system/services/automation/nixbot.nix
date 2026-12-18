_: {
  flake.nixosModules.nixbot =
    {
      inputs,
      config,
      ...
    }:
    {
      imports = [ inputs.nixbot.nixosModules.nixbot ];

      services.nixbot = {
        enable = true;
        domain = "nixbot.olympus.moe";
        admins = [ "oidc:sso.olympus.moe:foxtrottt" ];
        nginx.enable = false;
        useHTTPS = true;
        port = 8010;

        # dawn.wine
        gitea = {
          enable = true;
          instanceUrl = "https://dawn.wine";
          tokenFile = config.sops.secrets."nixbot/forgejo/dawn-wine/token".path;
          oauthId = "9f461255-fdfd-411f-8645-ff93566fe6de";
          oauthSecretFile = config.sops.secrets."nixbot/forgejo/dawn-wine/oauth-secret".path;
          userAllowlist = [ "foxtrottt" ];

          topic = "nixbot-olympus";
        };

        # GitHub
        github = {
          enable = true;
          appId = 6285671;
          appSecretKeyFile = config.sops.secrets."nixbot/github/app-key".path;
          webhookSecretFile = config.sops.secrets."nixbot/github/webhook-secret".path;
          oauthId = "Iv23liZXRbP5bkMVZis3";
          oauthSecretFile = config.sops.secrets."nixbot/github/oauth-secret".path;
        };

        # SSO
        oidc = {
          enable = true;
          name = "PocketID";
          discoveryUrl = "https://sso.olympus.moe/.well-known/openid-configuration";
          clientId = "4622bf75-c1bb-4137-af16-0ac5c9203f71";
          clientSecretFile = config.sops.secrets."nixbot/oidc/clientSecret".path;
          mapping.username = "preferred_username";
        };

        buildSystems = [ "x86_64-linux" ];
        evalWorkerCount = 2;
        evalMaxMemorySize = 4096;
      };

      sops.secrets = {
        "nixbot/forgejo/dawn-wine/token" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };

        "nixbot/forgejo/dawn-wine/oauth-secret" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };

        "nixbot/github/app-key" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };

        "nixbot/github/webhook-secret" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };

        "nixbot/github/oauth-secret" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };

        "nixbot/oidc/clientSecret" = {
          owner = "nixbot";
          group = "nixbot";
          mode = "0400";
        };
      };
    };
}
