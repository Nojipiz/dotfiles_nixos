{ inputs, pkgs, ... }:

{
  # Handy (text to speech)
  imports = [
    inputs.handy.nixosModules.default
  ];
  programs.handy.enable = true;
  environment.systemPackages = with pkgs; [
    wtype # To allow Handy direct type

    vlc
    unstable.noctalia
    xwayland-satellite-unstable
  ];

  services.libinput.enable = true;
  services.greetd = {
    enable = true;
    settings = rec {
      initial_session = {
        command = "${pkgs.niri-stable}/bin/niri-session";
        user = "nojipiz";
      };
      default_session = initial_session;
    };
  };

  fonts.packages = with pkgs; [
    roboto
    fira-code
    fira-code-symbols
    nerd-fonts.roboto-mono
    nerd-fonts.fira-code
    nerd-fonts.jetbrains-mono
    jetbrains-mono
  ];
}
