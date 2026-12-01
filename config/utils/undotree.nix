{ lib, config, ... }:
{
  options = {
    undotree.enable = lib.mkEnableOption "Enable undotree module";
  };
  config = lib.mkIf config.undotree.enable {
    plugins.undotree = {
      enable = true;
      # Keys map 1:1 to g:undotree_<key>, so they must use undotree's own
      # spelling (the previous autoOpenDiff/focusOnToggle were ignored).
      settings = {
        DiffAutoOpen = true;
        SetFocusWhenToggle = true;
      };
    };
    keymaps = [
      {
        mode = "n";
        key = "<leader>ut";
        action = "<cmd>UndotreeToggle<CR>";
        options = {
          silent = true;
          desc = "Undotree";
        };
      }
    ];
  };
}
