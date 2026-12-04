_: {
  flake.homeModules.foxtrotSops =
    {
      inputs,
      config,
      osConfig,
      pkgs,
      ...
    }:
    let
      hostName = osConfig.networking.hostName;
      commonFile = "${pkgs.secrets}/share/secrets/common.yaml";
    in
    {
      imports = [ inputs.sops-nix.homeModules.sops ];

      sops.defaultSopsFile = "${pkgs.secrets}/share/secrets/homeSecrets.yaml";
      sops.defaultSopsFormat = "yaml";

      sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

      sops.secrets."atuin/key" = { };
      sops.secrets."syncthing/pass" = { };

      sops.secrets."fireworks/account-id" = { };
      sops.secrets."fireworks/api-key" = { };

      sops.secrets."syncthing/${hostName}/cert".sopsFile =
        "${pkgs.secrets}/share/secrets/${hostName}.yaml";
      sops.secrets."syncthing/${hostName}/key".sopsFile =
        "${pkgs.secrets}/share/secrets/${hostName}.yaml";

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
