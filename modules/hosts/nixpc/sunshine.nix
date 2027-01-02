{ self, ... }: {
  flake.modules.nixos.nixpc-sunshine =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      steam = lib.getExe config.programs.steam-config.launcher;
      tv = pkgs.writeShellApplication {
        name = "sunshine-tv";
        runtimeInputs = [ pkgs.cosmic-randr ];
        text = ''
          if [ "$1" = on ]; then
            cosmic-randr mode DP-1 2848 1600
          else
            pkill -f "reaper SteamLaunch" || true
            ${steam} -ifrunning steam://close/bigpicture || true
            cosmic-randr mode DP-1 3840 1600 --refresh 175
          fi
        '';
      };
    in
    {
      imports = [ self.modules.nixos.sunshine ];

      # The LG has no 16:9 mode, so have the kernel add one
      boot.kernelParams = [ "video=DP-1:2848x1600R@60" ];

      services.sunshine = {
        openFirewall = true;
        settings = {
          encoder = "vaapi";
          gamepad = "xone";
        };
        applications.apps = [
          {
            name = "Steam Big Picture";
            image-path = "steam.png";
            prep-cmd = [
              {
                do = "${lib.getExe tv} on";
                undo = "${lib.getExe tv} off";
              }
            ];
            detached = [ "${steam} steam://open/bigpicture" ];
          }
        ];
      };
    };
}
