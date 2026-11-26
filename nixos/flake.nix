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

		hyprcap = {
			url = "github:alonso-herreros/hyprcap";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		
    nixos-configs = {
        url = "git+ssh://git@github-personal/Grey-B/nixos-configs?ref=main";
        flake = false;
      };

		general-configs = {
			url = "github:Grey-B/general-dotfiles/main";
			flake = false;
		};
		quickshell-configs = {
			url = "github:Grey-B/tachyon-quickshell/dev";
			flake = false;
		};
		hyprland-configs = {
			url = "github:Grey-B/rice-shower-hyprland-remake/nixos";
			flake = false;
		};
	};

	outputs = { self, nixpkgs, home-manager, nur, hyprcap, nixos-configs, general-configs, quickshell-configs, hyprland-configs, ... }@inputs: {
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
			];
		};
	};
}
