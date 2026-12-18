{ self, ... }:
{
  flake.overlays.olympus =
    final: _prev:
    let
      system = final.stdenv.hostPlatform.system;
    in
    {
      inherit (self.packages.${system})
        assets
        secrets
        decky-lsfg-vk
        decky-helixsrmanager
        futo-notes
        greenlight
        moondeckbuddy
        otter-launcher
        pi-agent-modes
        proton-em
        puppygirls
        redis-libc-malloc
        steamos-plymouth
        vm-test
        xlm
        nexus-launcher
        ;
    };
}
