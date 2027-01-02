_: {
  flake.modules.homeManager.ai = { config, pkgs, ... }: {
    xdg.configFile = {
      "codex/AGENTS.md".source = ../../agents/AGENTS.md;
      "claude/CLAUDE.md".source = ../../agents/AGENTS.md;
      "copilot/copilot-instructions.md".source = ../../agents/AGENTS.md;
    };

    home = {
      packages = with pkgs; [
        jq
        yq-go
        exiftool
        bc
        shellcheck
        gh
        poppler-utils
        ast-grep
        tokei
        hyperfine
        nix-tree
        nmap
      ];

      shellAliases = {
        cx = "codex";
        cxr = "codex resume";
        cc = "claude";
        ccr = "claude --resume";
        copilot = "copilot --allow-all";
        co = "copilot --allow-all --continue";
      };

      sessionVariables = {
        IS_SANDBOX = "1";
        COPILOT_ALLOW_ALL = "true";
      };
      preferXdgDirectories = true;
    };

    programs = {
      mcp = {
        enable = true;
        servers.atlassian.url = "https://mcp.atlassian.com/v2/mcp";
      };

      claude-code = {
        enable = true;
        enableMcpIntegration = true;
        mutableSettings = true;
        configDir = "${config.xdg.configHome}/claude";
        settings = {
          attribution.commit = "";
          permissions.defaultMode = "bypassPermissions";
          enabledPlugins = {
            "lua-lsp@claude-plugins-official" = true;
            "rust-analyzer-lsp@claude-plugins-official" = true;
          };
          skipDangerousModePermissionPrompt = true;
          theme = "dark";
          tui = "default"; # fullscreen off
        };
      };

      codex = {
        enable = true;
        enableMcpIntegration = true;
        mutableSettings = true;
        settings = {
          approval_policy = "never";
          sandbox_mode = "danger-full-access";
          notice.hide_rate_limit_model_nudge = true;
          tui.alternate_screen = "never";
          tui.status_line = [
            "model-with-reasoning"
            "current-dir"
            "git-branch"
            "weekly-limit"
          ];
        };
      };

      github-copilot-cli = {
        enable = true;
        enableMcpIntegration = true;
        mutableSettings = true;
        settings = {
          includeCoAuthoredBy = false;
          theme = "default";
          banner = "never";
          showTipsOnStartup = false;
          footer = {
            showModelEffort = true;
            showQuota = true;
            showPullRequest = false;
            showAiUsed = false;
            showAgent = false;
            showSandbox = false;
            showSchedules = false;
            showCustom = false;
          };
        };
      };
    };

  };
}
