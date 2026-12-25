{
  description = "Nojipiz's systems configuration";

  nixConfig = {
    # Configuration for Cachix to avoid redundand rebuilds
    # https://app.cachix.org/
    extra-substituters = [
      "https://niri.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niri.cachix.org-1:Wv0OmO7PsuocRKzfDoJ3mulSl7Z6oezYhGhR+3W2964="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Darwin
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Niri WM Flake
    # I depend on this until screensharing is possible without xwayland-satellite.
    niri-flake = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Handy
    handy.url = "github:cjpais/Handy";

    # Doom Emacs
    nix-doom-emacs-unstraightened = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = inputs:
    let
      inherit (inputs)
        nixpkgs
        nix-darwin
        home-manager
        nixpkgs-unstable
        ;

      system = "x86_64-linux";
      overlay-unstable = final: prev: {
        unstable = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };
      };

      mkNixos = hostModule: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          hostModule
          { nixpkgs.overlays = [ overlay-unstable ]; }
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useUserPackages = true;
              useGlobalPkgs = true;
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };

      mkDarwin = hostModule: nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit inputs; };
        modules = [
          hostModule
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
            };
          }
        ];
      };
    in
    {
      nixosConfigurations = {
        NixosNiri = mkNixos ./host/victus/nixos-niri.nix;
        WSL = mkNixos ./host/any-windows/default.nix;
      };

      # Configurations for darwin (MacOS) Nix package manager.
      darwinConfigurations = {
        Davids-MacBook-Pro = mkDarwin ./host/any-silicon/default.nix;
      };

      # Standalone home-manager configuration entry point.
      # (To rebuild home-manager only)
      homeConfigurations = {
        desktopNiri = home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = system;
            overlays = [
              overlay-unstable
              inputs.niri-flake.overlays.niri
            ];
            config.allowUnfree = true;
          };
          modules = [ (import ./arch/nixos/home/desktop-niri/default.nix) ];
          extraSpecialArgs = { inherit inputs; };
        };
      };
    };
}
