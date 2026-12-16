_: {
  flake.modules.nixos.nixpc-config = { lib, ... }: {
    networking.hostName = "nixpc";
    services.displayManager.autoLogin.user = "radu";
    home-manager.users.radu = {
      tmux.layout = "desktop";
      # Both on workspace "1"; WezTerm first, so it takes the left side when tiled
      autostart.workspaceLayout = ''
        cos-cli move -a org.wezfurlong.wezterm -w 0 -g 0 -o 0 --wait 20
        cos-cli move -a firefox -w 0 -g 0 -o 0 --wait 20
      '';
    };

    # Start the login right away. The default "idle" waits for other boot jobs
    systemd.services.greetd.serviceConfig.Type = lib.mkForce "exec";
  };
}
