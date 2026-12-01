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
            if set -q SSH_CONNECTION; and test -S "$SSH_AUTH_SOCK"
              and not contains -- "$SSH_AUTH_SOCK" ~/.bitwarden-ssh-agent.sock ~/.ssh/forwarded-agent
              ln -sfn "$SSH_AUTH_SOCK" ~/.ssh/forwarded-agent
              and set -gx SSH_AUTH_SOCK ~/.ssh/forwarded-agent
            end
            tmux has-session 2>/dev/null; or tmux start-server \; source-file ${config.home.homeDirectory}/dotnix/tmux/layouts/${config.tmux.layout}.conf
            exec tmux new-session -AD -s main
          end
        '';
      };
    };
}
