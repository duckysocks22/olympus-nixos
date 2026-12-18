_: {
  flake.nixosModules.immich =
    {
      config,
      lib,
      pkgs-unstable,
      ...
    }:
    {
      services.immich = {
        enable = true;
        package = pkgs-unstable.immich;
        host = "127.0.0.1";
        port = 2283;
        openFirewall = false;
        environment.IMMICH_LOG_LEVEL = "warn";

        accelerationDevices = [ "/dev/dri/renderD128" ];

        settings = {
          oauth = {
            enabled = true;
            issuerUrl = "https://sso.olympus.moe";
            clientId = "ec5b96e2-2034-4c32-b187-39472320fc30";
            clientSecret._secret = config.sops.secrets."immich/oidc-client-secret".path;
            scope = "openid email profile";
            signingAlgorithm = "RS256";
            tokenEndpointAuthMethod = "client_secret_post";
            storageLabelClaim = "preferred_username";
            buttonText = "Sign in with Pocket ID";
            autoRegister = true;
            autoLaunch = false;
          };
          backup = {
            database = {
              enabled = true;
              cronExpression = "0 02 * * *";
              keepLastAmount = 14;
            };
          };
          machineLearning = {
            enabled = true;
            urls = [ "http://localhost:3004" ];
            ocr = {
              enabled = true;
              minDetectionScore = 0.5;
              minRecognitionScore = 0.8;
            };
            facialRecognition = {
              enabled = true;
              maxDistance = 0.5;
              minFaces = 3;
              minScore = 0.7;
            };
          };
          map = {
            enabled = true;
            darkStyle = "https://tiles.immich.cloud/v1/style/dark.json";
            lightStyle = "https://tiles.immich.cloud/v1/style/light.json";
          };
          nightlyTasks = {
            clusterNewFaces = true;
            databaseCleanup = true;
            generateMemories = true;
            missingThumbnails = true;
            startTime = "04:00";
            syncQuotaUsage = true;
          };
        };

        machine-learning = {
          enable = true;
          environment = {
            IMMICH_PORT = lib.mkForce "3004";
            MACHINE_LEARNING_CACHE_FOLDER = lib.mkForce "/media/hdd1/media/immich/machine-learning/cache";
            MACHINE_LEARNING_WORKERS = lib.mkForce "2";
          };
        };

        redis = {
          enable = true;
        };

        mediaLocation = "/media/hdd1/media/immich/";
        secretsFile = "${config.sops.secrets."immich/secrets".path}";
      };

      systemd.tmpfiles.rules = [
        "Z /media/hdd1/media/immich 0700 immich immich"
      ];

      # the api binds the netbird mesh address, which only exists once netbird is up
      systemd.services.immich-server = {
        after = [
          "netbird-wt0.service"
          "network-online.target"
        ];
        wants = [
          "netbird-wt0.service"
          "network-online.target"
        ];
      };

      systemd.services.immich-machine-learning.serviceConfig.BindReadOnlyPaths = [
        "/dev/null:/etc/ld-nix.so.preload"
      ];
    };
}
