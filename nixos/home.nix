{ config, pkgs, inputs, lib, nur, ... }:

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
		vimAlias = true;
		withPython3 = true;
		extraPackages = with pkgs; [
			lua-language-server
			stylua
			ripgrep
		];

		plugins = with pkgs.vimPlugins; [
			lazy-nvim
		];

		initLua =
      			let
        		plugins = with pkgs.vimPlugins; [
          		# LazyVim
          		LazyVim
          		bufferline-nvim
          		cmp-buffer
          		cmp-nvim-lsp
          		cmp-path
          		cmp_luasnip
          		conform-nvim
          		dashboard-nvim
          		dressing-nvim
          		flash-nvim
          		friendly-snippets
          		gitsigns-nvim
          		indent-blankline-nvim
          		lualine-nvim
          		neo-tree-nvim
          		neoconf-nvim
          		neodev-nvim
          		noice-nvim
          		nui-nvim
          		nvim-cmp
          		nvim-lint
          		nvim-lspconfig
          		nvim-notify
          		nvim-spectre
          		nvim-treesitter
          		nvim-treesitter-context
          		nvim-treesitter-textobjects
          		nvim-ts-autotag
          		nvim-ts-context-commentstring
          		nvim-web-devicons
          		persistence-nvim
          		plenary-nvim
          		telescope-fzf-native-nvim
          		telescope-nvim
          		todo-comments-nvim
          		tokyonight-nvim
          		trouble-nvim
          		vim-illuminate
          		vim-startuptime
          		which-key-nvim
          		{ name = "LuaSnip"; path = luasnip; }
          		{ name = "catppuccin"; path = catppuccin-nvim; }
          		{ name = "mini.ai"; path = mini-nvim; }
          		{ name = "mini.bufremove"; path = mini-nvim; }
          		{ name = "mini.comment"; path = mini-nvim; }
          		{ name = "mini.indentscope"; path = mini-nvim; }
          		{ name = "mini.pairs"; path = mini-nvim; }
          		{ name = "mini.surround"; path = mini-nvim; }
        	];

        mkEntryFromDrv = drv:
        if lib.isDerivation drv then
            		{ name = "${lib.getName drv}"; path = drv; }
          	else
            		drv;
        	lazyPath = pkgs.linkFarm "lazy-plugins" (builtins.map mkEntryFromDrv plugins);
      	in
      	''
        require("lazy").setup({
        	defaults = {
        		lazy = true,
        	},
        	dev = {
        		-- reuse files from pkgs.vimPlugins.*
        		path = "${lazyPath}",
        		patterns = { "" },
        		-- fallback to download
        		fallback = true,
        	},
          	spec = {
            		{ "LazyVim/LazyVim", import = "lazyvim.plugins" },
            		-- The following configs are needed for fixing lazyvim on nix
            		-- force enable telescope-fzf-native.nvim
            		{ "nvim-telescope/telescope-fzf-native.nvim", enabled = true },
            		-- disable mason.nvim, use programs.neovim.extraPackages
            		{ "williamboman/mason-lspconfig.nvim", enabled = false },
            		{ "williamboman/mason.nvim", enabled = false },
            		-- import/override with your plugins
            		{ import = "plugins" },
            		-- treesitter handled by xdg.configFile."nvim/parser", put this line at the end of spec to clear ensure_installed
            		{ "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = {} } },
          	},
        	})
      	'';
	};

  	# https://github.com/nvim-treesitter/nvim-treesitter#i-get-query-error-invalid-node-type-at-position
  	xdg.configFile."nvim/parser".source =
    		let
      			parsers = pkgs.symlinkJoin {
        		name = "treesitter-parsers";
        		paths = (pkgs.vimPlugins.nvim-treesitter.withPlugins (plugins: with plugins; [
          			c
          			lua
        		])).dependencies;
      			};
    		in
    			"${parsers}/parser";
}
