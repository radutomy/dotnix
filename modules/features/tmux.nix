_: {
  flake.modules.homeManager.tmux =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    {
      options.tmux.layout = lib.mkOption { default = "default"; };
      config = {
        home.packages = [ pkgs.tmux ];

        # Symlink the repo's tmux config into ~/.config
        xdg.configFile."tmux".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotnix/tmux";

        programs.fish.interactiveShellInit = lib.mkAfter ''
          # One tmux client at a time: a new terminal or SSH login takes the session over (-D)
          if not set -q TMUX
            if test -n "$SSH_AUTH_SOCK"; and test "$SSH_AUTH_SOCK" != ~/.ssh/agent.sock
              ln -sfn "$SSH_AUTH_SOCK" ~/.ssh/agent.sock
              and set -gx SSH_AUTH_SOCK ~/.ssh/agent.sock
            end
            tmux has-session 2>/dev/null; or tmux start-server \; source-file ${config.home.homeDirectory}/dotnix/tmux/layouts/${config.tmux.layout}.conf
            exec tmux new-session -AD -s main
          end
        '';
      };
    };
}
