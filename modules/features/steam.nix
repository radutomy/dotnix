{ inputs, ... }: {
  flake.modules.nixos.steam = { config, pkgs, ... }: {
    imports = [ inputs.nixos-steam.nixosModules.default ];

    programs = {
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
        client = {
          enable = true;
          # TODO: (added 2026-12) remove once nixos-steam sets pyproject = false in steam-config-apply
          applyPackage =
            (pkgs.callPackage "${inputs.nixos-steam}/pkgs/steam-config-apply" { }).overrideAttrs
              { dontCheckPythonMetadata = true; };
          shortcuts = {
            GTA2 = {
              exe = "${config.users.users.radu.home}/.local/share/games/gta2/reG2-x86_64.AppImage";
            };
            QSim = {
              exe = "${config.users.users.radu.home}/assets/qsim/QSim_Vis.exe";
              compatTool = "proton_experimental";
              launchOptions = ''DXVK_CONFIG="dxgi.maxFrameRate=60" %command% --drone=vector_r24:48.124186:11.284649:549.215:300 --UI=true --GcsIp=127.0.0.1'';
            };
          };
        };
      };

      gamemode.enable = true;
      gamescope.enable = true;
    };

    preservation.preserveAt."/persistent".users.radu.directories = [ ".local/share/Steam" ];
  };
}
