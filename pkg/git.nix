{
  inputs,
  config,
  pkgs,
  lib,
  ...
}:
let
  shellAbbrs = lib.mkMerge [
    (lib.mkIf config.programs.git.enable {
      ga = "git add";
      gc = "git commit";
      gcl = "git clone";
      gaa = "git add --all";
      gca = "git commit --amend";
      gcf = "git commit --fixup";
      gcm = "git commit --message";
      grb = "git rebase --interactive";
      gcam = "git commit --amend --message";
      grbs = "git rebase --interactive --autosquash";
    })
    (lib.mkIf config.programs.jujutsu.enable {
      jic = "jj git init --colocate";
      ji = "jj git init";
      jcl = "jj git clone";
      jn = "jj new";
      ju = "jj undo";
      jc = "jj commit";
      jd = "jj describe -m";
      js = "jj squash";
      jp = "jj git push";
      jbm = "jj bookmark move main --to @-";
      jbmh = "jj bookmark move main --to @";
    })
  ];

  git = {
    enable = true;
    package = pkgs.gitFull;
    signing = {
      format = "ssh";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "cybardev";
        email = "50134239+cybardev@users.noreply.github.com";
        signingKey = "~/.ssh/id_ed25519.pub";
      };
      init.defaultBranch = "main";
      credential.helper = "store";
      pull.rebase = false;
      gpg.format = "ssh";
      commit.gpgSign = true;
      core.excludesfile =
        (pkgs.writeText "gitignore" ''
          .DS_Store
          .direnv
          .venv
          node_modules
        '').outPath;
    };
  };

  lazygit = {
    inherit (config.programs.git) enable;
    settings = {
      update = {
        method = "never";
        days = 0;
      };
      promptToReturnFromSubprocess = false;
      git = {
        overrideGpg = true;
        diffRenderers = [
          {
            command = "${lib.getExe pkgs.delta} --paging=never --hyperlinks-file-link-format=\"lazygit-edit://{path}:{line}\"";
          }
        ];
      };
      gui = {
        theme = {
          activeBorderColor = [
            "#8ba4b0"
            "bold"
          ];
          inactiveBorderColor = [ "#a6a69c" ];
          optionsTextColor = [ "#8ba4b0" ];
          selectedLineBgColor = [ "#2d4f67" ];
          cherryPickedCommitBgColor = [ "#2d4f67" ];
          cherryPickedCommitFgColor = [ "#a292a3" ];
          unstagedChangesColor = [ "#c4746e" ];
          defaultFgColor = [ "#c5c9c5" ];
          searchingActiveBorderColor = [ "#c4b28a" ];
          authorColors = {
            "*" = "#7fb4ca";
          };
        };
      };
      useHunkModeInDiffView = true;
    };
  };

  jujutsu = {
    enable = false;
    settings = {
      user = { inherit (git.settings.user) name email; };
      remotes = {
        origin.auto-track-bookmarks = "glob:*";
        upstream.auto-track-bookmarks = "main";
      };
      git = {
        executable-path = lib.getExe config.programs.git.package;
        sign-on-push = true;
      };
      signing = {
        behavior = "own";
        backend = "ssh";
        key = git.settings.user.signingKey;
        backends.ssh.program = lib.getExe' pkgs.openssh "ssh-keygen";
      };
      fix.tools = {
        nixfmt = {
          command = [ (lib.getExe pkgs.nixfmt) ];
          patterns = [ "glob:'**/*.nix'" ];
        };
        ruff = {
          command = [
            (lib.getExe pkgs.ruff)
            "-"
            "--stdin-filename=$path"
          ];
          patterns = [ "glob:'**/*.py'" ];
        };
        gofumpt = {
          command = [ (lib.getExe pkgs.gofumpt) ];
          patterns = [ "glob:'**/*.go'" ];
        };
        rustfmt = {
          command = [
            (lib.getExe' pkgs.rustup "rustfmt")
            "--emit"
            "stdout"
            "--edition"
            "2024"
          ];
          patterns = [ "glob:'**/*.rs'" ];
        };
        prettier = {
          command = [
            (lib.getExe pkgs.prettier)
            "--stdin-filepath=$path"
          ];
          patterns = [
            "glob:'**/*.html'"
            "glob:'**/*.css'"
            "glob:'**/*.scss'"
            "glob:'**/*.js'"
            "glob:'**/*.ts'"
            "glob:'**/*.jsx'"
            "glob:'**/*.tsx'"
          ];
        };
      };
      ui = {
        editor = lib.getExe config.programs.helix.package;
        merge-editor = "mergiraf";
      };
      revset-aliases = {
        "immutable_heads()" = lib.concatStringsSep " | " [
          "builtin_immutable_heads()"
          "(trunk().. & ~mine())"
        ];
      };
    };
  };

  jjui = {
    inherit (config.programs.jujutsu) enable;
    configDir = "${config.xdg.configHome}/jjui";
    settings.ui.theme = "base16-kanagawa-dragon";
  };

  delta = {
    enable = true;
    enableGitIntegration = config.programs.git.enable;
    enableJujutsuIntegration = config.programs.jujutsu.enable;
    options = {
      dark = true;
      line-numbers = true;
      syntax-theme = "kanagawa-dragon";
      hyperlinks = true;
    };
  };

  mergiraf = {
    inherit (config.programs.git) enable;
    enableGitIntegration = true;
  };
in
{
  imports = with inputs.cypkgs.modules; [
    git-xet
  ];

  programs = {
    inherit
      git
      lazygit
      jujutsu
      jjui
      delta
      mergiraf
      ;

    fish.shellAbbrs = shellAbbrs;
    nushell.shellAliases = shellAbbrs;
    zsh.zsh-abbr.abbreviations = shellAbbrs;

    git-xet = {
      enable = true;
      concurrency = 3;
    };
  };
}
