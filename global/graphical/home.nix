{
  inputs,
  pkgs,
  stateVersion,
  home,
  lib,
  config,
  ...
}:
let
  inherit (pkgs.stdenv.hostPlatform) system;
in
{
  imports = [
    home
    inputs.nix-index-database.homeModules.nix-index
    ./rice
    ./discord.nix
  ];

  home.username = "devin";
  home.homeDirectory = "/home/devin";

  home.stateVersion = stateVersion;

  home.sessionPath = [ "~/.bun/bin" ];

  home.packages =
    (builtins.map (path: lib.getAttrFromPath (lib.splitString "." path) pkgs) (
      builtins.fromJSON (builtins.readFile ./home-packages.json)
    ))
    ++ (with pkgs; [
      (lib.hiPrio uutils-coreutils-noprefix)
      inputs.zen-browser.packages.${system}.default
    ]);

  home.file = {
    "Pictures/nixos-logo.png" = {
      source = pkgs.fetchurl {
        url = "https://upload.wikimedia.org/wikipedia/commons/thumb/2/28/Nix_snowflake.svg/1200px-Nix_snowflake.svg.png";
        hash = "sha256-C/hhLK73t8ee5EXlkhaCU0UNfqBg5l5DD8YZOIu9rrg=";
      };
    };
    ".cargo/config.toml".source = pkgs.writers.writeTOML "cargo-config.toml" {
      build.rustc-wrapper = lib.getExe pkgs.sccache;
    };
  };

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "Devin Droddy";
        email = "devin@justdeeevin.dev";
      };
      init.defaultBranch = "main";
      pull = {
        rebase = true;
        default = "current";
      };
      push = {
        autoSetupRemote = true;
        default = "current";
        followTags = true;
      };
      core = {
        whitespace = "error";
      };
      rebase = {
        autoStash = true;
        missingCommitsCheck = "warn";
      };
    };
    signing = {
      format = "ssh";
      key = "/home/devin/.ssh/id_ed25519.pub";
      signByDefault = true;
    };
  };

  programs.delta.enable = true;

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "Devin Droddy";
        email = "devin@justdeeevin.dev";
      };
      signing = {
        behavior = "own";
        backend = "ssh";
        key = "/home/devin/.ssh/id_ed25519.pub";
      };
      revsets.log = "all()";
      ui = {
        default-command = "log";
        merge-editor = "diffconflicts";
        diff-editor = [
          "nvim"
          "-c"
          "HunkDiffEditor $left $right $output"
        ];
        diff-instructions = false;
      };

      merge-tools.diffconflicts = {
        program = "nvim";
        merge-args = [
          "-c"
          "let g:jj_diffconflicts_marker_length=$marker_length"
          "-c"
          "JJDiffConflicts"
          "$output"
          "$base"
          "$left"
          "$right"
        ];
        merge-tool-edits-conflict-markers = true;
      };

      lazyjj.keybinds = {
        log_tab = {
          scroll-down = [
            "n"
            "down"
          ];
          scroll-down-half = "shift+n";
          scroll-up = [
            "e"
            "up"
          ];
          scroll-up-half = "shift+e";

          create-new = "ctrl+n";
          create-new-describe = "ctrl+shift+n";
          edit-change = "c";
          edit-change-ignore-immutable = "shift+c";
        };
      };
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      format = "[┌<$all$jj_bookmark$jj_change$jj_metrics$jj_status](bold green)$line_break$character";
      character = {
        success_symbol = "[└>](bold green)";
        error_symbol = "[└>](bold red)";
      };

      git_branch.disabled = true;
      git_commit.disabled = true;
      git_state.disabled = true;
      git_metrics.disabled = true;
      git_status.disabled = true;
    };
  };

  programs.bacon = {
    enable = true;
    settings = {
      keybindings = {
        g = "scroll-to-top";
        j = "scroll-lines(1)";
        k = "scroll-lines(-1)";
        shift-g = "scroll-to-bottom";
        c = "job:clippy";
        d = "job:doc";
      };
      default_job = "clippy";
      jobs = {
        clippy = {
          command = [
            "cargo"
            "clippy"
            "--all-targets"
            "--all-features"
            "--color"
            "always"
          ];
        };
        build = {
          command = [
            "cargo"
            "build"
            "--color"
            "always"
          ];
        };
      };
    };
  };

  programs.fastfetch = {
    enable = true;
    settings = builtins.fromJSON (builtins.readFile ./fastfetch.json);
  };

  programs.obs-studio = {
    enable = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-pipewire-audio-capture
    ];
  };

  programs.nushell = {
    enable = true;
    extraConfig =
      let
        getCompletions =
          cmd: "${pkgs.nu_scripts}/share/nu_scripts/custom-completions/${cmd}/${cmd}-completions.nu";
      in
      # nu
      ''
        # nu_scripts completions
        use ${getCompletions "bat"} *
        use ${getCompletions "cargo"} *
        use ${getCompletions "gh"} *
        use ${getCompletions "git"} *
        use ${getCompletions "jj"} *
        use ${getCompletions "just"} *
        use ${getCompletions "nix"} *
        use ${getCompletions "rg"} *
        use ${getCompletions "ssh"} *
        use ${getCompletions "tldr"} *
        use ${getCompletions "typst"} *
        use ${getCompletions "zoxide"} *

        # nu_scripts commands
        use ${pkgs.nu_scripts}/share/nu_scripts/modules/system *

        # custom commands
        use ${./scripts/to-nix.nu} *
        use ${./scripts/drill-path.nu} *
        use ${./scripts/get-env.nu} *
        use ${./scripts/jj-swap.nu} *
        use ${./scripts/tack-manage-flake.nu} *

        def dev [path?: string] {
          nix develop ($path | default '.') --command nu
        }

        def suspend [] {
          systemctl suspend
          exit
        }

        $env.config.cursor_shape.emacs = "line"
        $env.config.show_banner = false

        if ($env.IN_NIX_SHELL? == null) and $nu.is-interactive {
          fastfetch
        }
      '';
    shellAliases = {
      cd = "z";
      rm = "${lib.getExe pkgs.rip2} --graveyard ${config.home.homeDirectory}/.graveyard";
      shutdown = "shutdown now";
      "to nix" = "to nix -f ${lib.getExe pkgs.nixfmt}";
      jji = "jj --ignore-immutable";
      warp = "warp-cli";
      "jj gic" = "jj git init --colocate";
    };
    loadSessionVariables = true;
  };

  programs.zoxide.enable = true;

  programs.nix-index-database.comma.enable = true;

  programs.ghostty = {
    enable = true;
    settings = {
      theme = "Oxocarbon";

      font-family = "Monaspace Neon";
      font-feature = [
        "calt"
        "ss01"
        "ss02"
        "ss03"
        "ss04"
        "ss05"
        "ss07"
        "ss08"
        "ss09"
        "liga"
      ];

      window-decoration = false;

      mouse-hide-while-typing = true;

      background-opacity = 0.5;
      background-blur-radius = 20;

      auto-update = "off";
      keybind = [
        "ctrl+shift+n=unbind"
        "ctrl+enter=unbind"
      ];
      custom-shader =
        let
          cursor-shaders = pkgs.fetchFromGitHub {
            owner = "sahaj-b";
            repo = "cursor-shaders";
            rev = "9ad9158a93c0de0c045e1c6b27df37da698bc8af";
            hash = "sha256-TnoQvptwjs6P5/JfJO1CR3yhCfCcaw5wvPr5oEhn4Ho=";
          };
          cursor-shaders-custom = pkgs.applyPatches {
            src = cursor-shaders;
            patches = [ ./cursor-shaders-custom.patch ];
          };
        in
        [
          (cursor-shaders-custom + "/ghostty/cursor_warp.glsl")
          (cursor-shaders-custom + "/ghostty/ripple_cursor.glsl")
        ];
      custom-shader-animation = "always";
    };
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.btop = {
    enable = true;
    themes.oxocarbon = pkgs.fetchurl {
      url = "https://gist.githubusercontent.com/skym-t/cf8561cb130e3ca859f8a5471014e933/raw/c9e0f235c4148551f3dcf924d0a0abf6d76a1934/oxocarbon_dark.theme";
      hash = "sha256-D290uqP4GmM94nXYeoj2mRaXIPoQDoihe4CMeBBHRn0=";
    };
    settings = {
      color_theme = "oxocarbon";
      theme_background = false;
      update_ms = 100;
    };
  };

  home.file.".XCompose".text = ''
    include "%L"
    <Multi_key> <e> <h> : "¯\\_(ツ)_/¯" # SHRUG
    <Multi_key> <o> <h> <m> : "Ω" # CAPITAL OMEGA
    <Multi_key> <p> <i> : "π" # PI
    <Multi_key> <0> <space> : "​" # ZERO WIDTH SPACE
  '';
}
