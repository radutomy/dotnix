{ inputs, ... }: {
  flake.modules.nixos.steam = { config, ... }: {
    imports = [ inputs.steam-config.nixosModules.default ];

    programs = {
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };

      steam-config = {
        enable = true;
        # ids match the existing shortcuts, so QSim keeps its Proton prefix
        nonSteamApps = {
          GTA2.id = 3378201410;
          GTA2.target = "${config.users.users.radu.home}/.local/share/games/gta2/reG2-x86_64.AppImage";
          QSim = {
            id = 4150650075;
            target = "${config.users.users.radu.home}/assets/qsim/QSim_Vis.exe";
            compatTool = "proton_experimental";
            env.DXVK_CONFIG = "dxgi.maxFrameRate=60";
            args = [
              "--drone=vector_r24:48.124186:11.284649:549.215:300"
              "--UI=true"
              "--GcsIp=127.0.0.1"
            ];
          };
        };
      };

      gamemode.enable = true;
      gamescope.enable = true;
    };

    preservation.preserveAt."/persistent".users.radu.directories = [ ".local/share/Steam" ];
  };
}
