{
  pkgs,
  username,
  ...
}: {
  # You can test whether variables like inputs, username, etc. are actually reaching your module by adding debug lines like:
  # trace "inputs is: ${builtins.toString (builtins.attrNames inputs)}" true

  nix.settings.experimental-features = ["nix-command" "flakes"];

  environment.shellAliases = {
    nixrb = "/etc/nixos/nixutil.sh rebuild";
    nixup = "/etc/nixos/nixutil.sh update";
  };

  powerManagement.enable = false;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    alejandra
    git
    home-manager
    libnotify
    fastfetch
    shfmt
    appimage-run
    proton-pass
  ];

  # TODO: setup secrets & user passwords, and then enable the setting below
  # Don't allow mutation of users outside the config.
  # users.mutableUsers = false;
  users.users."${username}" = {
    home = "/home/${username}";
    isNormalUser = true;
    extraGroups = ["networkmanager" "wheel"];
    packages = with pkgs; [
      #  thunderbird, etc
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 30d";
  };

  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
    "emSign ECC Root CA - G3"
  ];

  # block any service attempting to put your machine to sleep via systemd
  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspend = "no";
    AllowSuspendThenHibernate = "no";
  };
}
