{
  pkgs,
  agenix,
  hostConf,
  ...
}: {
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = [
      "lima-full-1.2.2"
      "lima-additional-guestagents-1.2.2"
    ];
  };

  nixpkgs.overlays = [
    (final: super: {
      direnv = super.direnv.overrideAttrs (_: {doCheck = false;});
    })
  ];

  # List packages installed in system profile. To search by name, run:
  # $ nix-env -qaP | grep wget
  environment.systemPackages =
    [
      agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ]
    ++ (hostConf.systemPackages_extras or []);

  # fonts.packages = [
  #   (pkgs.nerdfonts.override { fonts = [ "Meslo" ]; })
  # ];

  # system.activationScripts.applications.text = let
  #   env = pkgs.buildEnv {
  #     name = "system-applications";
  #     paths = config.environment.systemPackages;
  #     pathsToLink = "/Applications";
  #   };
  # in
  #   pkgs.lib.mkForce ''
  #   # Set up applications.
  #   echo "setting up /Applications..." >&2
  #   rm -rf /Applications/Nix\ Apps
  #   mkdir -p /Applications/Nix\ Apps
  #   find ${env}/Applications -maxdepth 1 -type l -exec readlink '{}' + |
  #   while read src; do
  #     app_name=$(basename "$src")
  #     echo "copying $src" >&2
  #     ${pkgs.mkalias}/bin/mkalias "$src" "/Applications/Nix Apps/$app_name"
  #   done
  # '';

  # Auto upgrade nix package and the daemon service.
  nix = {
    enable = true;
    package = pkgs.nix;
    # Necessary for using flakes on this system.
    settings.experimental-features = "nix-command flakes";
    settings.trusted-users = ["root" "remi"];
    gc = {
      automatic = true;
      options = "--delete-older-than 14d";
    };
    optimise.automatic = true;
  };

  # Create /etc/zshrc that loads the nix-darwin environment.
  programs.zsh.enable = true; # default shell on catalina
  # programs.fish.enable = true;

  # Set Git commit hash for darwin-version.
  # system.configurationRevision = self.rev or self.dirtyRev or null;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 5;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";

  users.users.remi = {
    name = "remi";
    home = "/Users/remi";
  };

  # MacOS System settings
  system = {
    primaryUser = "remi";
    defaults.NSGlobalDomain.KeyRepeat = 2;
  };
  security = {
    sudo.extraConfig = ''
      Defaults timestamp_type=ppid
      Defaults timestamp_timeout=720
    '';
  };

  # Brew packages
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "uninstall";
    };
    taps =
      [
        "vjeantet/tap"
      ]
      ++ (hostConf.homebrew_extras.taps or []);
    brews =
      [
        "ansible-language-server"
        "herdr"
        "mole"
        "vjeantet/tap/alerter"
      ]
      ++ (hostConf.homebrew_extras.brews or []);
    casks =
      [
        "claude"
        "dbeaver-community"
        "firefox"
        "ghostty"
        "google-chrome"
        "obsidian"
        "onlyoffice"
        "qlmarkdown"
        "qobuz"
        "slack"
        "zen"
      ]
      ++ (hostConf.homebrew_extras.casks or []);
  };

  age = {
    identityPaths = ["${hostConf.homedir}/.ssh/id_agenix"];
    secrets = hostConf.age_secrets or {};
  };

  # Load ssh keys stored in the macOS Keychain into ssh-agent at login
  launchd.user.agents.ssh-add-keychain.serviceConfig = {
    ProgramArguments = ["/usr/bin/ssh-add" "--apple-load-keychain"];
    RunAtLoad = true;
  };

  services.dnsmasq = {
    enable = true;
    addresses = hostConf.dns_addresses;
  };
}
