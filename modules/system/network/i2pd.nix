_: {
  flake.nixosModules.i2pd = _: {
    services.i2pd = {
      enable = true;

      proto = {
        sam.enable = true;
        socksProxy.enable = true;
        httpProxy.enable = true;
      };
    };
  };
}
