_: {
  flake.modules.nixos.nixmi-config = {
    networking.hostName = "nixmi";
    home-manager.users.radu.tmux.layout = "laptop";
    services.displayManager.autoLogin.user = "radu";
    services.tailscale.extraSetFlags = [ "--accept-routes" ];
  };
}
