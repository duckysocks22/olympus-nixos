_: {
  flake.nixosModules.limine = _: {
    boot.loader.efi.canTouchEfiVariables = false;

    boot.loader.limine = {
      enable = true;
      secureBoot.enable = false;
      efiInstallAsRemovable = true;
    };
  };
}
