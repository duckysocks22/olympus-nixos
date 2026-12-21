_: {
  flake.homeModules.nixcord =
    {
      inputs,
      config,
      pkgs,
      pkgs-unstable,
      ...
    }:
    {
      imports = [ inputs.nixcord.homeModules.nixcord ];

      home.packages = [
        (
          let
            phoenix = config.programs.nixcord.finalPackage.phoenix;
            phoenix-no-harden = config.lib.functions.wrapNoHardened phoenix "discord-phoenix" { };
            discordWrapper = pkgs.writeShellScript "discord-phoenix" ''
              exec /run/wrappers/bin/mullvad-exclude \
                ${phoenix-no-harden}/bin/discord-phoenix \
                "$@"
            '';
          in
          pkgs.symlinkJoin {
            name = "discord-phoenix-mullvad-excluded";
            paths = [ phoenix-no-harden ];
            postBuild = ''
              rm -f "$out/bin/discord-phoenix"
              ln -s ${discordWrapper} "$out/bin/discord-phoenix"
            '';
          }
        )
      ];

      # DMS's matugen writes the generated theme straight into Sunbird's themes
      # folder; Sunbird rejects symlinks resolving outside it.
      xdg.configFile."matugen/config.toml" = {
        force = true;
        text = ''
          [templates.sunbird]
          input_path = '${config.programs.dank-material-shell.package}/share/quickshell/dms/matugen/templates/vesktop.css'
          output_path = '${config.programs.nixcord.discord.phoenix.sunbird.configDir}/themes/dank-discord.theme.css'
        '';
      };

      programs.nixcord = {
        enable = true;

        discord.phoenix = {
          enable = true;
          installPackage = false;
          clientMod = "sunbird";

          /*
            -12/21/26-
            Sunbird is requiring a newer version of Rust and GLIBC to build and run
            then what is in nixpkgs-stable. The following overrides it to be the unstable package.
          */
          package = pkgs-unstable.callPackage "${inputs.nixcord}/pkgs/discord/phoenix" { };
          sunbird.package = pkgs-unstable.callPackage "${inputs.nixcord}/pkgs/sunbird" { };
        };

        config = {
          autoUpdate = true;
          autoUpdateNotification = true;
          useQuickCss = true;
          frameless = true;

          plugins.sunbird = {
            call-timer.enable = true;
            clear-urls.enable = true;
            dearrow.enable = true;
            favorite-anything.enable = true;
            game-activity-toggle.enable = true;
            gif-paste.enable = true;
            member-count.enable = true;
            no-accidental-calls.enable = true;
            no-ads.enable = true;
            no-blocked-messages.enable = true;
            no-f1.enable = true;
            no-telemetry.enable = true;
            send-timestamps.enable = true;
            valid-user.enable = true;

            anonymise-file-names = {
              enable = true;
              method = "timestamp";
              prefix = "upload";
            };

            blur-nsfw = {
              enable = true;
              blurGifs = true;
              blurImages = true;
              blurVideos = true;
            };

            desktop-themes = {
              enable = true;
              theme = "file:dank-discord.theme.css";
            };

            double-click-voice-channel = {
              enable = true;
              showHint = true;
            };

            fakenitro = {
              enable = true;
              emojiSize = "48";
              enableApperanceBypass = true;
              enableStreamQualityBypass = true;
              renderFakeEmojis = true;
              renderFakeGifs = true;
              renderFakeStickers = true;
              renderOwnMessages = true;
              stickerSize = "160";
              useHyperLinks = true;
            };

            fix-embeds = {
              enable = true;
              twitterDomain = "custom";
            };

            new-guild-settings = {
              enable = true;

              # Automatically set following to muted
              events = true;
              everyone = true;
              guild = true;
              highlights = true;
              role = true;
            };

            platform-indicators = {
              enable = true;
              ignoreBots = true;
              memberList = true;
              messageHeaders = false;
              profileBadges = true;
              showSelf = true;
            };

            questify = {
              enable = true;
              hide = "all";
              notify = false;
            };
          };
        };

        quickCss = "
          @import url('https://abbie.github.io/discord-css/import.css');
          @import url(https://codeberg.org/ridge/Discord-Adblock/raw/branch/main/discord-adblock.css);

          .theme-dark {
              --main-color hsl(20,7%,9%) - hsl (0,0%,98%
          }
        ";
      };
    };
}
