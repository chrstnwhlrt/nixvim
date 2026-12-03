{ lib, config, ... }:
let
  # lz.n key spec: { lhs, rhs, desc }. The first press loads harpoon and
  # then runs the action, so the plugin costs nothing at startup (~5 ms).
  key = lhs: rhs: desc: {
    __unkeyed-1 = lhs;
    __unkeyed-2.__raw = "function() ${rhs} end";
    inherit desc;
  };
in
{
  options = {
    harpoon.enable = lib.mkEnableOption "Enable harpoon module";
  };
  config = lib.mkIf config.harpoon.enable {
    plugins.harpoon = {
      enable = true;
      # Edits in the quick menu (dd, reordering) count as soon as the menu is
      # closed, as in the LazyVim port. harpoon's default drops them unless
      # they were written with :w, so a deleted entry came back.
      settings.settings.save_on_toggle = true;
      lazyLoad.settings.keys = [
        (key "<leader>ha" "require('harpoon'):list():add()" "Add file to Harpoon")
        (key "<C-e>" "require('harpoon').ui:toggle_quick_menu(require('harpoon'):list())" "Harpoon quick menu")
        (key "<leader>hj" "require('harpoon'):list():select(1)" "Harpoon File 1")
        (key "<leader>hk" "require('harpoon'):list():select(2)" "Harpoon File 2")
        (key "<leader>hl" "require('harpoon'):list():select(3)" "Harpoon File 3")
        (key "<leader>hm" "require('harpoon'):list():select(4)" "Harpoon File 4")
      ];
    };
  };
}
