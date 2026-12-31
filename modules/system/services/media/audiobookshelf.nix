_: {
  flake.nixosModules.audiobookshelf =
    {
      pkgs-unstable,
      ...
    }:
    {
      services.audiobookshelf = {
        enable = true;
        package = pkgs-unstable.audiobookshelf;
        openFirewall = false;
        user = "server";
        host = "0.0.0.0";
      };
    };
}
