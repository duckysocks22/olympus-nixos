{ inputs, ... }:
{
  flake.homeModules.development =
    {
      inputs,
      ...
    }:
    {
      imports = [
        inputs.self.homeModules.unity
        /*
          Current nixpkgs-unstable release of 'rider' has a known vulnerability as of 11/30/26
          inputs.self.homeModules.rider
        */
      ];
    };
}
