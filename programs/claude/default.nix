{
  pkgs,
  pkgs-unstable,
  ...
}: {
  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;
    settings = {
      autoMode = {};
      skipAutoPermissionPrompt = true;
      statusLine = {
        type = "command";
        command = "npx -y ccstatusline@latest";
        padding = 0;
      };
      enabledPlugins = {
        "frontend-design@claude-plugins-official" = true;
        "code-review@claude-plugins-official" = true;
        "skill-creator@claude-plugins-official" = true;
        # Supersedes the standalone code-simplifier plugin: it ships the same
        # agent, plus code-reviewer, comment-analyzer, pr-test-analyzer,
        # silent-failure-hunter, type-design-analyzer and /review-pr.
        "pr-review-toolkit@claude-plugins-official" = true;
      };
      attribution = {
        "commit" = "";
        "pr" = "";
      };
      spinnerTipsEnabled = false;
      tui = "fullscreen";
      model = "opus";
      effortLevel = "high";
      # effortLevel alone gets overridden by the launch-time Opus default;
      # the env var takes precedence.
      env = {
        CLAUDE_CODE_EFFORT_LEVEL = "high";
        CLAUDE_CODE_DISABLE_SHIP = "1";
      };
      outputStyle = "Concise";
      hooks = {
        SessionStart = [
          {
            hooks = [
              {
                type = "command";
                command = "$HOME/.claude/hooks/herdr-agent-state.sh session";
                async = true;
              }
            ];
          }
        ];
        PreToolUse = [
          {
            hooks = [
              {
                type = "command";
                command = "$HOME/.claude/hooks/herdr-agent-state.sh session";
                async = true;
              }
            ];
          }
        ];
      };
      permissions = {
        defaultMode = "auto";
        deny = [
          "Read(./.env)"
        ];
        ask = [];
        allow = [
          "Bash(ls *)"
          "Bash(find *)"
          "Bash(grep *)"
          "Bash(uv run mypy:*)"
          "Bash(uv run ruff:*)"
          "Bash(uv run pytest:*)"
          "Bash(npm run *)"
          "Bash(git diff *)"
          "Bash(git log *)"
          "Bash(git status *)"
          "Bash(git show *)"
          "Bash(git blame *)"
          "Bash(/usr/bin/make *)"
          "mcp__claude_ai_Atlassian__ListAccessibleResources"
          "mcp__claude_ai_Atlassian__getJiraIssue"
        ];
      };
    };
    context = ''
      # Global Instructions

      ## Shell

      Always use `/usr/bin/make` instead of `make` in Bash commands. The user's zsh has `make` defined as an autoloaded function for tab-completion that shadows the binary and can fail in non-interactive subshells.

      ## Language

      Always talk to me in English, even when I write in French or ask you to produce documents, plans or artifacts in French. Only the deliverable itself is in French; everything you say to me in the conversation stays in English.

      ## Git

      You handle git operations yourself (staging, commits, branches, pushes, etc.), but ALWAYS ask me for confirmation before running any command that changes repository state: commit, branch creation/switch/deletion, merge, rebase, reset, stash, tag, push, etc. When proposing a commit, show the files to be staged and the full commit message, matching the repo's existing message style. Read-only commands (status, diff, log, show, blame) need no confirmation.

      Never force-push, rewrite published history, amend pushed commits, or skip hooks (--no-verify) unless I explicitly ask.

      ## Workflow

      NEVER make changes immediately, even in auto-mode. Every task follows this sequence:
      1. Analyze and assess the problem
      2. Propose the changes you intend to make
      3. Wait for explicit acknowledgment before proceeding

      Only proceed to making changes once I have confirmed (e.g. "yes", "go ahead", "looks good", or similar). If I ask a follow-up question or request adjustments, update the proposal and wait again.
    '';
  };

  home.packages = with pkgs; [
    (writeShellScriptBin "ccstatusline" ''
      exec npx ccstatusline@latest "$@"
    '')
  ];

  home.file = {
    ".config/ccstatusline/settings.json".source = ./ccstatusline.json;
  };
}
