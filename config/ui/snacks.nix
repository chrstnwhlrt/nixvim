{ lib, config, pkgs, ... }:
{
  options = {
    snacks.enable = lib.mkEnableOption "Enable snacks module";
  };
  config = lib.mkIf config.snacks.enable {
    # Snacks.explorer uses an OS trash command for recoverable deletes;
    # without one it falls back to permanent rm. trash-cli provides the
    # `trash` binary so file deletion from the explorer is undoable.
    extraPackages = [ pkgs.trash-cli ];

    plugins.snacks = {
      enable = true;
      settings = {
        # Startup dashboard (replaces alpha.nvim).
        dashboard = {
          enabled = true;
          preset = {
            header = ''
               ███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗
               ████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║
               ██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║
               ██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║
               ██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║
               ╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝'';
            # Icons are private-use Nerd Font glyphs (fa-search, seti-new_file,
            # md-text_box, md-file_word_box, oct-file_directory,
            # oct-sign_out). Editing tools can drop them without a trace, as
            # happened in 08fdbe5; compare code points after touching them.
            keys = [
              {
                icon = " ";
                key = "f";
                desc = "Find File";
                action.__raw = "function() Snacks.picker.files() end";
              }
              {
                icon = " ";
                key = "n";
                desc = "New File";
                action = ":ene | startinsert";
              }
              {
                icon = "󰈚 ";
                key = "r";
                desc = "Recent Files";
                action.__raw = "function() Snacks.picker.recent() end";
              }
              {
                icon = "󰈭 ";
                key = "g";
                desc = "Find Word";
                action.__raw = "function() Snacks.picker.grep() end";
              }
              {
                icon = " ";
                key = "s";
                desc = "Browse CWD";
                action = ":e .";
              }
              {
                icon = " ";
                key = "q";
                desc = "Quit Neovim";
                action = ":qa";
              }
            ];
          };
          sections = [
            { section = "header"; }
            { section = "keys"; gap = 1; padding = 1; }
            {
              pane = 2;
              icon = " ";
              title = "Recent Files";
              section = "recent_files";
              indent = 2;
              padding = 1;
            }
            {
              pane = 2;
              icon = " ";
              title = "Projects";
              section = "projects";
              indent = 2;
              padding = 1;
            }
            # NOTE: { section = "startup" } removed — it requires lazy.nvim's
            # `lazy.stats` module which isn't available in a Nix-managed
            # setup (our plugin manager is nixpkgs, not lazy.nvim). Replaced
            # by a minimal timestamp footer.
            {
              text.__raw = ''
                { { "  " .. os.date("%a %d %b %Y · %H:%M"), hl = "footer" } }
              '';
              padding = 1;
            }
          ];
        };

        # Notification stack (replaces noice.nvim); also takes over
        # vim.notify.
        notifier = {
          enabled = true;
          timeout = 3000;
        };

        # vim.ui.input replacement.
        input.enabled = true;

        # Unified picker: backs the dashboard, vim.ui.select, the
        # keymap surface, and the explorer below. Transparency is
        # handled by clearing bg on SnacksPicker* highlights in
        # base16-noctalia.nix (winblend alone doesn't propagate
        # through snacks's layout system).
        picker = {
          enabled = true;
          # Frecency and picker history in SQLite (snacks' intended store)
          # instead of the plain-file fallback; snacks loads the library
          # through LuaJIT's FFI, which finds nothing on NixOS by name.
          db.sqlite3_path = "${pkgs.sqlite.out}/lib/libsqlite3.so";
          # File explorer (replaces nvim-tree). Right-side sidebar
          # ~50 cols wide, follows the focused file, watches the
          # filesystem for external writes.
          sources.explorer = {
            layout = {
              preset = "sidebar";
              layout = {
                position = "right";
                width = 50;
              };
            };
            auto_close = false;
            jump.close = false;
            follow_file = true;
            watch = true;
          };
        };

        # Make :Snacks.explorer take over for `:e <dir>` / netrw, just
        # as nvim-tree.openOnSetupFile did before.
        explorer = {
          enabled = true;
          replace_netrw = true;
        };

        # Misc QoL modules.
        quickfile.enabled = true;
        words = {
          enabled = true;
          debounce = 100;
        };
        # Auto-disable treesitter/LSP for files > 1.5MB to keep editing
        # responsive on huge logs, generated code, minified bundles.
        bigfile = {
          enabled = true;
          notify = true;
          size = 1.5 * 1024 * 1024;
        };

        # Indent guides (replaces indent-blankline.nvim).
        indent = {
          enabled = true;
          char = "│";
          scope = {
            enabled = true;
            char = "│";
          };
          chunk.enabled = false;
          # snacks' default filter already skips every buffer with a
          # buftype (help, dashboard, pickers, Trouble, quickfix).
        };
      };
    };
  };
}
