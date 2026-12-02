{ inputs, ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      g = inputs.garnix.packages.x86_64-linux;

      garnixHaskell = g.backend_garnixHaskellPackage.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ../patches/garnix-allowed-login.patch ];
      });

      runtimeDeps = [
        pkgs.util-linux
        pkgs.git
        pkgs.nix
        pkgs.nix-eval-jobs
        pkgs.openssh
        pkgs.coreutils
        pkgs.bubblewrap
        pkgs.nettools
        inputs.garnix.inputs.comment.packages.x86_64-linux.default
        pkgs.bzip2
        pkgs.age
        pkgs.xz
        pkgs.rsync
      ];
    in
    {
      packages.garnix-server =
        pkgs.runCommand "garnix-server" { nativeBuildInputs = [ pkgs.makeWrapper ]; }
          ''
            mkdir -p $out/bin
            cp ${garnixHaskell}/bin/server $out/bin
            wrapProgram "$out/bin/server" \
              --set EMPTY_DIR ${inputs.garnix}/nix/data/emptyDir \
              --prefix PATH : ${pkgs.lib.makeBinPath runtimeDeps}
          '';

      checks.garnix-patch-applies =
        pkgs.runCommand "garnix-patch-applies" { nativeBuildInputs = [ pkgs.patch ]; }
          ''
            cp -r ${inputs.garnix}/backend ./b
            chmod -R u+w b
            cd b
            patch -p1 --dry-run -F0 < ${../patches/garnix-allowed-login.patch}
            touch $out
          '';
    };
}
