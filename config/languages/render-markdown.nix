{ lib, config, ... }:
{
  options = {
    render-markdown.enable = lib.mkEnableOption "Enable render-markdown inline renderer";
  };
  config = lib.mkIf config.render-markdown.enable {
    plugins.render-markdown = {
      enable = true;
      # Loaded with the first markdown buffer (~7 ms less at startup), or
      # by :RenderMarkdown itself (<leader>cp before any markdown file).
      lazyLoad.settings = {
        ft = "markdown";
        cmd = "RenderMarkdown";
      };
      # Code-block filetype icons come from mini.icons (nixvim's
      # mockDevIcons). No completions source: completion is disabled in
      # markdown buffers (see completion/blink-cmp.nix).
      settings = {
        # Render only in normal mode so you can still edit raw markdown
        # without symbols getting in the way.
        render_modes = [ "n" ];
        # The line under the cursor shows its raw markdown.
        anti_conceal.enabled = true;
        # LaTeX math stays as written: rendering it needs utftex or
        # latex2text (pylatexenc), and neither is installed. Without them
        # render-markdown only searched for them on every render and
        # flagged it in :checkhealth.
        latex.enabled = false;
        heading = {
          sign = false;
          width = "block";
          left_pad = 1;
          right_pad = 2;
        };
        code = {
          sign = false;
          width = "block";
          left_pad = 1;
          right_pad = 2;
        };
        bullet = {
          icons = [ "●" "○" "◆" "◇" ];
        };
        checkbox = {
          unchecked.icon = "󰄱 ";
          checked.icon = "󰱒 ";
        };
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>cp";
        action = "<cmd>RenderMarkdown toggle<cr>";
        options = {
          silent = true;
          desc = "Toggle inline markdown render";
        };
      }
    ];
  };
}
