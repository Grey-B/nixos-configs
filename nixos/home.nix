{ config, pkgs, inputs, lib, nur, lazyvim, ... }:

{
	home.username = "grey";
	home.homeDirectory = "/home/grey";
	home.stateVersion = "26.05";

	home.packages = with pkgs; [
    # Desktop
		awww
		hyprsunset
		hyprpicker
		wl-clipboard
		wl-clip-persist
		cliphist
		swaylock
		rofi
		quickshell
		kitty
    nautilus
    # CLI
    cava
    cbonsai
    unimatrix
    mpc
    # Extra
    obs-studio
		kdePackages.qt5compat
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.freesmlauncher
		inputs.hyprcap.packages.${pkgs.stdenv.hostPlatform.system}.default
	];

	home.file = {
		"Pictures/Wallpapers/".source = "${inputs.nixos-configs}/wallpapers";
    "Music/".source = "${inputs.nixos-configs}/music";
		".config/quickshell/".source = "${inputs.nixos-configs}/quickshell";
		".config/hypr/".source = "${inputs.nixos-configs}/hypr";
		".config/rofi/type-4/".source = "${inputs.nixos-configs}/rofi";
		".config/swaylock/".source = "${inputs.nixos-configs}/swaylock";
		".config/fastfetch/".source = "${inputs.nixos-configs}/fastfetch";
    		".config/kitty/".source = "${inputs.nixos-configs}/kitty";
	};

	services = {
		hyprsunset.enable = true;
		wl-clip-persist.enable = true;
		cliphist.enable = true;
    mpd = {
        enable = true;
        musicDirectory = "/home/grey/Music/";
      };
	};
  
  programs.rmpc = {
      enable = true;
    };

	programs.librewolf = {
		enable = true;
		languagePacks = [ "en-US" "pt-BR" ];
		settings = {
			"privacy.clearOnShutdown_v2.cookiesAndStorage" = false;
			"extensions.autoDisableScopes" = 0;
      "sidebar.verticalTabs" = true;
		};
		profiles.default = {
			extensions.packages = with pkgs.nur.repos.rycee.firefox-addons;
			[
				ublock-origin
				bitwarden
				search-by-image
				clearurls
				privacy-badger
				indie-wiki-buddy
				darkreader
				return-youtube-dislikes
			];
		};
	};

	programs.ssh = {
		enable = true;
		enableDefaultConfig = false;
		settings = {
			"github-personal" = {
				hostname = "github.com";
				user = "git";
				identityFile = "/home/grey/.ssh/id_ed25519_personal";
				identitiesOnly = true;
			};

			"github-work" = {
				hostname = "github.com";
				user = "git";
				identityFile = "/home/grey/.ssh/id_ed25519_work";
				identitiesOnly = true;
			};
		};
	};

	programs.git = {
		enable = true;
		settings = {
			init.defaultBranch = "main";
			push.autoSetupRemote = true;
		};

		includes = [{
			condition = "gitdir:~/work/";
			path = "~/.config/git/work";
		}];
	};

	programs.fish = {
		enable = true;
		shellInit = "hyfetch";
	};

	programs.starship = {
		enable = true;
		enableFishIntegration = true;
	};

	programs.hyfetch = {
		enable = true;
		settings = {
			color_align = { mode = "horizontal"; };
			mode = "rgb";
			backend = "fastfetch";
			pride_month_disable = false;
			preset = "nonbinary";
		};
	};
  
	programs.neovim = {
		enable = true;
		defaultEditor = true;
		viAlias = true;
		vimAlias = true;
		withPython3 = true;
	      
		initLua = ''
		  require("config")
		  require("plugins")
		'';

		extraPackages = with pkgs; [
		  tree-sitter
		  vscode-langservers-extracted
		  nixd
		  nixfmt
		];

    		plugins = with pkgs.vimPlugins; [
		  gruvbox
		  telescope-nvim
		  nvim-treesitter.withAllGrammars
		  nvim-treesitter-parsers.python
		  nvim-treesitter-parsers.nix
		  helm-ls-nvim
		  live-preview-nvim
		  neotest
		  neotest-python
		  nvim-dap
		  nvim-dap-view
		  nvim-dap-python
		  plenary-nvim
		  mini-icons
		  gitsigns-nvim
		  todo-comments-nvim
    		];
	};
}
