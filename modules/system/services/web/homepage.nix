_: {
  flake.nixosModules.homepage =
    {
      config,
      ...
    }:
    {
      systemd.services.homepage-dashboard.environment.HOSTNAME = "127.0.0.1";

      services.homepage-dashboard = {
        enable = true;
        listenPort = 8085;
        allowedHosts = "dash.olympus.moe,localhost:8085,127.0.0.1:8085";

        environmentFiles = [
          "${config.sops.secrets."homepage/secrets".path}"
        ];

        settings = {
          title = "Olympus Network";
          description = "Dashboard for 'Olympus' HomeLab";
          theme = "dark";

          layout = {
            "Media" = {
              style = "row";
              columns = 4;
            };
          };

          headerStyle = "underlined";
        };

        widgets = [
          {
            resources = {
              cpu = true;
              disk = "/media/hdd1";
              memory = true;
            };
          }

          {
            search = {
              provider = "duckduckgo";
              target = "_blank";
            };
          }
        ];

        services = [
          {
            "Tools" = [
              {
                "ActualBudget" = {
                  description = "Self-Hosted budgeting service. | Requires SSO Access";
                  icon = "actual-budget.png";
                  href = "https://budget.olympus.moe";
                  ping = "http://localhost:5006";
                };
              }
            ];
          }

          {
            "Media" = [
              {
                "Jellyfin" = {
                  description = "Self-Hosted Streaming Service";
                  icon = "jellyfin.png";
                  href = "https://stream.puppygirls.net";
                  siteMonitor = "http://localhost:8096";
                };
              }

              {
                "Seerr" = {
                  description = "Movie and TV-Show request service.";
                  icon = "jellyfin.png";
                  href = "https://seerr.puppygirls.net";
                  siteMonitor = "http://localhost:5055";
                };
              }

              {
                "Immich" = {
                  description = "Self-Hosted Image Service | Requires SSO Access";
                  icon = "immich.png";
                  href = "https://immich.olympus.moe";
                  ping = "http://localhost:2283";
                };
              }

              {
                "Navidrome" = {
                  description = "Self-Hosted Music Streaming Service";
                  icon = "navidrome.png";
                  href = "https://music.puppygirls.net";
                  siteMonitor = "http://localhost:4533";
                };
              }

              {
                "Audio Bookshelf" = {
                  description = "Self-Hosted Audiobook Service";
                  icon = "audiobookshelf.png";
                  href = "https://audio.puppygirls.net";
                  siteMonitor = "http://localhost:8000";
                };
              }
            ];
          }

          {
            "Services" = [
              {
                "DNS" = {
                  description = "Self Hosted AdGuard DNS";
                  icon = "adguard-home.png";
                  ping = "http://localhost:854";
                  widget = {
                    type = "adguard";
                    url = "https://localhost:3003";
                    username = "foxtrot";
                    password = "$ADGUARD_PASS";
                  };
                };
              }

              {
                "Olympus CI" = {
                  description = "Self Hosted NixOS Garnix instance";
                  icon = "nixos.png";
                  href = "https://nixbot.olympus.moe";
                  siteMonitor = "http://localhost:8010";
                };
              }

              {
                "Nix Cache" = {
                  description = "Self Hosted NixOS binary cache";
                  icon = "nixos.png";
                  siteMonitor = "http://localhost:7989";
                };
              }

              {
                "Ntfy" = {
                  description = "Ntfy Notification Service";
                  icon = "ntfy.png";
                  ping = "http://localhost:1147";
                };
              }

              {
                "Mollysocket" = {
                  description = "Mollysocket Notification Daemon";
                  icon = "https://avatars.githubusercontent.com/u/58849401?s=60&v=4";
                  ping = "http://localhost:8020";
                };
              }

              {
                "RSSHub" = {
                  description = "RSS Hub Service";
                  icon = "rsshub.png";
                  siteMonitor = "http://localhost:1200";
                };
              }

              {
                "Llama-CPP" = {
                  description = "llama.cpp Instance";
                  icon = "https://avatars.githubusercontent.com/u/134263123?s=60&v=4";
                  ping = "http://localhost:5387";
                };
              }
            ];
          }

          {
            "Game Servers" = [
              {
                "Factorio" = {
                  description = "Factorio";
                  icon = "https://cdn2.steamgriddb.com/icon/6ca4e9af5ea662a095c3243dc591bf54/32/256x256.png";
                  href = "https://factory.puppygirls.net";
                  ping = "http://localhost:42702";
                };
              }

              {
                "Vanilla | Minecraft" = {
                  description = "forever.puppygirls.net";
                  icon = "minecraft.png";
                  widget = {
                    type = "minecraft";
                    url = "udp://localhost:25866";
                  };
                };
              }

              {
                "Create Above and Beyond | Minecraft" = {
                  description = "beyond.puppygirls.net";
                  icon = "https://media.forgecdn.net/avatars/thumbnails/450/731/64/64/637712078711696255.png";
                  widget = {
                    type = "minecraft";
                    url = "udp://localhost:26066";
                  };
                };
              }

              {
                "Star Technology | Minecraft" = {
                  description = "star.puppygirls.net";
                  icon = "https://media.forgecdn.net/avatars/thumbnails/1528/463/64/64/638992654541391725.png";
                  widget = {
                    type = "minecraft";
                    url = "udp://localhost:25766";
                  };
                };
              }
            ];
          }

          {
            "Admin Tools" = [
              {
                "qBittorrent" = {
                  description = "qBittorrent Instance | Requires SSO Access";
                  icon = "qbittorrent.png";
                  href = "https://qbit.olympus.moe";
                  ping = "http://localhost:8080";
                };
              }

              {
                "Home Assistant" = {
                  description = "Home Assistant | Requires SSO Access";
                  icon = "home-assistant.png";
                  href = "https://home.olympus.moe";
                  ping = "http://localhost:8123";
                };
              }

              {
                "Copyparty" = {
                  description = "Copyparty Instance | Requires mTLS cert";
                  icon = "copyparty.png";
                  href = "https://copy.olympus.moe";
                  ping = "http://localhost:3120";
                };
              }

              {
                "Radarr" = {
                  description = "Movie Fetching Service";
                  icon = "radarr.png";
                  href = "https://radarr.puppygirls.net";
                  siteMonitor = "http://localhost:5056";
                };
              }

              {
                "Sonarr" = {
                  description = "Show Fetching Service";
                  icon = "sonarr.png";
                  href = "https://sonarr.puppygirls.net";
                  siteMonitor = "http://localhost:5057";
                };
              }

              {
                "Prowlarr" = {
                  description = "Index Provider Service";
                  icon = "prowlarr.png";
                  href = "https://prowlarr.puppygirls.net";
                  siteMonitor = "http://localhost:5058";
                };
              }
            ];
          }
        ];
      };
    };
}
