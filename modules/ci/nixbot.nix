{ self, lib, ... }:
let
  systems = [ "x86_64-linux" ];

  mkCi =
    system:
    let
      packages = lib.removeAttrs self.packages.${system} [ "vm-test" ];
    in
    (lib.mapAttrs' (n: p: lib.nameValuePair "package-${n}" p) packages)
    // (lib.mapAttrs' (n: s: lib.nameValuePair "devshell-${n}" s) self.devShells.${system})
    // (lib.mapAttrs' (n: c: lib.nameValuePair "check-${n}" c) self.checks.${system})
    // (lib.mapAttrs' (
      n: c: lib.nameValuePair "nixos-${n}" c.config.system.build.toplevel
    ) self.nixosConfigurations);
in
{
  flake.ci = lib.genAttrs systems mkCi;
}
