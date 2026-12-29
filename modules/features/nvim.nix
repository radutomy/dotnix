{ inputs, ... }: {
  flake.modules.homeManager.nvim = { pkgs, ... }: {
    imports = [ inputs.lazyvim-nix.homeManagerModules.default ];

    programs.neovim = {
      defaultEditor = true;
      vimAlias = true;
    };

    programs.lazyvim = {
      enable = true;
      ignoreBuildNotifications = true;
      configFiles = ../../nvim;
      # TODO: (added 2026-12) remove once lazyvim-nix maps mini.cursorword to its nixpkgs package
      plugins.mini-cursorword = ''
        return { "nvim-mini/mini.cursorword", dir = "${pkgs.vimPlugins.mini-cursorword}" }
      '';
      treesitterParsers = [ pkgs.vimPlugins.nvim-treesitter-parsers.fish ];

      extras = {
        lang = {
          git.enable = true;
          json.enable = true;
          markdown.enable = true;
          nix.enable = true;
          rust.enable = true;
          toml.enable = true;
        };
        util = {
          dot.enable = true;
          mini-hipatterns.enable = true;
        };
      };
    };

    home.packages = with pkgs; [
      lua-language-server
      stylua
      shfmt
      bash-language-server
      vscode-json-languageserver
      marksman
      taplo
      deadnix
      nil
      nixfmt
      statix
    ];

    xdg.dataFile."nvim/lazy/lazy.nvim" = {
      source = pkgs.vimPlugins.lazy-nvim;
      recursive = true;
    };

    # Hide Home Manager's Neovim launcher.
    xdg.desktopEntries.nvim = {
      name = "Neovim";
      noDisplay = true;
    };
  };
}
