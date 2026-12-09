{ self, inputs, ... }:
let
  hostnames = [
    "nixpi"
    "nixpi-1"
    "nixpi-2"
    "nixpi-qs"
  ];
in
{
  flake.nixosConfigurations = inputs.nixpkgs.lib.genAttrs hostnames (
    name:
    inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.modules.nixos.base
        self.modules.nixos.sshd
        self.modules.nixos.nixpi-config
        {
          networking.hostName = name;
          home-manager.users.root.imports = [ self.modules.homeManager.base ];
        }
      ]
      # nixpi-qs is a rpi5
      ++ inputs.nixpkgs.lib.optionals (name == "nixpi-qs") [
        self.modules.nixos.radio-tailscale-pi
        self.modules.nixos.atakserver
        self.modules.nixos.tang
        inputs.agenix.nixosModules.default
        # nixpi-image writes this key when flashing
        { age.identityPaths = [ "/var/lib/agenix/nixpi-qs.agekey" ]; }
        # TODO: Once the generic SD image supports RP1 PWM fan control, restore the host setup from 004af38
        # Use the generic kernel from nixpi-config, keep radio-tailscale-pi and atakserver,
        # and remove the raspberry-pi-5 import and the three overrides below
        inputs.nixos-hardware.nixosModules.raspberry-pi-5
        {
          hardware.enableAllHardware = inputs.nixpkgs.lib.mkForce false;
          hardware.raspberry-pi.firmware.uboot.enable = true;
          boot.initrd.systemd.tpm2.enable = false;
        }
      ];
    }
  );
}
