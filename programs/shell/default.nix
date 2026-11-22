{
  config,
  pkgs,
  ...
}: let
  ompConfig = "${config.xdg.configHome}/oh-my-posh/config.yml";
in {
  home.packages = [
    pkgs.oh-my-posh
    pkgs.nerd-fonts.meslo-lg
  ];

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    shellAliases = {
      ld = "lazydocker";
      llt = "eza -l -snew";
      vi = "nvim";
      vim = "nvim";
    };
    # ~/.local/bin on PATH. Kept as a literal line in .zprofile and .zshrc so
    # installers (e.g. Hermes) that grep for it don't try to edit these files.
    profileExtra = ''
      case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac
    '';
    initContent = ''
      case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

      # Auto-start herdr only in Ghostty, skip if already inside a herdr session
      # or in a Herdr.app pane (it embeds libghostty, so TERM_PROGRAM is ghostty too)
      if [[ "$TERM_PROGRAM" == "ghostty" && -z "$HERDR_PANE_ID" \
            && "$__CFBundleIdentifier" != "dev.herdr.app" ]]; then
        # A herdr update can bump the client<->server protocol. If a stale
        # server from before the update is still running, stop it so a fresh,
        # compatible one gets spawned instead of the client failing to connect.
        if herdr status 2>/dev/null | grep -q 'compatible: no'; then
          print -P "%F{yellow}herdr: stale server (protocol mismatch), restarting…%f"
          herdr server stop 2>/dev/null
        fi

        # Don't exec unconditionally: if herdr fails to start for any reason,
        # fall back to a normal shell instead of the window silently closing.
        if herdr; then
          exit          # normal quit → close the window as before
        else
          print -P "%F{red}herdr failed to start (exit $?); staying in this shell.%f"
        fi
      fi


    '';
    prezto = {
      enable = true;
      pmodules = [
        "environment"
        "terminal"
        "editor"
        "history"
        "directory"
        "spectrum"
        "git"
        "utility"
        "completion"
        "prompt"
        "docker"
      ];
      terminal.autoTitle = null;
    };
  };

  # Stable path + POSH_CONFIG: oh-my-posh wipes its session cache when its
  # store path changes, and falls back to the default theme without these.
  xdg.configFile."oh-my-posh/config.yml".source = ./oh-my-posh.yml;
  home.sessionVariables.POSH_CONFIG = ompConfig;

  programs.oh-my-posh = {
    enable = true;
    enableZshIntegration = true;
    configFile = ompConfig;
  };

  programs.atuin = {
    enable = true;
    settings = {
      filter_mode_shell_up_key_binding = "session";
      enter_accept = true;
      search_mode = "fulltext";
    };
  };

  programs.zellij = {
    enable = false;
    enableZshIntegration = false;
    attachExistingSession = true;
    exitShellOnExit = false;
    settings = {
      theme = "tokyo-night";
      pane_frames = true;
      default_layout = "compact";
      ui.pane_frames.hide_session_name = true;
    };
    extraConfig = ''
      keybinds {
        locked {
          bind "Ctrl g" { SwitchToMode "Normal"; }
        }
        normal {
          unbind "Ctrl b"
        }
        shared_except "locked" {
          bind "Alt f" { ToggleFocusFullscreen; }
          bind "Alt t" { NewTab; }
        }
        tab {
          bind "Ctrl t" { SwitchToMode "Normal"; }
        }
      }
    '';
  };
}
