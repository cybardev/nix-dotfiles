{ lib, pkgs, ... }:
{
  home.sessionVariables.OMLX_API_KEY = "placeholder";

  programs.zed-editor = {
    enable = true;
    extensions = [
      "clojure"
      "csharp"
      "dart"
      "dockerfile"
      "flutter-snippets"
      "git-firefly"
      "html"
      "html-snippets"
      "java"
      "java-debug"
      "javascript-snippets"
      "kanagawa-themes"
      "lua"
      "mcp-server-context7"
      "nix"
      "postgres-context-server"
      "pyrefly"
      "scss"
      "sql"
      "terraform"
      "toml"
      "typst"
      "warp-one-dark"
      "xml"
      "zed-docker-compose"
      "zed-mcp-server-supabase"
    ];
    userSettings = {
      auto_update = false;
      telemetry = {
        diagnostics = false;
        metrics = false;
      };
      edit_predictions = {
        mode = "subtle";
        provider = "none";
        # provider = "open_ai_compatible_api";
        # open_ai_compatible_api = {
        #   api_url = "http://localhost:1234/v1/completions";
        #   model = "tongrow/MLX-Qwopus3.5-9B-Coder-oQ4-fp16-mtp";
        #   prompt_format = "qwen";
        #   max_output_tokens = 512;
        # };
      };
      theme = {
        mode = "dark";
        dark = "Kanagawa Dragon";
        light = "Kanagawa Lotus";
      };
      ui_font_size = 20;
      buffer_font_size = 16;
      buffer_font_family = "CaskaydiaCove Nerd Font";
      autosave.after_delay.milliseconds = 1000;
      format_on_save = "modifications_if_available";

      vim_mode = true;
      helix_mode = true;
      cursor_blink = false;
      vim = {
        toggle_relative_line_numbers = true;
      };
      terminal = {
        dock = "right";
        font_size = 16;
        font_family = "CaskaydiaCove Nerd Font";
      };
      calls = {
        mute_on_join = true;
      };

      minimap = {
        show = "auto";
        thumb = "hover";
      };

      prettier = {
        tabWidth = 2;
        singleQuote = false;
      };

      languages = {
        Nix = {
          language_servers = [
            "nib"
            "!nixd"
            "!nil"
          ];
        };
        Python = {
          language_servers = [
            "pyrefly"
            "!pyright"
            "!pylsp"
          ];
        };
      };

      lsp = {
        nixd.settings = {
          formatting = {
            command = [ "nixfmt" ];
          };
          diagnostics = {
            ignored = [ "sema-extra-with" ];
          };
        };
        rust-analyzer = {
          initialization_options = {
            check = {
              command = "clippy";
            };
          };
        };
        tinymist.settings = {
          exportPdf = "onSave";
          outputPath = "$root/_preview/$name";
          formatterMode = "typstyle";
        };
        jdtls.settings = {
          java_home = pkgs.zulu;
          lombok_support = true;
          jdk_auto_download = false;
          check_updates = "never";
          jdtls_launcher = lib.getExe pkgs.jdt-language-server;
          lombok_jar = "${pkgs.lombok}/share/java/lombok.jar";
        };
      };

      context_servers = {
        mcp-server-context7 = {
          enabled = true;
          settings = { };
        };
        postgres-context-server = {
          enabled = false;
          settings = {
            database_url = "http://localhost:54322";
          };
        };
      };

      language_models = {
        openai_compatible.omlx = {
          api_url = "http://localhost:1234/v1";
          available_models = [
            {
              name = "tongrow/MLX-Qwopus3.5-9B-Coder-oQ4-fp16-mtp";
              display_name = "Clod";
              max_tokens = 262144;
              capabilities = {
                tools = true;
                images = false;
                parallel_tool_calls = false;
                prompt_cache_key = false;
                chat_completions = true;
              };
            }
          ];
        };
      };

      agent = {
        enabled = true;
        enable_feedback = false;
        default_model = {
          provider = "openrouter";
          model = "deepseek/deepseek-flash-latest";
        };
        # default_model = {
        #   provider = "omlx";
        #   model = "tongrow/MLX-Qwopus3.5-9B-Coder-oQ4-fp16-mtp";
        # };
        default_profile = "create";
        profiles = {
          create = {
            name = "Create";
            enable_all_context_servers = true;
            tools = {
              copy_path = true;
              create_directory = true;
              delete_path = true;
              diagnostics = true;
              edit_file = true;
              fetch = true;
              find_path = true;
              grep = true;
              list_directory = true;
              move_path = true;
              now = true;
              open = true;
              project_notifications = true;
              read_file = true;
              search_web = true;
              terminal = true;
              thinking = true;
            };
          };
        };
      };
    };
    userKeymaps = [
      {
        context = "Workspace";
        bindings = {
          "secondary-`" = "terminal_panel::Toggle";
          "secondary-b" = "workspace::ToggleRightDock";
          "secondary-alt-b" = "workspace::ToggleLeftDock";
          "secondary-alt-o" = "agent::ToggleFocus";
          "secondary-shift-f" = "workspace::FormatAndSave";
        };
      }
    ];
  };
}
