{
  hostConf,
  ...
}: {
  programs.ghostty = {
    enable = true;
    # Installed as a Homebrew cask (darwin.nix); Home Manager only writes the config
    package = null;
    enableZshIntegration = true;
    settings = {
      term = "xterm-256color";
      theme = "TokyoNight Moon";
      macos-option-as-alt = "left";
      copy-on-select = "clipboard";
      font-family = "MesloLGS Nerd Font Mono";
      font-size = 14.5;
      working-directory = hostConf.homedir + "/projects";
      maximize = true;
      quit-after-last-window-closed = true;
      keybind = [
        "alt+t=unbind"
        "alt+arrow_left=unbind"
        "alt+arrow_right=unbind"
        "super+up=unbind"
        "super+down=unbind"
      ];
    };
  };
}
