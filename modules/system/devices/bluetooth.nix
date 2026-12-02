_: {
  flake.nixosModules.bluetooth = _: {
    hardware.bluetooth = {
      enable = true;
      settings = {
        General = {
          FastConnectable = true;
        };

        Policy = {
          AutoEnable = false;
        };
      };
    };
  };
}
