{
  imports = [
    ./user
    ../../arch/darwin
    ../../common/modules/development
    ../../common/modules/development/jvm
    ../../common/modules/development/js
    ../../common/modules/shell/fish.nix
  ];

  home-manager.users.nojipiz = ../../arch/darwin/home/default.nix;
}
