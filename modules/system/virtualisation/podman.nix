{ inputs, ... }:
{
  flake.nixosModules.podman = _: {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      dockerSocket.enable = true;
      defaultNetwork.settings.dns_enabled = true;
    };

    environment.systemPackages = [
      inputs.compose2nix.packages.x86_64-linux.default
    ];

    users.groups.podman.members = [
      "foxtrot"
      "server"
    ];
  };
}
