{ lib, config, ... }:
{
  options = {
    blink-cmp.enable = lib.mkEnableOption "Enable blink.cmp completion engine";
  };
  config = lib.mkIf config.blink-cmp.enable {
    plugins.blink-cmp = {
      enable = true;
      settings = {
        # Disable blink entirely in markdown buffers: no auto-popup, no
        # ghost text, no manual <C-Space> trigger, no sources. Keeps prose
        # and notes free of any completion UI. Every other filetype uses
        # the normal auto-show + ghost-text configured below.
        enabled.__raw = ''function() return vim.bo.filetype ~= "markdown" end'';

        # Explicit mappings (preset=none) so every binding is accounted for.
        # Preserves the full nvim-cmp keymap surface of the old config.
        keymap = {
          preset = "none";
          "<C-j>" = [ "select_next" "fallback" ];
          "<C-k>" = [ "select_prev" "fallback" ];
          "<C-n>" = [ "select_next" "fallback" ];
          "<C-p>" = [ "select_prev" "fallback" ];
          "<Tab>" = [ "select_next" "snippet_forward" "fallback" ];
          "<S-Tab>" = [ "select_prev" "snippet_backward" "fallback" ];
          "<C-e>" = [ "hide" "fallback" ];
          "<C-f>" = [ "scroll_documentation_down" "fallback" ];
          "<C-b>" = [ "scroll_documentation_up" "fallback" ];
          "<C-Space>" = [ "show" "show_documentation" "hide_documentation" ];
          "<CR>" = [ "accept" "fallback" ];
        };

        # Snippets: blink's default preset expands with Neovim's own
        # vim.snippet and finds friendly-snippets (enabled in
        # config/snippets/) on the runtimepath by itself.

        # Rust fuzzy matcher — the main performance win over nvim-cmp.
        fuzzy.implementation = "prefer_rust_with_warning";

        completion = {
          # markdown is silenced by the buffer-level `enabled` gate above,
          # so these stay unconditionally on for every other filetype.
          ghost_text.enabled = true;
          accept.auto_brackets.enabled = true;

          menu = {
            auto_show = true;
            border = "rounded";
            draw = {
              columns = [
                { __unkeyed-1 = "kind_icon"; }
                {
                  __unkeyed-1 = "label";
                  __unkeyed-2 = "label_description";
                  gap = 1;
                }
              ];
            };
          };

          documentation = {
            auto_show = true;
            auto_show_delay_ms = 200;
            window.border = "rounded";
          };

          list.max_items = 30;
        };

        sources = {
          default = [ "lsp" "path" "snippets" "buffer" ];
          providers = {
            buffer.min_keyword_length = 5;
            path.min_keyword_length = 3;
            snippets.min_keyword_length = 3;
          };
        };

        # Cmdline completion (subsumes cmp.setup.cmdline for / ? :). The menu
        # opens by itself, so it must not get in the way of typing (same as
        # in the LazyVim port): nothing is preselected, otherwise <Tab> took
        # the second entry, and <Left>/<Right> move the cursor instead of
        # replacing the command with a menu entry.
        cmdline = {
          enabled = true;
          keymap = {
            preset = "cmdline";
            "<Left>" = false;
            "<Right>" = false;
          };
          completion = {
            list.selection.preselect = false;
            menu.auto_show = true;
          };
        };

        # Nerd-Font kind icons — carries over the pictograms from the old
        # kind_icons table verbatim. Most are private-use glyphs that editing
        # tools can drop without a trace (the blink migration lost 21 of
        # them); compare code points after touching this table.
        appearance = {
          nerd_font_variant = "mono";
          kind_icons = {
            Text = "󰊄";
            Method = "";
            Function = "󰡱";
            Constructor = "";
            Field = "";
            Variable = "󱀍";
            Class = "";
            Interface = "";
            Module = "󰕳";
            Property = "";
            Unit = "";
            Value = "";
            Enum = "";
            Keyword = "";
            Snippet = "";
            Color = "";
            File = "";
            Reference = "";
            Folder = "";
            EnumMember = "";
            Constant = "";
            Struct = "";
            Event = "";
            Operator = "";
            TypeParameter = "";
          };
        };
      };
    };
  };
}
