# Book Pro 14 (2026), Intel 358H, 32 GiB RAM
_: {
  flake.modules.nixos.nixmi-hardware = { pkgs, ... }: {
    boot = {
      initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "thunderbolt"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      kernelModules = [ "kvm-intel" ];
      # TODO: (added 2026-10) boot without xe.enable_psr=0 and check the display for flicker or freezes; if it's fine, delete this line.
      # The upstream PSR2 quirk matches b081, not the 358H's B390 (b080).
      kernelParams = [ "xe.enable_psr=0" ];
    };

    hardware = {
      cpu.intel.updateMicrocode = true;
      bluetooth.enable = true;
      firmware = [ pkgs.sof-firmware ];
      graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          vpl-gpu-rt
        ];
      };
    };

    services = {
      # Hide wired headphone and display audio outputs, and shorten the speaker label
      pipewire.wireplumber.extraConfig."51-audio-devices"."monitor.alsa.rules" = [
        {
          matches = [
            {
              "node.name" =
                "~^alsa_output[.]pci-0000_00_1f[.]3-platform-sof_sdw[.]HiFi__(Headphones|HDMI[1-3])__sink$";
            }
          ];
          actions.update-props."node.disabled" = true;
        }
        {
          matches = [
            { "node.name" = "alsa_output.pci-0000_00_1f.3-platform-sof_sdw.HiFi__Speaker__sink"; }
          ];
          actions.update-props."node.description" = "Built-in";
        }
      ];
      thermald = {
        enable = true;
        ignoreCpuidCheck = true;
      };
      hardware.bolt.enable = true;
      udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="serio", KERNEL=="serio0", ATTR{power/wakeup}="disabled"
        ACTION=="add", SUBSYSTEM=="i2c", KERNEL=="i2c-BLTP7853:00", ATTR{power/wakeup}="disabled"
      '';
    };
  };
}
