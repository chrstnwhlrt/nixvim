{ lib, config, pkgs, ... }:
{
  options = {
    lsp-nvim.enable = lib.mkEnableOption "Enable lsp-nvim module";
  };
  config = lib.mkIf config.lsp-nvim.enable {
    plugins = {
      lsp = {
        enable = true;
        servers = {
          clangd = {
            enable = true;
          };
          lua_ls = {
            enable = true;
            extraOptions = {
              settings = {
                Lua = {
                  completion = {
                    callSnippet = "Replace";
                  };
                  diagnostics = {
                    globals = [ "vim" ];
                  };
                  # lazydev manages the workspace libraries; no prompts about
                  # "configuring the environment" for third-party code
                  workspace = {
                    checkThirdParty = false;
                  };
                  hint = {
                    enable = true;
                  };
                };
              };
            };
          };
          nixd = {
            enable = true;
          };
          # Needs arduino-cli's config file ~/.arduino15/arduino-cli.yaml
          # (create it once with `arduino-cli config init`, see README) and
          # the board package installed. The server finds that file itself
          # and exits right away when it is missing. Passing -cli-config
          # explicitly would keep it running instead, and arduino-cli would
          # then download ~90 MB into ~/.arduino15 on opening any .ino file.
          # The board per sketch comes from its sketch.yaml (`arduino-cli
          # board attach -b <fqbn> sketch`); deliberately no global -fqbn,
          # which would override sketch.yaml. arduino-cli itself comes from
          # the host (shared/dev.nix).
          # Semantic tokens must not be advertised: clangd then sends
          # workspace/semanticTokens/refresh, which crashes the server's Go
          # LSP library. lspconfig disables them, but nixvim's own
          # capabilities would override that, so set them explicitly.
          # CLANGD_FLAGS: the server passes `-query-driver` (one dash) to
          # clangd, but nixpkgs' clangd wrapper only recognises
          # `--query-driver` and otherwise exports the Nix gcc's include
          # paths, which the ESP32 cross compiler then reports to clangd
          # ("no matching member function for call to 'println'"). clangd
          # and the wrapper both read CLANGD_FLAGS.
          arduino_language_server = {
            enable = true;
            extraOptions = {
              cmd_env.__raw = ''
                { CLANGD_FLAGS = '--query-driver=' .. vim.fs.joinpath(vim.env.HOME, '.arduino15', 'packages', '**') }
              '';
              capabilities.__raw = ''
                (function()
                  local caps = require('blink-cmp').get_lsp_capabilities(vim.lsp.protocol.make_client_capabilities())
                  caps.textDocument.semanticTokens = vim.NIL
                  caps.workspace.semanticTokens = vim.NIL
                  return caps
                end)()
              '';
            };
          };
          bashls = {
            enable = true;
          };
          cssls = {
            enable = true;
          };
          dockerls = {
            enable = true;
          };
          # `go` comes from the host or the project's devshell, as cargo
          # and rustc do for rust-analyzer below (see dependencies.go).
          gopls = {
            enable = true;
          };
          html = {
            enable = true;
          };
          # The java-debug bundle adds the vscode.java.startDebugSession
          # command that the `java` DAP adapter in dap/nvim-dap.nix uses.
          # The jar name carries its own version, hence the glob.
          jdtls = {
            enable = true;
            extraOptions.init_options.bundles.__raw = ''
              vim.fn.glob("${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server/com.microsoft.java.debug.plugin-*.jar", true, true)
            '';
          };
          # + json.openapi, so OpenAPI specs keep their SchemaStore validation
          # (see vacuum below). Default list from nvim-lspconfig.
          jsonls = {
            enable = true;
            filetypes = [
              "json"
              "jsonc"
              "json.openapi"
            ];
          };
          # Upstream (fwcd) is deprecated in favour of JetBrains' official
          # kotlin-lsp, which is not packaged in nixpkgs yet. Switch to
          # servers.kotlin_lsp once pkgs.kotlin-lsp lands.
          #
          # nvim-lspconfig computes `storagePath` once, from the directory
          # Neovim happened to be in when the config was loaded. Without a
          # Gradle/Maven file there it sends `{}`, which arrives as a JSON
          # array and kills the server during initialize. Set it per client
          # from the actual project root (cache dir for loose .kt files).
          kotlin_language_server = {
            enable = true;
            extraOptions.before_init.__raw = ''
              function(params, config)
                local dir = config.root_dir
                if not dir then
                  dir = vim.fn.stdpath('cache') .. '/kotlin-language-server'
                  vim.fn.mkdir(dir, 'p')
                end
                params.initializationOptions = { storagePath = dir }
              end
            '';
          };
          lemminx = {
            enable = true;
          };
          # Marksman flags links to subfolder .md files as "broken" on cold
          # start (lazy index), although mkdnflow opens them fine. Drop its
          # diagnostics at the source (marksman only pushes them), so
          # neither the buffer nor lualine, bufferline, Trouble or ]d/[d
          # see them. Completion, references and hover stay active.
          marksman = {
            enable = true;
            extraOptions.handlers."textDocument/publishDiagnostics".__raw = "function() end";
          };
          taplo = {
            enable = true;
          };
          # OpenAPI/Swagger linter. It only attaches to the filetypes
          # yaml.openapi / json.openapi, which Neovim never sets by itself;
          # the content-based detection in extraConfigLuaPre below does.
          vacuum = {
            enable = true;
          };
          zls = {
            enable = true;
          };
          # vtsls wraps the official VSCode TypeScript language service and
          # has replaced ts_ls as the de-facto standard. Inlay-hint options
          # use the VSCode schema — translated 1:1 from the previous ts_ls
          # includeInlay* flags (the suppress* options invert the old
          # include*WhenMatchesName semantics).
          vtsls =
            let
              inlayHints = {
                parameterNames = {
                  enabled = "all";
                  suppressWhenArgumentMatchesName = false;
                };
                parameterTypes.enabled = true;
                variableTypes = {
                  enabled = true;
                  suppressWhenTypeMatchesName = false;
                };
                propertyDeclarationTypes.enabled = true;
                functionLikeReturnTypes.enabled = true;
                enumMemberValues.enabled = true;
              };
            in
            {
              enable = true;
              extraOptions.settings = {
                typescript.inlayHints = inlayHints;
                javascript.inlayHints = inlayHints;
              };
            };
          eslint = {
            enable = true;
          };
          # Maintained community fork of pyright with extra features and
          # saner defaults; pairs with ruff below the same way pyright did.
          basedpyright = {
            enable = true;
          };
          ruff = {
            enable = true;
          };
          # + yaml.openapi, so OpenAPI specs keep their SchemaStore validation
          # (see vacuum above). Default list from nvim-lspconfig.
          yamlls = {
            enable = true;
            filetypes = [
              "yaml"
              "yaml.docker-compose"
              "yaml.gitlab"
              "yaml.helm-values"
              "yaml.openapi"
            ];
          };
          nushell = {
            enable = true;
          };
          # cargo/rustc come from the host or the project's devshell, not
          # from this wrapper: nixvim prepends its PATH entries, so a
          # bundled toolchain would shadow a pinned devshell toolchain and
          # make rust-analyzer build with a different compiler than the
          # terminal (invalidating target/ on every switch).
          rust_analyzer = {
            enable = true;
            installCargo = false;
            installRustc = false;
            settings = {
              checkOnSave = true;
              check = {
                command = "clippy";
              };
              procMacro = {
                enable = true;
              };
            };
          };
        };
        keymaps = {
          silent = true;
          lspBuf = {
            gd = {
              action = "definition";
              desc = "Goto Definition";
            };
            # `gr` waits 'timeoutlen' (200 ms) because Neovim's own
            # grn/gra/grr/gri/grt/grx start with it. Deliberately no
            # `nowait`: that would fire `gr` at once and run the next letter
            # as a normal command (grx -> references + delete a char).
            gr = {
              action = "references";
              desc = "Goto References";
            };
            gD = {
              action = "declaration";
              desc = "Goto Declaration";
            };
            gI = {
              action = "implementation";
              desc = "Goto Implementation";
            };
            gT = {
              action = "type_definition";
              desc = "Type Definition";
            };
            K = {
              action = "hover";
              desc = "Hover";
            };
            "<leader>cw" = {
              action = "workspace_symbol";
              desc = "Workspace Symbol";
            };
            "<leader>cr" = {
              action = "rename";
              desc = "Rename";
            };
            # In Visual mode the selection is the range, which range actions
            # such as "Extract function" need.
            "<leader>ca" = {
              action = "code_action";
              desc = "Code Action";
              mode = [
                "n"
                "x"
              ];
            };
          };
          # ]d / [d are Neovim defaults (vim.diagnostic.jump); the float
          # they used to open comes from diagnostic.settings.jump below.
          diagnostic = {
            "<leader>cd" = {
              action = "open_float";
              desc = "Line Diagnostics";
            };
          };
        };
        # Inlay hints stay off by default (nixvim's lsp.inlayHints.enable
        # defaults to false); <leader>uh toggles them globally.
      };
    };

    # gopls would pull in nixpkgs' Go and put it first on the wrapper's
    # PATH, so gopls, :!go and :terminal inside Neovim would use another
    # Go than the project's devshell (or the host's) outside of it.
    dependencies.go.enable = false;

    # OpenAPI/Swagger specs get the compound filetypes vacuum attaches to
    # (yaml.openapi, json.openapi), detected by a top-level `openapi` or
    # `swagger` key in the first 40 lines. Every other yaml/json file keeps
    # its plain filetype: returning nil falls through to the normal
    # detection. Treesitter (yaml/json parser) and conform (prettierd) work
    # on the compound filetypes unchanged.
    extraConfigLuaPre = ''
      do
        local function head(bufnr)
          return vim.api.nvim_buf_get_lines(bufnr, 0, 40, false)
        end
        -- YAML: a top-level key starts in column 0.
        local function yaml_spec(_, bufnr)
          for _, line in ipairs(head(bufnr)) do
            if line:find('^openapi%s*:') or line:find('^swagger%s*:') then
              return 'yaml.openapi'
            end
          end
        end
        -- JSON: a top-level key is indented like the file's first key, so
        -- a package.json script named "openapi" does not make a spec.
        local function json_spec(_, bufnr)
          local top
          for _, line in ipairs(head(bufnr)) do
            local indent, key = line:match('^(%s*){?%s*"([^"]+)"%s*:')
            if key then
              top = top or indent
              if indent == top and (key == 'openapi' or key == 'swagger') then
                return 'json.openapi'
              end
            end
          end
        end
        vim.filetype.add({
          pattern = {
            ['.*%.ya?ml'] = { yaml_spec, { priority = 10 } },
            ['.*%.json'] = { json_spec, { priority = 10 } },
          },
        })
      end
    '';

    # Diagnostics look as in the LazyVim port: the message at the end of
    # the line (Neovim 0.11 turned virtual_text off by default, and this
    # config had followed that silently), errors before warnings when a
    # line has several, Nerd Font signs (fa-times_circle, fa-warning,
    # fa-lightbulb_o, fa-info_circle; private-use glyphs, compare code
    # points after editing them).
    diagnostic.settings = {
      underline = true;
      update_in_insert = false;
      virtual_text = {
        spacing = 4;
        source = "if_many";
        prefix = "●";
      };
      severity_sort = true;
      signs.text.__raw = ''
        {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.HINT] = " ",
          [vim.diagnostic.severity.INFO] = " ",
        }
      '';
      # Show the diagnostic under the cursor after ]d / [d, like the old
      # vim.diagnostic.goto_next() did (`jump.float` is deprecated).
      jump.on_jump.__raw = ''
        function(_, bufnr)
          vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
        end
      '';
    };
  };
}
