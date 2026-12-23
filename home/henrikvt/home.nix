{
  pkgs,
  inputs,
  homeCfg,
  lib,
  unstable,
  config,
  ...
}: {
  imports =
    [
      inputs.nixvim.homeModules.nixvim
      inputs.catppuccin.homeModules.catppuccin
    ]
    ++ homeCfg.extraModules;

  home = {
    packages = with pkgs;
      [
        q

        trippy
        jq
        git-lfs
        fd
        iperf3
        magic-wormhole-rs
        python3
        mprocs
        dust
        xh
        entr
        comma
        jless
        lazyjournal
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.overlay
      ]
      ++ lib.optionals homeCfg.client [
        imagemagick
        tokei
        websocat
        ffmpeg
        presenterm
        nyancat
        moon-buggy
        sl
        hyperfine
        glab
        cowsay
        lolcat
        ninvaders
        fortune
        longcat
        numbat
        glow
        github-copilot-cli
        unstable.opencode
        cursor-cli
        unstable.stax
      ];

    shellAliases = {
      cat = "${pkgs.bat}/bin/bat -p";
      lzg = "lazygit";
      gib = "git pull";
      nixsize = "${pkgs.diskus}/bin/diskus /nix/store";
      sude = "sudo -E";
      qwr = "${pkgs.q}/bin/q -w -R";
      zq = "zoxide query";
    };

    sessionVariables = {
      EDITOR = "nvim";
    };
  };

  programs = {
    # Prefer post-quantum hybrid KEX; "^" places these at the head of the default list.
    ssh = {
      enable = true;

      # home-manager is retiring its implicit defaults; these are the same
      # values, set explicitly
      enableDefaultConfig = false;
      settings."*" = {
        ForwardAgent = false;
        AddKeysToAgent = "no";
        Compression = false;
        ServerAliveInterval = 0;
        ServerAliveCountMax = 3;
        HashKnownHosts = false;
        UserKnownHostsFile = "~/.ssh/known_hosts";
        ControlMaster = "no";
        ControlPath = "~/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
      };

      extraConfig = ''
        Host *
          KexAlgorithms ^mlkem768x25519-sha256,sntrup761x25519-sha512
      '';
    };

    zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      autocd = true;
      syntaxHighlighting.enable = true;
      autosuggestion.enable = true;
      enableCompletion = true;
      enableVteIntegration = true;
      historySubstringSearch.enable = true;

      history = {
        size = 12000;
        expireDuplicatesFirst = true;
        extended = true;
        ignoreDups = true;
      };

      oh-my-zsh = {
        enable = true;
        theme = "josh";
        plugins = [
          "git"
          "common-aliases"
          "sudo"
          "command-not-found"
          "vscode"
          "nvm"
          "tailscale"
          "bun"
          "fnm"
          "fzf"
          "zoxide"
          "grc"
          "lol"
        ];
      };

      zplug = {
        enable = true;
        plugins = [
          {
            name = "djui/alias-tips";
          }
          {
            name = "hlissner/zsh-autopair";
          }
        ];
      };

      profileExtra = builtins.readFile ./zprofile.zsh;
      initContent = builtins.readFile ./zshrc.zsh;
    };

    # Prompt
    starship = {
      enable = true;
      settings = let
        startblock = "$username$hostname$directory$git_branch$git_state$git_status";
        languages = "$bun$deno$nodejs$elixir$erlang$gleam$java$kotlin$scala$gradle$golang$python$rust$zig";
        promptline = "$sudo$cmd_duration$line_break$battery$time$status$shell$character";
      in {
        format = lib.strings.concatStrings [
          startblock
          languages
          promptline
        ];
        command_timeout = 2 * 1000;
        # Prompt section configs
        bun = {
          detect_files = ["bun.lock" "bun.lockb" "bunfig.toml"];
          style = "bold white";
        };
        rust = {
          style = "bold #CE412B";
        };
        java = {
          style = "bold red";
        };
        nodejs = {
          detect_files = ["package.json" "!bun.lock" "!bun.lockb"];
        };
        sudo = {
          disabled = false;
        };
        nix_shell = {
          disabled = false;
        };
      };
    };

    ghostty = {
      enable = lib.mkDefault true;
      settings = {
        window-inherit-font-size = false;
        shell-integration = "zsh";
        theme = "Catppuccin Mocha";
        window-inherit-working-directory = true;
        working-directory = "home";
        term = "xterm-256color";
      };
    };

    # Shell-integrated tools
    zoxide.enable = true;
    fzf.enable = true;
    pay-respects.enable = true;
    dircolors.enable = true;
    btop = {
      enable = true;
      settings = {
        update_ms = 500;
      };
    };
    atuin = {
      enable = false;
      flags = ["--disable-up-arrow"];
    };
    nix-index.enable = true;
    zellij.enable = true;

    direnv = {
      enable = homeCfg.client;
      nix-direnv.enable = true;
      config.
        global = {
        disable_stdin = true;
        hide_env_diff = true;
        load_dotenv = true;
        strict_env = true;
      };
    };
    eza = {
      enable = true;
      git = true;
      icons = "auto";
      colors = "always";
    };

    # Other tools
    git = {
      enable = true;
      lfs.enable = true;
      settings = {
        user = {
          name = "Henrik VT";
          email = "commits@henrikvt.com";
        };
        alias = {
          a = "add";
          ua = "reset HEAD";
          p = "push";
          c = "commit";
          b = "branch";
          co = "checkout";
          cb = "checkout -b";
          sw = "switch";
          swc = "switch -c";
          ap = "add -p";
          ca = "commit -a";
          cm = "commit -m";
          cam = "commit -am";
          amend = "commit --amend";
          s = "status -sb";
          l = "log --all --graph --decorate --oneline";
        };

        init.defaultBranch = "main";
        color.ui = "auto";
        color.diff = {
          meta = "white bold";
          frag = "cyan bold";
          old = "red bold";
          new = "green bold";
        };

        core = {
          editor = "vim";
          excludesfile = "~/.gitignore";
          attributesfile = "~/.gitattributes";
          ignorecase = false;
          compression = 0;
        };
        push = {
          autoSetupRemote = true;
          default = "current";
        };
        pull.rebase = false;
        protocol.file.allow = "always";
        rerere.enabled = true;
      };
    };
    delta = {
      enable = true;
      enableGitIntegration = true;
    };
    lazygit = {
      enable = true;
      settings = {
        git = {
          pagers = [{pager = "delta --dark --paging=never --color-only";}];
          overrideGpg = true;
        };
      };
    };

    ripgrep.enable = true;
    ripgrep-all.enable = true;

    bat.enable = true;
    fd.enable = true;
    fastfetch.enable = true;

    gh = {
      enable = homeCfg.client;
      settings.git_protocol = "ssh";
    };
    gh-dash.enable = homeCfg.ghDash;

    nixvim = import ./nixvim.nix {
      inherit pkgs;
      inherit homeCfg;
      inherit lib;
    };

    yazi = {
      enable = true;
      settings.
        manager = {
        show_hidden = false;
        sort_by = "alphabetical";
        sort_dir_first = true;
      };

      shellWrapperName = "y";
    };

    tealdeer = {
      enable = true;
      settings = {
        cache_dir = "$HOME/.cache/tealdeer";
        cache_size = 100;
        cache_timeout = 604800;
        color = "auto";
        format = "markdown";
        pager = "less -R";
      };
    };

    alacritty = lib.mkIf homeCfg.client {
      enable = true;
      settings = {
        window = {
          startup_mode = "Maximized";
          dynamic_title = true;
        };
      };
    };
  };

  # IFD issues - #5
  catppuccin = {
    enable = homeCfg.client;
    flavor = "mocha";
    lazygit.enable = homeCfg.client;
  };

  xdg = {
    enable = true;
    configFile = {
      "trippy.toml" = {
        enable = true;
        source = ./trippy.toml;
      };
    };
  };

  # ======================== DO NOT CHANGE THIS ========================
  home.stateVersion = "24.11";
  # ======================== DO NOT CHANGE THIS ========================
}
