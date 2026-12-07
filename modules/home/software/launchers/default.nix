_: {
  flake.homeModules.launchers =
    {
      config,
      pkgs,
      pkgs-unstable,
      lib,
      ...
    }:
    let
      gamemoderun = pkgs.writeShellScriptBin "gamemoderun" ''
        exec env \
          ${pkgs.gamemode}/bin/gamemoderun "$@"
      '';
    in
    {
      home.packages =
        with pkgs;
        [
          gamemoderun
          prismlauncher
          r2modman
          xivlauncher
          nexus-launcher
          (olympus.override { finderHints = [ "~/.local/share/Steam/steamapps/common/Celeste" ]; })
          (config.lib.functions.wrapNoHardened heroic "heroic" {
            execPrefix = [ "${gamemoderun}/bin/gamemoderun" ];
          })
          (config.lib.functions.wrapNoHardened vacuum-tube "VacuumTube" {
            execPrefix = [ "${gamemoderun}/bin/gamemoderun" ];
          })
        ]
        ++ (
          with pkgs-unstable;
          [
            (config.lib.functions.wrapNoHardened greenlight-stream "greenlight-stream" {
              execPrefix = [ "${gamemoderun}/bin/gamemoderun" ];
            })
          ]
          ++ lib.optionals (config.home.username != "deck") [ deadlock-mod-manager ]
        );

      programs.mangohud = {
        enable = true;
        enableSessionWide = false;

        settings.preset = 2;
      };

      home.activation.ffxivWinebusSdl = config.lib.dag.entryAfter [ "writeBoundary" ] ''
        reg="${config.home.homeDirectory}/.xlcore/wineprefix/system.reg"
        if [ -f "$reg" ] && ${pkgs.gnugrep}/bin/grep -q '"Enable SDL"=' "$reg"; then
          if ${pkgs.procps}/bin/pgrep -x wineserver > /dev/null; then
            echo "ffxivWinebusSdl: wineserver running, not touching $reg"
          else
            ${pkgs.gnused}/bin/sed -i '/"Enable SDL"=/d' "$reg"
            echo "ffxivWinebusSdl: removed Enable SDL from $reg"
          fi
        fi
      '';
    };
}
