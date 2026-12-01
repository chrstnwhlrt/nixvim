{ lib, config, ... }:
{
  options = {
    lualine.enable = lib.mkEnableOption "Enable lualine module";
  };
  config = lib.mkIf config.lualine.enable {
    plugins.lualine = {
      enable = true;
      settings = {
        # lualine only reads these from `options`, in snake_case. The
        # theme is replaced at runtime by base16-noctalia's apply(),
        # which derives it from the live palette.
        options = {
          theme = "auto";
          globalstatus = true;
          always_divide_middle = true;
          component_separators = {
            left = "|";
            right = "|";
          };
          section_separators = {
            left = "█"; # 
            right = "█"; # 
          };
          # While a snacks picker has focus, keep showing the statusline
          # of the window the picker was opened from.
          ignore_focus = [
            "snacks_picker_input"
            "snacks_picker_list"
          ];
        };
        sections = {
          lualine_a = [ "mode" ];
          lualine_b = [
            "branch"
            "diff"
            "diagnostics"
          ];
          lualine_c = [ "filename" ];
          lualine_x = [ "filetype" ];
          lualine_y = [ "progress" ];
          lualine_z = [ ''" " .. os.date("%R")'' ];
        };
      };
    };
  };
}
