_: {
  flake.homeModules.serverSops =
    {
      inputs,
      config,
      pkgs,
      ...
    }:
    let
      commonFile = "${pkgs.secrets}/share/secrets/common.yaml";
    in
    {
      imports = [ inputs.sops-nix.homeModules.sops ];

      sops.defaultSopsFile = "${pkgs.secrets}/share/secrets/homeSecrets.yaml";
      sops.defaultSopsFormat = "yaml";

      sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

      sops.secrets."atuin/key" = { };

      sops.secrets."fireworks/account-id" = { };
      sops.secrets."fireworks/api-key" = { };

      sops.secrets."aiApiKey/openrouter/apiKey" = {
        sopsFile = commonFile;
      };

      sops.secrets."aiApiKey/fireworks/apiKey" = {
        sopsFile = commonFile;
      };

      sops.secrets."aiApiKey/opencode-go/apiKey" = {
        sopsFile = commonFile;
      };
    };
}
