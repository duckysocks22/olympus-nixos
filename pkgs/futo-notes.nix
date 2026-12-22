{ inputs, ... }:
{
  perSystem =
    {
      system,
      lib,
      ...
    }:
    {
      packages.futo-notes =
        let
          pkgs = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfreePredicate = p: lib.getName p == "futo-notes";
          };

          rustupShim = pkgs.writeShellScriptBin "rustup" ''
            if [ "$1" = target ] && [ "$2" = list ] && [ "$3" = --installed ]; then
              echo wasm32-unknown-unknown
              exit 0
            fi
            echo "unexpected rustup call: $*" >&2
            exit 1
          '';
        in
        pkgs.rustPlatform.buildRustPackage (finalAttrs: {
          pname = "futo-notes";
          version = "2.0.8-1";
          src = pkgs.fetchFromGitHub {
            owner = "futo-org";
            repo = "futo-notes";
            tag = "v${finalAttrs.version}";
            hash = "sha256-TbVOPuQt4+pedhXzBIWDwQgR5IWUvOT9qVd5D4towZo=";
          };

          cargoHash = "sha256-c5WAO468QaRhwRqRFCbY5OMkOdMk5FaNy3AHUm+P4K8=";

          passthru.updateScript = pkgs.nix-update-script {
            extraArgs = [ "--flake" ];
          };

          nativeBuildInputs = with pkgs; [
            cargo-tauri.hook
            pkg-config
            nodejs_22
            pnpm_10
            pnpmConfigHook
            wrapGAppsHook3
            wasm-bindgen-cli
            rustupShim
            lld
          ];

          env.WASM_BINDGEN = "${pkgs.wasm-bindgen-cli}/bin/wasm-bindgen";

          buildInputs = with pkgs; [
            gtk3
            webkitgtk_4_1
            librsvg
            libayatana-appindicator
            openssl
          ];

          pnpmDeps = pkgs.fetchPnpmDeps {
            inherit (finalAttrs) pname version src;
            pnpm = pkgs.pnpm_10;
            fetcherVersion = 3;
            hash = "sha256-MCsW+TL6dg0xC8GRkQK9+I4+dkfX+Lh0frGJNcWejMc=";
          };

          buildAndTestSubdir = "apps/tauri";
          tauriBundleType = "deb";
          doCheck = false;

          meta = {
            description = "FUTO Open-source Notes App";
            mainProgram = "futo-notes-tauri";
            homepage = "https://notes.futo.tech/";
            platforms = [ "x86_64-linux" ];
            license = lib.licenses.sfl;
          };
        });

      packages.futo-notes-server =
        let
          pkgs = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfreePredicate = p: lib.getName p == "futo-notes-server";
          };
        in
        pkgs.buildGo127Module (finalAttrs: {
          pname = "futo-notes-server";
          version = "0.8.1";
          src = pkgs.fetchFromGitHub {
            owner = "futo-org";
            repo = "futo-notes-server";
            tag = "v${finalAttrs.version}";
            hash = "sha256-lQNbJPFXF9a6hs2ngLDFCvuY/NiLCy5oMfKf9Hu98xA=";
          };

          vendorHash = "sha256-xIQ9MLzlxQ5CeLoUfAK79clh0VO4sIx/BQGH3pHybvc=";

          passthru.updateScript = pkgs.nix-update-script {
            extraArgs = [ "--flake" ];
          };

          ldflags = [
            "-s"
            "-w"
            "-X"
            "main.serverVersion=${finalAttrs.version}"
          ];

          meta = {
            description = "Server backend for FUTO Notes livesync";
            mainProgram = "server";
            homepage = "https://notes.futo.tech/";
            platforms = [ "x86_64-linux" ];
            license = lib.licenses.sfl;
          };
        });
    };
}
