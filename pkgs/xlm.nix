{ inputs, ... }:

{
  perSystem =
    {
      system,
      ...
    }:
    {
      packages.xlm =
        let
          unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
          sdl2Prelaunch = unstable.writeText "00-sdl2.sh" ''
            export LD_LIBRARY_PATH=${
              unstable.lib.makeLibraryPath [ unstable.sdl2-compat ]
            }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
          '';
        in
        unstable.stdenvNoCC.mkDerivation (finalAttrs: {
          pname = "xlm";
          version = "0.4.0";

          src = unstable.fetchurl {
            url = "https://github.com/Blooym/xlm/releases/download/v${finalAttrs.version}/xlm-x86_64-unknown-linux-gnu";
            hash = "sha256-uDn2M7WuTOplNG5RoNidXCz26T4/wfRt510+MIFihpE=";
          };

          passthru.updateScript = unstable.nix-update-script {
            extraArgs = [ "--flake" ];
          };

          nativeBuildInputs = [ unstable.patchelf ];

          dontUnpack = true;
          dontConfigure = true;
          dontBuild = true;

          outputs = [
            "out"
            "steamcompattool"
          ];

          installPhase = ''
            runHook preInstall

            echo "${finalAttrs.pname} should not be installed into environments. Please use programs.steam.extraCompatPackages instead." > $out

            install -m755 $src xlm
            patchelf --set-interpreter "${unstable.stdenv.cc.bintools.dynamicLinker}" \
              --set-rpath "${
                unstable.lib.makeLibraryPath [
                  unstable.glibc
                  unstable.stdenv.cc.cc.lib
                ]
              }" xlm

            mkdir compat
            ./xlm install-steam-tool --xlm-updater-disable \
              --extra-launch-args="--xlm-updater-disable --run-as-steam-compat-tool=true --use-fallback-secret-provider" \
              --steam-compat-path "$PWD/compat"

            mkdir -p $steamcompattool
            mv compat/XLM/* $steamcompattool/

            substituteInPlace "$steamcompattool/xlm.sh" \
              --replace-fail '$tooldir/xlcore' '$HOME/.local/share/xlcore'

            mkdir -p $steamcompattool/prelaunch.d
            install -m644 ${sdl2Prelaunch} $steamcompattool/prelaunch.d/00-sdl2.sh

            runHook postInstall
          '';

          meta = {
            description = ''
              XIVLauncher compatibility tool for Steam (XLCore [XLM]).

              (This is intended for use in the `programs.steam.extraCompatPackages` option only.)
            '';
            homepage = "https://github.com/Blooym/xlm";
            platforms = [ "x86_64-linux" ];
            sourceProvenance = [ unstable.lib.sourceTypes.binaryNativeCode ];
          };
        });
    };
}
