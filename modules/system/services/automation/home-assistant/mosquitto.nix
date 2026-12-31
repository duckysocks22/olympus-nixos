_: {
  flake.nixosModules.mosquitto =
    { config, ... }:
    {
      services.mosquitto = {
        enable = true;

        listeners = [
          {
            address = "127.0.0.1";

            users = {
              homeassistant = {
                passwordFile = config.sops.secrets."mqtt/homeassistant".path;
                acl = [ "readwrite #" ];
              };

              govee = {
                passwordFile = config.sops.secrets."mqtt/govee".path;
                acl = [
                  "readwrite govee2mqtt/#"
                  "readwrite homeassistant/#"
                ];
              };
            };
          }
        ];
      };
    };
}
