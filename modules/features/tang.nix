# Disks that unlock at boot from a Tang server on the local network. Away from it, boot asks for the passphrase
let
  # Keys in secrets/<host>.tang-{sig,exc}.age
  servers = {
    nas = {
      interface = "enp7s0";
      allow = "192.168.0.0/24";
    };
    nixpi-qs = {
      interface = "radio-bridge";
      allow = "192.168.19.0/24";
    };
  };

  # Unlock with secrets/<host>.cryptroot.jwe. curl waits up to 15s for the server, then boot asks for the passphrase
  clients = {
    # TODO: (added 2026-11) the fixed address and curl retry are for the Sky hub, which blocks a port for 4-8s after link up.
    # With a new router or a dumb switch, try plain DHCP
    nixpc = {
      driver = "r8169";
      mac = "04:7c:16:80:b7:17";
      address = "192.168.0.3";
      server = "192.168.0.2";
    };
    # USB adapter on the desk switch
    nixqs = {
      driver = "r8152";
      mac = "4c:c5:d9:93:62:69";
      address = "192.168.19.4";
      server = "192.168.19.1";
    };
  };
in
{
  flake.modules.nixos.tang =
    { config, lib, ... }:
    let
      host = config.networking.hostName;
      server = servers.${host};
    in
    {
      age.secrets = {
        tang-sig.file = ../../secrets/${host}.tang-sig.age;
        tang-exc.file = ../../secrets/${host}.tang-exc.age;
      };
      services.tang = {
        enable = true;
        ipAddressAllow = [ server.allow ];
      };
      systemd.services."tangd@".serviceConfig = {
        LoadCredential = [
          "sig.jwk:${config.age.secrets.tang-sig.path}"
          "exc.jwk:${config.age.secrets.tang-exc.path}"
        ];
        ExecStart = lib.mkForce "${config.services.tang.package}/libexec/tangd %d";
      };
      networking.firewall.interfaces.${server.interface}.allowedTCPPorts = [ 7654 ];
    };

  flake.modules.nixos.tang-unlock =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      host = config.networking.hostName;
      client = clients.${host};
    in
    {
      boot.initrd = {
        availableKernelModules = [ client.driver ];
        systemd.network = {
          enable = true;
          wait-online.enable = false;
          networks."10-tang" = {
            matchConfig.MACAddress = client.mac;
            address = [ "${client.address}/24" ];
          };
        };
        systemd.services.cryptsetup-clevis-cryptroot.serviceConfig.ExecStartPre =
          "${lib.getExe pkgs.curl} -so /dev/null --retry 100 --retry-delay 0.2 --retry-all-errors --retry-max-time 15 --connect-timeout 0.3 http://${client.server}:7654/adv";
        clevis = {
          enable = true;
          devices.cryptroot.secretFile = "${../../secrets/${host}.cryptroot.jwe}";
        };
      };

      # Drop the boot address before NetworkManager starts, so it gets a clean port
      systemd.services.tang-unlock-cleanup = {
        before = [ "NetworkManager.service" ];
        wantedBy = [ "NetworkManager.service" ];
        serviceConfig.Type = "oneshot";
        script = "${lib.getExe' pkgs.iproute2 "ip"} address flush to ${client.address}/32";
      };
    };
}
