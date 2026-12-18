_: {
  flake.nixosModules.mouseModifiers =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      # app_id glob patterns matched against niri's focused window
      targets = [ "ffxiv_dx11.exe" ];

      watcher = pkgs.writeShellApplication {
        name = "mouse-modifiers-watch";
        runtimeInputs = [
          pkgs.niri
          pkgs.jq
          pkgs.evsieve
          pkgs.coreutils
          pkgs.findutils
        ];
        text = ''
          set -uo pipefail
          shopt -s nullglob

          targets=( ${lib.concatMapStringsSep " " lib.escapeShellArg targets} )

          until [[ -n "''${NIRI_SOCKET:-}" ]]; do
            sock="$(find "/run/user/$(id -u)" -maxdepth 1 -name 'niri.*.sock' -printf '%T@ %p\n' 2>/dev/null | sort -rn | head -n1 | cut -d' ' -f2-)"
            if [[ -n "$sock" ]]; then
              export NIRI_SOCKET="$sock"
            else
              sleep 1
            fi
          done

          evsieve_pid=""
          active=0

          start_evsieve() {
            local mice
            mice=(/dev/input/by-id/*-event-mouse)
            (( ''${#mice[@]} )) || return 1
            evsieve --input "''${mice[@]}" grab persist=reopen \
              --map btn:side key:leftshift \
              --map btn:extra key:leftctrl \
              --output name=evsieve-mouse &
            evsieve_pid=$!
          }

          stop_evsieve() {
            if [[ -n "$evsieve_pid" ]]; then
              kill "$evsieve_pid" 2>/dev/null || true
              wait "$evsieve_pid" 2>/dev/null || true
              evsieve_pid=""
            fi
          }
          trap stop_evsieve EXIT

          is_target() {
            local app_id="$1" t
            for t in "''${targets[@]}"; do
              # shellcheck disable=SC2053
              [[ "$app_id" == $t ]] && return 0
            done
            return 1
          }

          apply_focus() {
            local app_id
            app_id="$(niri msg --json focused-window 2>/dev/null | jq -r '.app_id // empty')" || true
            if is_target "$app_id"; then
              active=1
              [[ -n "$evsieve_pid" ]] || start_evsieve || true
            else
              if (( active )); then
                stop_evsieve
                active=0
              fi
            fi
          }

          apply_focus
          while IFS= read -r line; do
            [[ "$line" == *'"WindowFocusChanged"'* ]] && apply_focus
          done < <(niri msg --json event-stream)
        '';
      };
    in
    {
      services.udev.extraRules = ''
        KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"
      '';

      systemd.services.mouse-modifiers = lib.mkIf (config.users.users ? foxtrot) {
        description = "Bind mouse side buttons to Ctrl/Shift while a whitelisted app is focused";
        after = [ "systemd-udevd.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          User = "foxtrot";
          SupplementaryGroups = [ "input" ];
          Restart = "always";
          RestartSec = "2";
          ExecStart = "${watcher}/bin/mouse-modifiers-watch";
        };
      };
    };
}
