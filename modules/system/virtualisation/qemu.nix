_: {
  flake.nixosModules.qemu =
    {
      pkgs,
      lib,
      ...
    }:
    {
      programs.virt-manager.enable = true;

      users.groups.libvirtd.members = [
        "foxtrot"
        "server"
      ];

      virtualisation = {
        libvirtd.enable = true;
        spiceUSBRedirection.enable = true;
      };

      environment.systemPackages = with pkgs; [
        guestfs-tools
        virtiofsd
        wl-clipboard
      ];

      systemd.services.libvirtd.wantedBy = lib.mkForce [ ];

      # Following option is set due to 'CVE-2026-149223' in package 'cloud-hypervisor-53.1'.
      # Fixed version is not yet in nixpkgs as of 12/21/26
      systemd.services.virtchd.path = lib.mkForce [ ];
    };
}
