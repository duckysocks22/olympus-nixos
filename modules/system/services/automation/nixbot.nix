_: {
  flake.nixosModules.nixbot =
    {
      inputs,
      config,
      pkgs,
      lib,
      ...
    }:
    let
      # nix 2.35 links mimalloc into the nix CLI and nix-eval-jobs; together
      # with the system graphene-hardened-malloc preload it aborts on free.
      pkgs-no-mimalloc = pkgs.extend (
        _final: prev: {
          nixVersions =
            prev.nixVersions
            // lib.optionalAttrs (prev.nixVersions ? nixComponents_2_35) {
              nixComponents_2_35 = prev.nixVersions.nixComponents_2_35.overrideScope (
                _final: _prev: { withMimalloc = false; }
              );
            };
        }
      );
      nix-eval-jobs =
        (pkgs-no-mimalloc.callPackage "${inputs.nixbot}/packages/nix-eval-jobs.nix" { }).overrideAttrs
          (prevAttrs: {
            buildInputs = builtins.filter (p: (p.pname or "") != "mimalloc") (prevAttrs.buildInputs or [ ]);
            postPatch = (prevAttrs.postPatch or "") + ''
              substituteInPlace meson.build \
                --replace-fail "dependency('mimalloc', required: true)" "dependency('mimalloc', required: false)"
              substituteInPlace src/meson.build \
                --replace-fail "dependencies: [mimalloc_dep, nix_eval_jobs_dep]," "dependencies: [nix_eval_jobs_dep],"
            '';
          });
      linksMimalloc = p: builtins.any (d: (d.pname or "") == "mimalloc") (p.buildInputs or [ ]);
    in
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

        packages.nix-eval-jobs = nix-eval-jobs;
      };

      assertions = [
        {
          assertion =
            config.environment.memoryAllocator.provider == "libc"
            || !(linksMimalloc nix-eval-jobs || linksMimalloc nix-eval-jobs.nix);
          message = "nix-eval-jobs/nix must not link mimalloc while a system memory allocator is preloaded";
        }
      ];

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
