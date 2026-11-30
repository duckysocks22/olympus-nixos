{ inputs, ... }:
{
  flake.nixosModules.opensearch =
    {
      lib,
      ...
    }:
    {
      services.opensearch = {
        enable = true;
        settings."cluster.name" = "garnix";
        extraJavaOptions = [
          "-Xms1g"
          "-Xmx1g"
        ];
      };
    };
}
