{ lib, config, ... }:
{
  options = {
    friendly-snippets.enable = lib.mkEnableOption "Enable friendly-snippets";
  };
  config = lib.mkIf config.friendly-snippets.enable {
    # VSCode-style snippet collection for many languages. blink.cmp's
    # built-in snippet engine (Neovim's vim.snippet) loads it from the
    # runtimepath, so no separate snippet plugin (LuaSnip) is needed.
    plugins.friendly-snippets.enable = true;
  };
}
