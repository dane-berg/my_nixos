{
  inputs,
  pkgs,
  system,
  ...
}: {
  hardware.bluetooth.enable = true;

  # Enable systemwide dark mode with stylix
  stylix = {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml";
  };

  environment.shellAliases = {
    subl = "sublime";
  };

  programs.firefox.enable = false; # disable because we install librewolf (in home.nix)

  environment.systemPackages = with pkgs; [
    google-chrome
    discord
    gimp-with-plugins
    libreoffice
    obsidian
    blueman
    proton-vpn
  ];
}
