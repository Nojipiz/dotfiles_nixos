{
  imports = [
    ./networking
    ../../common/modules/browser
    ../../common/modules/development
    ../../arch/wsl
  ];

  home-manager.users.nojipiz = ../../arch/wsl/home/default.nix;
}
