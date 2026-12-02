{ lib, ... }:
{
  perSystem =
    {
      pkgs,
      ...
    }:
    let
      lock = builtins.fromJSON (builtins.readFile ../../flake.lock);
      root = lock.nodes.root.inputs;

      offenders = lib.filterAttrs (
        _name: ref:
        let
          node = lock.nodes.${ref};
        in
        (node.inputs or { }) ? nixpkgs && builtins.isString node.inputs.nixpkgs
      ) root;
      names = lib.concatStringsSep " " (builtins.attrNames offenders);
    in
    {
      checks.inputs-follow-nixpkgs = pkgs.runCommand "inputs-follow-nixpkgs" { inherit names; } ''
        if [ -n "$names" ]; then
          echo "inputs pinning their own nixpkgs: $names"
          echo "add a follows in flake.nix, or allowlist them in modules/checks/inputs.nix"
          exit 1
        fi
        touch $out
      '';
    };
}
