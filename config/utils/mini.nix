{ lib, config, ... }:
{
  options = {
    mini.enable = lib.mkEnableOption "Enable mini module";
  };
  config = lib.mkIf config.mini.enable {
    plugins.mini = {
      enable = true;
      # nixvim's built-in devicons shim: declares to nixvim's eval that
      # mini.icons is the icon provider and auto-installs the
      # package.preload hook so every require("nvim-web-devicons") hits
      # mini.icons instead. Replaces the manual preload we used before.
      mockDevIcons = true;
      # mini.ai is intentionally NOT listed here. nixvim's mini wrapper
      # does not let us pass __raw Lua into custom_textobjects, so we
      # configure mini.ai ourselves via extraConfigLuaPost below. Only
      # declarative-friendly modules live in this table.
      # No mini.comment: Neovim has `gc`/`gcc` and the `gc` textobject
      # built in since 0.10.
      modules = {
        # Auto-pairs for (), [], {}, "", '', ``. Replaces nvim-autopairs
        # with a lighter implementation (it decides from the neighbouring
        # characters, without treesitter) that is already bundled in mini.
        # No pair after another backtick: typing ``` (a markdown code fence)
        # gave four of them. mini's default only excludes the backslash.
        pairs.mappings."`".neigh_pattern = "[^\\`].";
        # Unified icon provider (files, filetypes, LSP kinds, directories).
        # Supersedes nvim-web-devicons with caching and ASCII fallback.
        icons = { };
      };
    };

    # mini.ai with treesitter textobjects from nvim-treesitter-textobjects'
    # queries (instead of that plugin's own select maps): af/if, ac/ic,
    # aa/ia, ai/ii, al/il.
    # `t` stays mini.ai's built-in HTML/XML tag object (it/at); comment
    # blocks are covered by the `gc` textobject (dgc, ygc).
    # mini.ai's own "last" variants default to al/il and would shadow the
    # loop object (`dal` waited for another id), so they move to aL/iL.
    extraConfigLuaPost = ''
      local ai = require('mini.ai')
      -- Without a treesitter parser or textobjects query (plain text,
      -- markdown prose) mini.ai raises an error with a stack trace; that
      -- only means "nothing found" here.
      local function ts(spec)
        local find = ai.gen_spec.treesitter(spec)
        return function(...)
          local ok, regions = pcall(find, ...)
          return ok and regions or {}
        end
      end
      ai.setup({
        n_lines = 500,
        mappings = {
          around_last = 'aL',
          inside_last = 'iL',
        },
        custom_textobjects = {
          f = ts({ a = '@function.outer',    i = '@function.inner' }),
          c = ts({ a = '@class.outer',       i = '@class.inner' }),
          a = ts({ a = '@parameter.outer',   i = '@parameter.inner' }),
          i = ts({ a = '@conditional.outer', i = '@conditional.inner' }),
          l = ts({ a = '@loop.outer',        i = '@loop.inner' }),
        },
      })
    '';
  };
}
