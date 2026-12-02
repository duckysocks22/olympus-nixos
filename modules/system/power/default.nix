_: {
  flake.nixosModules.power = _: {
    services = {
      tuned.enable = true;
      upower.enable = true;
    };
  };
}
