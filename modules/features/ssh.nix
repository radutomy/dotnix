_: {
  flake.modules.nixos.sshd = {
    services.openssh = {
      enable = true;
      settings.PasswordAuthentication = false;
      settings.KbdInteractiveAuthentication = false;
    };
    users.users.root.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOcSG9I0xIYG43LhgnsfR7Y1hOkoVpE5RGSfgr3usDt9 radu@rtom.dev"
    ];
  };

  flake.modules.homeManager.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings = {
        "*" = {
          StrictHostKeyChecking = "no";
          UserKnownHostsFile = "/dev/null";
          ConnectTimeout = 10;
          LogLevel = "ERROR";
        };
        "nas nixpi*" = {
          User = "root";
          ForwardAgent = true;
        };
        nixqs.ForwardAgent = true;
      };
    };
  };
}
