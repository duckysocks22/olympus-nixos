_: {
  perSystem =
    { pkgs, ... }:
    {
      packages.secrets = pkgs.stdenv.mkDerivation (_finalAttrs: {
        pname = "secrets";
        version = "1.0";
        src = ../secrets;

        dontConfigure = true;
        dontBuild = true;

        installPhase = ''
          runHook preInstall
          mkdir -p $out/share/secrets
          cp -r ./* $out/share/secrets
          runHook postInstall
        '';
      });
    };
}
