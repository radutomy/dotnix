_: {
  # Remote desktop over Tailscale: connect with Moonlight
  flake.modules.nixos.sunshine = {
    services.sunshine = {
      enable = true;
      capSysAdmin = true;
      settings.capture = "kms";
    };

    boot.kernelModules = [ "uhid" ];

    preservation.preserveAt."/persistent".users.radu.directories = [ ".config/sunshine" ];
  };
}
