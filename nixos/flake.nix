{
	description = "Hyprland NixOS";

	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

		home-manager = {
			url = "github:nix-community/home-manager/release-26.05";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		nur = {
			url = "github:nix-community/NUR";
			inputs.nixpkgs.follows = "nixpkgs";
		};

    lazyvim = {
        url = "github:pfassina/lazyvim-nix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    
    freesmlauncher = {
        url = "github:FreesmTeam/FreesmLauncher";
        inputs.nixpkgs.follows = "nixpkgs";
    };

		hyprcap = {
			url = "github:alonso-herreros/hyprcap";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	  
    qylock.url = "github:Darkkal44/qylock";

    nixos-configs = {
        url = "git+ssh://git@github-personal/Grey-B/nixos-configs?ref=main";
        flake = false;
      };
	};

	outputs = { self, nixpkgs, home-manager, nur, lazyvim, freesmlauncher, hyprcap, qylock, nixos-configs, ... }@inputs: {
		nixosConfigurations.grey-nixos = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			
			modules = [
				./configuration.nix

				home-manager.nixosModules.home-manager {
					nixpkgs.overlays = [ nur.overlays.default ];

					home-manager = {
						useGlobalPkgs = true;
						useUserPackages = true;
						users.grey = import ./home.nix;
						extraSpecialArgs = { inherit inputs; };
						backupFileExtension = "backup";
					};
				}

        qylock.nixosModules.default
        ({ pkgs, ... }: {
            services.displayManager.sddm.enable = true;
            services.displayManager.sddm.wayland.enable = true;

            programs.qylock = {
                enable = true;
                theme = "pixel-night-city";
              };
          })
			];
		};
	};
}
