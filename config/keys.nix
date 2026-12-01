# Thanks for the keybinds primeagen and folke!
{ lib, config, ... }:
{
  options = {
    keys.enable = lib.mkEnableOption "Enable keys module";
  };
  config = lib.mkIf config.keys.enable {
    globals.mapleader = " ";
    globals.maplocalleader = " ";

    keymaps = [

      # Windows
      {
        mode = "n";
        key = "<leader>ww";
        action = "<C-W>p";
        options = {
          silent = true;
          desc = "Other window";
        };
      }

      {
        mode = "n";
        key = "<leader>wd";
        action = "<C-W>c";
        options = {
          silent = true;
          desc = "Delete window";
        };
      }

      {
        mode = "n";
        key = "<leader>w-";
        action = "<C-W>s";
        options = {
          silent = true;
          desc = "Split window below";
        };
      }

      {
        mode = "n";
        key = "<leader>w|";
        action = "<C-W>v";
        options = {
          silent = true;
          desc = "Split window right";
        };
      }

      {
        mode = "n";
        key = "<C-h>";
        action = "<C-W>h";
        options = {
          silent = true;
          desc = "Go to the left window";
        };
      }

      {
        mode = "n";
        key = "<C-j>";
        action = "<C-W>j";
        options = {
          silent = true;
          desc = "Go to the lower window";
        };
      }

      {
        mode = "n";
        key = "<C-k>";
        action = "<C-W>k";
        options = {
          silent = true;
          desc = "Go to the upper window";
        };
      }

      {
        mode = "n";
        key = "<C-l>";
        action = "<C-W>l";
        options = {
          silent = true;
          desc = "Go to the right window";
        };
      }

      {
        mode = "n";
        key = "<C-s>";
        action = "<cmd>w<cr><esc>";
        options = {
          silent = true;
          desc = "Save file";
        };
      }

      # Quit
      {
        mode = "n";
        key = "<leader>qq";
        action = "<cmd>quitall<cr><esc>";
        options = {
          silent = true;
          desc = "Quit all";
        };
      }


      # Inlay Hints
      {
        mode = "n";
        key = "<leader>uh";
        action.__raw = ''
          function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
          end
        '';
        options = {
          silent = true;
          desc = "Toggle Inlay Hints";
        };
      }

      # Visual-mode maps use "x", not "v": "v" also covers Select mode,
      # where vim.snippet puts the placeholders, and typing < > or
      # <Space>y there must replace the placeholder instead of running
      # a mapping.
      {
        mode = "x";
        key = "<";
        action = "<gv";
        options = {
          silent = true;
          desc = "Unindent and stay in Visual mode";
        };
      }

      {
        mode = "x";
        key = ">";
        action = ">gv";
        options = {
          silent = true;
          desc = "Indent and stay in Visual mode";
        };
      }

      {
        mode = "n";
        key = "<C-d>";
        action = "<C-d>zz";
        options = {
          silent = true;
          desc = "Half page down (centered)";
        };
      }

      {
        mode = "n";
        key = "<C-u>";
        action = "<C-u>zz";
        options = {
          silent = true;
          desc = "Half page up (centered)";
        };
      }


      # Paste over the selection without yanking the replaced text. Vim's
      # own Visual-mode P does exactly that; the old "_dP pasted one
      # character too early at the end of a line and above the wrong
      # line when the selection was the last line.
      {
        mode = "x";
        key = "<leader>p";
        action = "P";
        options = {
          desc = "Paste over selection, keep the register";
        };
      }

      # clipboard=unnamedplus (sets/set.nix) sends every yank to the system
      # clipboard already; <leader>y stays as an explicit spelling of it.
      # <leader>Y yanks the whole line (Vim's own Y, the mapping is noremap),
      # plain Y yanks to the end of the line (Neovim's default Y = y$).
      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>y";
        action = "\"+y";
        options = {
          desc = "Copy to system clipboard";
        };
      }

      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>Y";
        action = "\"+Y";
        options = {
          desc = "Copy line to system clipboard";
        };
      }

      # Delete to the void register: d and x would otherwise overwrite the
      # system clipboard too (unnamedplus).
      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>D";
        action = "\"_d";
        options = {
          desc = "Delete to void register";
        };
      }


      # Set highlight on search, but clear on pressing <Esc> in normal mode
      {
        mode = "n";
        key = "<Esc>";
        action = "<cmd>nohlsearch<CR>";
        options.desc = "Clear search highlight";
      }

      {
        mode = "n";
        key = "<leader>e";
        action.__raw = "function() Snacks.explorer() end";
        options = {
          silent = true;
          desc = "Toggle file explorer (snacks.explorer)";
        };
      }
    ];
  };
}
