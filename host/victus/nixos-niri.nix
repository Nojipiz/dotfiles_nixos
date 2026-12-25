{ inputs, ... }:
{
  imports = [
    ./hardware
    ./hardware/nvidia.nix
    ./networking
    ./user

    ../../common/modules/browser
    ../../common/modules/development
    ../../common/modules/development/jvm
    ../../common/modules/development/js
    ../../common/modules/development/db
    ../../common/modules/development/cloud
    ../../common/modules/edition
    ../../common/modules/gaming
    ../../common/modules/misc
    ../../common/modules/shell
    ../../common/modules/virtualization

    ../../arch/nixos
    ../../arch/nixos/modules/controllers
    ../../arch/nixos/modules/wayland_niri
  ];

  nixpkgs.overlays = [ inputs.niri-flake.overlays.niri ];

  home-manager.users.nojipiz = import ../../arch/nixos/home/desktop-niri/default.nix;
}
