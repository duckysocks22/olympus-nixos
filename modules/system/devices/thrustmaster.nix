_: {
  flake.nixosModules.thrustmaster = _: {
    boot.kernelModules = [
      "hid-tmff-new"
      "hid-tminit-new"
    ];
  };
}
