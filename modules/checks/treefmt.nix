_: {
  perSystem = _: {
    treefmt = {
      projectRootFile = "flake.nix";
      programs.nixfmt.enable = true;
      programs.nixfmt.priority = 3;
      programs.deadnix.enable = true;
      programs.deadnix.priority = 1;
      programs.statix.enable = true;
      programs.statix.priority = 2;
      programs.shellcheck.enable = true;
      programs.taplo.enable = true;
      programs.taplo.priority = 4;
      programs.yamlfmt.enable = true;
      programs.yamlfmt.includes = [
        ".forgejo/workflows/flake-update.yaml"
        ".forgejo/workflows/package-update.yaml"
      ];
      settings.formatter.shellcheck.includes = [ ".githooks/*" ];
      settings.on-unmatched = "warn";
      flakeFormatter = true;
      flakeCheck = true;

      settings.excludes = [
        "assets/allowlist.txt"
        "assets/ascii.txt"
        "assets/finance-summary/**"
        "assets/pi/**"
        "assets/pfp/**"
        "assets/wallpapers/**"
        "assets/puppygirls-web/**"
        "assets/minecraft/**"
        "secrets/*"
        "secrets/**"
        ".sops.yaml"
        "README.md"
      ];
    };
  };
}
