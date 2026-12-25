{ inputs, pkgs, ... }:
{
  imports = [ inputs.nix-doom-emacs-unstraightened.hmModule ];

  programs.doom-emacs = {
    enable = true;
    doomDir = ./doom.d;
    emacs = if pkgs.stdenv.isLinux then pkgs.unstable.emacs-pgtk else pkgs.emacs;
    experimentalFetchTree = true;
    extraPackages = epkgs: [
      (epkgs.treesit-grammars.with-grammars (p: [ p.tree-sitter-nix ]))
    ];
  };
}
