# Shared by every machine
{ self, inputs, ... }:
let
  homeImports = [
    inputs.nix-index-database.homeModules.nix-index
    self.modules.homeManager.fish
    self.modules.homeManager.git
    self.modules.homeManager.nvim
    self.modules.homeManager.ssh
    self.modules.homeManager.tmux
    self.modules.homeManager.yazi
  ];

  homePackages =
    pkgs: with pkgs; [
      nh
      lsd
      age
      just
      zip
      unzip
      gcc
      nodejs
      pnpm
      python3
      wget
      lsof
      sqlite
      xxd
      dnsutils
      btop
      fastfetch
      witr
      ripgrep
      fd
    ];
in
{
  flake.modules.nixos.base = { pkgs, ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];
    environment.systemPackages = [ pkgs.bubblewrap ];
    home-manager.useGlobalPkgs = true;
    nixpkgs.config.allowUnfree = true;
    nixpkgs.overlays = [
      inputs.claude-code.overlays.default
      inputs.codex-cli.overlays.default
      # TODO: (added 2026-12) remove once cosmic-ext-ctl's tests pass in nixpkgs
      (_: prev: {
        cosmic-ext-ctl = prev.cosmic-ext-ctl.overrideAttrs { doCheck = false; };
      })
    ];
    nix.settings = {
      warn-dirty = false;
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
    nix.channel.enable = false;
    programs.nh.clean = {
      enable = true;
      extraArgs = "--keep 10 --no-gcroots";
    };
    services.tailscale.enable = true;
    programs.fish.enable = true;
    users.defaultUserShell = pkgs.fish;
    time.timeZone = "Europe/London";
    system.stateVersion = "26.05";
  };

  flake.modules.homeManager.base = { pkgs, ... }: {
    imports = homeImports;

    home = {
      packages = homePackages pkgs;
      stateVersion = "26.05";

      shellAliases = {
        ls = "lsd --group-dirs=first";
        ll = "lsd -lah --group-dirs=first";
        l = "lsd -A --group-dirs=first";
        cat = "bat --style=plain";
        p = "python";
        gg = "lazygit";
        j = ''just --justfile "$HOME/dotnix/justfile"'';
        js = "j switch";
        ju = "j update";
      };
    };

    programs = {
      # , <command> runs any nixpkgs command without installing it
      nix-index.enable = true;
      nix-index-database.comma.enable = true;

      bat = {
        enable = true;
        config.theme = "Visual Studio Dark+";
      };
    };
  };
}
