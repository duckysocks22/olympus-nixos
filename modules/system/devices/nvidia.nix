_: {
  flake.nixosModules.nvidia =
    {
      config,
      pkgs,
      ...
    }:
    {
      hardware = {
        graphics = {
          enable = true;
          extraPackages = with pkgs; [
            nvidia-vaapi-driver
            libva-vdpau-driver
            libvdpau-va-gl
            libva-utils
          ];
        };

        nvidia = {
          open = true;
          modesetting.enable = true;
          package = config.boot.kernelPackages.nvidiaPackages.bleeding_edge;
        };
      };

      services.xserver.videoDrivers = [ "nvidia" ];
    };
}
