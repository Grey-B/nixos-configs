{ config, pkgs, inputs, lib, nur, lazyvim, ... }:

{
	imports = [ inputs.nixvim.homeModules.nixvim ];
	
	home.username = "grey";
	home.homeDirectory = "/home/grey";
	home.stateVersion = "26.05";

	home.packages = with pkgs; [
    discord
    # Desktop
		awww
		wl-clipboard
		wl-clip-persist
		cliphist
		swaylock
		rofi
		quickshell
		inputs.qml-niri.packages.${pkgs.stdenv.hostPlatform.system}.qml-niri
		kitty
    nautilus
    # CLI
    cava
    cbonsai
    unimatrix
    mpc
    astroterm
    # Extra
    audacity
    obs-studio
    openai-whisper
    ffmpeg
    kdePackages.qt5compat
    # Minecraft
    openjdk25
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.freesmlauncher
	];

	home.file = {
		"Pictures/Wallpapers/".source = "${inputs.nixos-configs}/wallpapers";
    "Music/".source = "${inputs.nixos-configs}/music";
		".config/quickshell/".source = "${inputs.nixos-configs}/quickshell";
		".config/rofi/type-4/".source = "${inputs.nixos-configs}/rofi";
		".config/swaylock/".source = "${inputs.nixos-configs}/swaylock";
		".config/fastfetch/".source = "${inputs.nixos-configs}/fastfetch";
    		".config/kitty/".source = "${inputs.nixos-configs}/kitty";
    		".config/niri/".source = "${inputs.nixos-configs}/niri";
	};

	services = {
		hyprsunset.enable = true;
		wl-clip-persist.enable = true;
		cliphist.enable = true;
    mpd = {
        enable = true;
        musicDirectory = "/home/grey/Music/";
      };

      ollama = {
	enable = true;
	package = pkgs.ollama-cpu;
	loadModels = [ "qwen3.5:2b" ];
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
		presets = [ "catppuccin-powerline" ];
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
  
	programs.nixvim = {
		enable = true;
		colorschemes.gruvbox-baby = {
			enable = true;
			settings = {
				transparent_mode = 1;
			};
		};
		viAlias = true;
		vimAlias = true;
		withPython3 = true;
		
		# Plugins
		plugins = {
			lsp.enable = true;
			mini-icons.enable = true;
			comfy-line-numbers.enable = true;
			telescope.enable = true;
			yanky.enable = true;
			treesitter.enable = true;
		};
		lsp.servers = {
			nixd.enable = true;
			pyslp.enable = true;
		};

		# Extra
		extraPackages = with pkgs; [
			luaPackages.tree-sitter-cli
			ripgrep
			fd
		];
	};
}
