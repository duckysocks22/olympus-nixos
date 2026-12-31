_: {
  flake.nixosModules.qbittorrent =
    {
      util,
      pkgs,
      lib,
      ...
    }:
    {
      systemd.services.qbittorrent = util.functions.mkSimpleService {
        description = "Headless qBittorrent";
        ExecStart = lib.getExe pkgs.qbittorrent-nox;
        user = "qbittorrent";

        serviceConfig = {
          StateDirectory = "qbittorrent";
          StateDirectoryMode = "0750";
          WorkingDirectory = "/var/lib/qbittorrent";
          Environment = [
            "HOME=/var/lib/qbittorrent"
            "XDG_CONFIG_HOME=/var/lib/qbittorrent/.config"
            "XDG_DATA_HOME=/var/lib/qbittorrent/.data"
          ];
          ExecStartPre = pkgs.writeShellScript "qbittorrent-webui-bind" ''
            set -eu
            mkdir -p "$XDG_CONFIG_HOME/qBittorrent"
            ${pkgs.python3}/bin/python3 - "$XDG_CONFIG_HOME/qBittorrent/qBittorrent.conf" <<'PY'
            import pathlib
            import sys

            path = pathlib.Path(sys.argv[1])
            lines = path.read_text().splitlines() if path.exists() else []
            out = []
            in_prefs = False
            written = False

            for line in lines:
                if line.strip() == "[Preferences]":
                    in_prefs = True
                    out.append(line)
                    continue
                if in_prefs and line.startswith("WebUI\\Address="):
                    if not written:
                        out.append("WebUI\\Address=127.0.0.1")
                        written = True
                    continue
                if in_prefs and line.startswith("["):
                    if not written:
                        out.append("WebUI\\Address=127.0.0.1")
                        written = True
                    in_prefs = False
                out.append(line)

            if not written:
                if "[Preferences]" not in [l.strip() for l in out]:
                    out.append("[Preferences]")
                idx = max(i for i, l in enumerate(out) if l.strip() == "[Preferences]")
                out.insert(idx + 1, "WebUI\\Address=127.0.0.1")

            path.write_text("\n".join(out) + "\n")
            PY
          '';
        };
      };

      users.users.qbittorrent = {
        isSystemUser = true;
        group = "torrent";
        extraGroups = [ "users" ];
        home = "/var/lib/qbittorrent";
      };

      users.groups.torrent = { };
    };
}
