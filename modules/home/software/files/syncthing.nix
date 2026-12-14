_: {
  flake.homeModules.syncthing =
    {
      config,
      osConfig,
      lib,
      pkgs,
      ...
    }:
    let
      address = {
        "circe-nixos" = "192.168.10.2";
        "dionysus-nixos" = "192.168.10.3";
        "ariadne-nixos" = "192.168.10.4";
        "athena-nixos" = "192.168.10.1";
      };

      ffxivIgnorePatterns = [
        "ffxivConfig/FFXIV.cfg"
        "ffxivConfig/FFXIV.cfg.old"
        "pluginConfigs/LightlessSync/tracelog"
        "!dalamudConfig.json"
        "!.stignore"
        "!accounts.json"
        "!secrets.json"
        "!cfgcopy"
        "!ffxivConfig"
        "!pluginConfigs"
        "!installedPlugins"
        "!dalamudConfig.json"
        "!dalamudUI.ini"
        "!launcherUI.ini"
        "!FFXIV_CHR004000174C7A37AE"
        "*"
      ];

      trayIcons = {
        "preferences-other" = [
          "actions"
          "apps"
          "categories"
        ];
        "folder-sync" = [
          "actions"
          "places"
        ];
        "text-x-generic" = [ "mimetypes" ];
        "help-about" = [ "actions" ];
        "window-close" = [ "actions" ];
        "network-connect" = [ "actions" ];
      };

      trayIconSizes = [
        "16x16"
        "22x22"
        "24x24"
      ];

      trayIconFiles = lib.listToAttrs (
        lib.concatLists (
          lib.mapAttrsToList (
            name: contexts:
            lib.concatLists (
              map (
                size:
                map (context: {
                  name = ".local/share/icons/hicolor/${size}/${context}/${name}.svg";
                  value.source = "${pkgs.papirus-icon-theme}/share/icons/Papirus/${size}/${context}/${name}.svg";
                }) contexts
              ) trayIconSizes
            )
          ) trayIcons
        )
      );
    in
    {
      home.file = {
        ".xlcore/.stignore" = {
          text = lib.concatStringsSep "\n" (ffxivIgnorePatterns ++ [ "" ]);
          force = true;
        };
      }
      // trayIconFiles;

      services.syncthing = {
        enable = true;
        overrideFolders = true;

        cert = config.sops.secrets."syncthing/${osConfig.networking.hostName}/cert".path;
        key = config.sops.secrets."syncthing/${osConfig.networking.hostName}/key".path;

        settings = {

          devices = {
            athena-nixos = {
              id = "JKIY2Y5-V62NP54-PUGNOIZ-N3VQ4QY-7LJ4T4T-WEQWEDX-B7RIP74-J24IGQM";
            };

            circe-nixos = {
              id = "ECLW26H-2JWNNZX-YUWT42U-CYNARNX-SJRMMXA-XA2I7KD-ATCMTX2-4JXJNAP";
            };

            dionysus-nixos = {
              id = "AQSHDSY-3I6HO7B-XJTWCSU-5MBSCSL-AU4BWKN-PQUDFE2-YVBZT6R-25G7RAI";
            };

            ariadne-nixos = {
              id = "Z6NPUDI-PZ46LWD-6WJ2AN4-TFTS3ST-VSR4TBS-JSU73RB-MYOPXP7-2ISDWAR";
            };

            nyx-nixos = {
              id = "T5XG4ZF-FYS5II7-JJH5274-CZF2CDG-QDDTASR-FZH7FCO-TQA6UV2-KDFTYQB";
            };
          };

          folders = {
            "FFXIV" = {
              id = "FFXIV";
              path = "${config.home.homeDirectory}/.xlcore";

              devices = [
                "circe-nixos"
                "nyx-nixos"
                "dionysus-nixos"
                "athena-nixos"
                "ariadne-nixos"
              ];

              versioning = {
                type = "simple";
                params.keep = "10";
              };

              rescanIntervalS = 60;
              ignorePatterns = ffxivIgnorePatterns;
            };
          };
        };

        guiAddress = "${address.${osConfig.networking.hostName}}:8384";

        guiCredentials = {
          username = "foxtrot";
          passwordFile = "${config.sops.secrets."syncthing/pass".path}";
        };
      };

      systemd.user.services.syncthing.Unit = {
        After = [ "sops-nix.service" ];
        Wants = [ "sops-nix.service" ];
      };

      # syncthingtray

      home.packages = [ pkgs.syncthingtray-minimal ];

      systemd.user.services.syncthingtray = {
        Unit = {
          Description = "Syncthing Tray";
          PartOf = [ "graphical-session.target" ];
          After = [
            "graphical-session.target"
            "dms.service"
            "syncthing.service"
          ];
          Wants = [ "syncthing.service" ];
        };

        Service = {
          ExecStart = "${pkgs.syncthingtray-minimal}/bin/syncthingtray -g --wait --single-instance";
          Environment = [ "QT_QPA_PLATFORM=wayland QT_QPA_PLATFORMTHEME=qt6ct icon_theme=Papirus-Dark" ];
          Restart = "on-failure";
          RestartSec = 5;
        };

        Install.WantedBy = [ "graphical-session.target" ];
      };
    };
}
