{ inputs, pkgs, ... }:
{
  imports = [
    # Import the Niri Home Manager module from flake
    inputs.niri-flake.homeModules.niri
  ];

  # Niri in home manager from flake
  programs.niri = {
    enable = true;
    package = pkgs.niri-stable;
    settings.xwayland-satellite = {
      enable = true;
      path = "${pkgs.xwayland-satellite-unstable}/bin/xwayland-satellite";
    };
  };
  # Configuration for portals.
  # Implementations should be consistent with other xdg.portal references.
  xdg.portal.config.niri = {
    default = [ "wlr" ];
    "org.freedesktop.impl.portal.Access" = "wlr";
    "org.freedesktop.impl.portal.Notification" = "wlr";
    "org.freedesktop.impl.portal.Secret" = "gnome-keyring";
    "org.freedesktop.impl.portal.FileChooser" = "wlr";
    "org.freedesktop.impl.portal.ScreenCast" = "wlr";
    "org.freedesktop.portal.ScreenCast" = "wlr";
  };

  # Copies the niri config directory as read-only.
  home.file.".config/niri" = {
    source = config/niri;
  };
}
