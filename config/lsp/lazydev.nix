{ lib, config, ... }:
{
  options = {
    lazydev.enable = lib.mkEnableOption "Enable lazydev (Neovim Lua API for lua_ls)";
  };
  config = lib.mkIf config.lazydev.enable {
    # Teaches lua_ls the Neovim runtime (vim.api, vim.keymap, vim.lsp, ...)
    # and the plugins a Lua file require()s, loaded on demand. Without it
    # lua_ls only knows the Lua standard library, so editing Neovim Lua
    # (e.g. the LazyVim port in ~/.config/nvim) had no vim.* completion,
    # signatures or type checks.
    plugins.lazydev = {
      enable = true;
      # Type annotations come from the plain Neovim runtime: the one nvim
      # runs from is byte-compiled (performance.byteCompileLua), and lua_ls
      # cannot read LuaJIT bytecode, so vim.api.* would stay "unknown".
      # neovim-unwrapped is in the closure anyway.
      settings.runtime = "${config.package}/share/nvim/runtime";
      settings.library = [
        # vim.uv types (luv), once a file mentions vim.uv
        {
          path = "\${3rd}/luv/library";
          words = [ "vim%.uv" ];
        }
        # snacks.nvim is mostly used through its `Snacks` global, not require()
        {
          path = "snacks.nvim";
          words = [ "Snacks" ];
        }
      ];
    };

    # Module names inside require("...") as a blink.cmp source, in Lua
    # buffers only and ranked above the LSP items.
    plugins.blink-cmp.settings.sources = {
      per_filetype.lua.__raw = "{ inherit_defaults = true, 'lazydev' }";
      providers.lazydev = {
        name = "LazyDev";
        module = "lazydev.integrations.blink";
        score_offset = 100;
      };
    };
  };
}
