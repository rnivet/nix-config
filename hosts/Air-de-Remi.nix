{
  profile = "personal";
  username = "remi";
  homedir = "/Users/remi";
  email = "rnivet@gmail.com";
  name = "Remi Nivet";
  git_default_branch = "master";
  codestral_token_file = ../secrets/codestral_token.age;
  context7_api_key_file = ../secrets/context7_api_key.age;
  github_pat_file = ../secrets/github_pat.age;
  homebrew_extras = {
    taps = [];
    brews = [
      "opencode"
    ];
    casks = [
      "readdle-spark"
      "hermes-desktop"
      "signal"
      "whatsapp"
      "roon"
      "nextcloud"
      "vlc"
      "connectmenow"
      "google-drive"
      "protonvpn"
      "telegram"
      "cyberduck"
      "etcher"
      "herdr-app"
      "bitwarden"
      "element"
    ];
  };
  age_secrets = {
    codestral_token = {
      file = ../secrets/codestral_token.age;
      owner = "remi";
      mode = "0400";
    };
    context7_api_key = {
      file = ../secrets/context7_api_key.age;
      owner = "remi";
      mode = "0400";
    };
    github_pat = {
      file = ../secrets/github_pat.age;
      owner = "remi";
      mode = "0400";
    };
  };
  dns_addresses = {
    "monel.spip.local" = "127.0.0.1";
  };
  roles =
    import ../roles/common-desktop.nix
    ++ import ../roles/common-dev.nix
    ++ import ../roles/dev-ansible.nix
    ++ [../programs/xcodegen.nix];
}
