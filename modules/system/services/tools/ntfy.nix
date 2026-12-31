_: {
  flake.nixosModules.ntfy = _: {
    services.ntfy-sh = {
      enable = true;
      settings = {
        base-url = "https://ntfy.olympus.moe";
        listen-http = "127.0.0.1:1147";
        auth-default-access = "deny-all";
      };
    };
  };
}
