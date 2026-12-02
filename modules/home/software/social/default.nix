_: {
  flake.homeModules.social =
    {
      pkgs,
      ...
    }:
    {
      home.packages = with pkgs; [
        signal-desktop
        tutanota-desktop
      ];
    };
}
