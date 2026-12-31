{
  description = "NixOS flake for kafu-densha nix machines";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    colmena = {
      url = "github:zhaofengli/colmena";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.stable.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    niks3 = {
      url = "github:Mic92/niks3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tsexit = {
      url = "github:kafu-densha/tsexit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
    git-worktree-scripts = {
      url = "github:tomups/worktrees-scripts";
      flake = false;
    };
    nixos-apple-silicon = {
      url = "github:nix-community/nixos-apple-silicon/e5d94979fb391482fa77bfc644cd4ead7cf256e8";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wallpaper = {
      url = "https://storage.kafu.observer/wallpapers/kafu.png";
      flake = false;
    };
    cosmic-nightlight = {
      url = "github:kafu-densha/cosmic-ext-nightlight/asahi-ctm-support";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    steam-asahi = {
      url = "github:thatwhichisdev/steam-asahi";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    "elena.sh" = {
      url = "github:kafu-densha/elena.sh";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
  };

  outputs =
    {
      self,
      systems,
      treefmt-nix,
      nixpkgs,
      agenix,
      agenix-rekey,
      home-manager,
      nixvim,
      nix-index-database,
      nix-darwin,
      colmena,
      disko,
      lanzaboote,
      aagl,
      niks3,
      nixos-apple-silicon,
      cosmic-nightlight,
      steam-asahi,
      ...
    }@inputs:
    let
      yubikeys = [
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIK6PlfQq5LYIOHTnPwQvJeiGo3MYDxBRb+KdTqrffxFnAAAABHNzaDo=" # main yubikey
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIPs3+fHihwZSBQVtoXffCtSSmBBDb/0NY+BPDIo+FKh9AAAABHNzaDo=" # backup yubikey
      ];
      other-keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ3SnQlFllOIBsQmgGB8owAyKviKNoRvleS/eIbK4/8B" # hikari-darwin
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPVa9eWADJr7DQf0c7xiJGl2+6KYF9LeGJUfSJj2mT/S" # ito
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICrnUA0gmnKiTLT079DSKTzCxUBV6bIkAIQhggzuOPo1" # kako
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMVCtRg036ANP+l/vmvzj6EJZL2Ic8s5y5tqyMoaOzrs" # ronri
        "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBF16Vm3gwviIP1dg/EAx1xxofFm8No8zN6UGYpEM4D72KusDFYwa2M4F+bvf+a0K01OJNNGUnsxFTyizQxwsPj4=" # phone
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPoHX+63bHZrZkXZEM7Kki6Xfd+kBvyPPehD2bP+DNE5" # hikari
      ];
      pubkeys = yubikeys ++ other-keys;

      forEachSystem = nixpkgs.lib.genAttrs (nixpkgs.lib.remove "x86_64-darwin" (import systems));

      allModules = with nixpkgs.lib; filter (hasSuffix ".nix") (filesystem.listFilesRecursive ./modules);

      hmOptions = hmConfig: {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.users.elenah = hmConfig;
        home-manager.backupFileExtension = "hm-backup";
        home-manager.extraSpecialArgs = { inherit inputs; };
        home-manager.sharedModules = [ nixvim.homeModules.nixvim ];
      };

      mkConfiguration =
        {
          hostname,
          hmConfig ? ./home/default.nix,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              pubkeys
              yubikeys
              self
              ;
          };
          modules =
            allModules
            ++ [
              ./profiles/base.nix
              ./profiles/system.nix
              ./profiles/essential.nix
              ./hosts/${hostname}/default.nix
              agenix.nixosModules.default
              agenix-rekey.nixosModules.default
              niks3.nixosModules.niks3
              niks3.nixosModules.niks3-auto-upload
              disko.nixosModules.disko
              nix-index-database.nixosModules.default
              home-manager.nixosModules.home-manager
              (_: {
                nixpkgs.overlays = [
                  (final: _prev: {
                    librecad = final.callPackage ./pkgs/librecad-alpha.nix { };
                  })
                ];
              })
              (hmOptions hmConfig)
            ]
            ++ extraModules;
        };

      nixosHosts = {
        ronri = { };
        kako = { };
        ito = {
          hmConfig = ./hosts/ito/home.nix;
          extraModules = [
            lanzaboote.nixosModules.lanzaboote
            aagl.nixosModules.default
          ];
        };
        hikari = {
          hmConfig = ./hosts/hikari/home.nix;
          extraModules = [
            nixos-apple-silicon.nixosModules.apple-silicon-support
            cosmic-nightlight.nixosModules.default
            steam-asahi.nixosModules.default
          ];
        };
      };

      treefmtConfig = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        treefmt-nix.lib.evalModule pkgs {
          projectRootFile = "flake.nix";

          programs.nixfmt.enable = true;
          programs.deadnix.enable = true;
          programs.statix.enable = true;
          programs.prettier = {
            enable = true;
            settings = {
              tabWidth = 2;
            };
          };
        }
      );
    in
    {
      nixosConfigurations = builtins.mapAttrs (
        name: configArgs: mkConfiguration ({ hostname = name; } // configArgs)
      ) nixosHosts;

      darwinConfigurations.hikari = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs self; };
        modules = [
          ./profiles/essential.nix
          ./profiles/base.nix
          ./modules/secrets.nix
          ./modules/no-gui.nix
          ./hosts/hikari-darwin/default.nix
          agenix.darwinModules.default
          agenix-rekey.darwinModules.default
          nix-index-database.darwinModules.default
          home-manager.darwinModules.home-manager
          (hmOptions ./hosts/hikari-darwin/home.nix)
        ];
      };

      homeConfigurations."ocf-server" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [
          ./profiles/essential.nix
          ./home/default.nix
          ./hosts/ocf/server.nix
          nixvim.homeModules.nixvim
        ];
        extraSpecialArgs = { inherit inputs; };
      };
      homeConfigurations."ocf-desktop" = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        modules = [
          ./profiles/essential.nix
          ./home/config.nix
          ./home/neovim/default.nix
          ./home/gui.nix
          ./hosts/ocf/desktop.nix
          nixvim.homeModules.nixvim
        ];
        extraSpecialArgs = { inherit inputs; };
      };

      colmenaHive = colmena.lib.makeHive (
        {
          meta = {
            nixpkgs = import nixpkgs { system = "x86_64-linux"; };
            nodeNixpkgs = builtins.mapAttrs (_name: value: value.pkgs) self.nixosConfigurations;
            nodeSpecialArgs = builtins.mapAttrs (
              _name: value: value._module.specialArgs
            ) self.nixosConfigurations;
          };
        }
        // builtins.mapAttrs (name: config: {
          imports = config._module.args.modules;
          deployment = {
            targetHost = name;
            targetUser = "deploy-user";
            buildOnTarget = true;
          };
        }) self.nixosConfigurations
      );

      agenix-rekey = agenix-rekey.configure {
        userFlake = self;
        inherit (self) nixosConfigurations;
        inherit (self) darwinConfigurations;
      };

      formatter = forEachSystem (system: treefmtConfig.${system}.config.build.wrapper);
      checks = forEachSystem (system: {
        formatting = treefmtConfig.${system}.config.build.check self;
      });
      devShells = forEachSystem (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend agenix-rekey.overlays.default;
        in
        {
          default = pkgs.mkShell {
            shellHook =
              let
                selectedYubikey = "primary";
              in
              ''
                # formatting hook
                HOOKS_DIR=$(git rev-parse --git-path hooks)
                mkdir -p $HOOKS_DIR
                cat << 'EOF' > $HOOKS_DIR/pre-commit
                #!/usr/bin/env bash
                exec treefmt --fail-on-change
                EOF
                chmod +x $HOOKS_DIR/pre-commit

                # set agenix rekey default yubikey
                export AGENIX_REKEY_PRIMARY_IDENTITY="$(grep -Poe "^#    Recipient(?: \(pq safe\))?: \K.*$" secrets/master-identities/yubikey-${selectedYubikey}.pub | head -1)"
              '';
            nativeBuildInputs = [ treefmtConfig.${system}.config.build.wrapper ];
            packages = [
              pkgs.agenix-rekey
              pkgs.age-plugin-yubikey
              colmena.packages.${system}.colmena
            ];
          };
          deploy = pkgs.mkShell {
            packages = [ colmena.packages.${system}.colmena ];
          };
        }
      );
    };
}
