{ lib, config, ... }:
{
  options = {
    which-key.enable = lib.mkEnableOption "Enable which-key module";
  };
  config = lib.mkIf config.which-key.enable {
    plugins.which-key = {
      enable = true;
      settings = {
        icons = {
          breadcrumb = "»";
          group = "+";
          separator = ""; # cod-circle_small_filled (which-key's default is ➜)
        };
        spec = [
          # Harpoon (the keys and their descriptions come from
          # utils/harpoon.nix)
          {
            __unkeyed-1 = "<leader>h";
            mode = "n";
            group = "+harpoon";
            icon = "󱡁";
          }

          # General Mappings
          {
            __unkeyed-1 = "<leader>c";
            mode = [
              "n"
              "x"
            ];
            group = "+code";
          }
          {
            __unkeyed-1 = "<leader>d";
            mode = [
              "n"
              "x"
            ];
            group = "+debug";
          }
          {
            __unkeyed-1 = "<leader>f";
            mode = "n";
            group = "+find/file";
          }

          {
            __unkeyed-1 = "<leader>g";
            mode = "n";
            group = "+git";
          }

          {
            __unkeyed-1 = "<leader>q";
            mode = "n";
            group = "+quit";
          }

          # Buffers (bufferline) in Normal mode, base64 in Visual mode
          {
            __unkeyed-1 = "<leader>b";
            mode = "n";
            group = "+buffer";
          }
          {
            __unkeyed-1 = "<leader>b";
            mode = "x";
            group = "+base64";
          }

          # Markdown tables (mkdnflow); only shown in markdown buffers,
          # the only place these keys exist
          {
            __unkeyed-1 = "<leader>i";
            mode = "n";
            group = "+table";
          }
          {
            __unkeyed-1 = "<leader>a";
            mode = "n";
            group = "+table align";
          }

          # grug-far's <leader>sr also works on a Visual selection
          {
            __unkeyed-1 = "<leader>s";
            mode = [
              "n"
              "x"
            ];
            group = "+search";
          }

          {
            __unkeyed-1 = "<leader>u";
            mode = "n";
            group = "+ui";
          }

          {
            __unkeyed-1 = "<leader>w";
            mode = "n";
            group = "+windows";
          }

          {
            __unkeyed-1 = "<leader>x";
            mode = "n";
            group = "+diagnostics/quickfix";
          }
        ];
        win = {
          border = "none";
          # Transparency is implemented by clearing bg on WhichKey*
          # highlights in base16-noctalia.nix; keep winblend at 0
          # so it doesn't dim the colors on top.
          wo.winblend = 0;
        };
      };
    };
  };
}
