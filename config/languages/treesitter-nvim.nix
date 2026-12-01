{ lib, config, pkgs, ... }:
{
  options = {
    treesitter-nvim.enable = lib.mkEnableOption "Enable native Neovim 0.12 treesitter integration";
  };
  config = lib.mkIf config.treesitter-nvim.enable {
    # nvim-treesitter (main branch) does not configure anything by itself;
    # Neovim 0.12 starts treesitter natively (see the FileType autocmd
    # below). The plugin supplies:
    #   - all parsers, pre-built by nixpkgs (withAllGrammars),
    #   - the query files (highlights, folds, injections, ...),
    #   - plugin/filetypes.lua: filetype -> parser registrations such as
    #     typescriptreact -> tsx, sh -> bash, gitconfig -> git_config,
    #     tex -> latex, svg -> xml,
    #   - plugin/query_predicates.lua: the kind-eq? predicate.
    # nvim-treesitter-textobjects only contributes textobjects.scm queries
    # (used by mini.ai and the goto motions below); it has no plugin/ code.
    #
    # treesitter-context and nvim-ts-autotag are bundled here as raw
    # extraPlugins rather than via plugins.*.enable so that nixvim's
    # "needs plugins.treesitter" dependency check stays quiet — we
    # supply treesitter ourselves (natively, not through the wrapper).
    extraPlugins = with pkgs.vimPlugins; [
      nvim-treesitter.withAllGrammars
      nvim-treesitter-textobjects
      nvim-treesitter-context
      nvim-ts-autotag
    ];

    # Skip plugin/nvim-treesitter.lua: it only defines :TSInstall,
    # :TSUpdate & co., which would compile parsers into
    # ~/.local/share/nvim/site and shadow the Nix-provided ones.
    # Parsers come from Nix only. (`:checkhealth nvim-treesitter` still
    # reports the install tooling - tree-sitter-cli, curl, tar - which
    # is irrelevant without those commands.)
    globals.loaded_nvim_treesitter = true;

    # Incremental selection via Neovim 0.12's built-in node selection
    # (:h treesitter-incremental-selection, history-based and injection
    # aware). Its default keys `an`/`in` are taken over by mini.ai's
    # "next" textobjects (see :h MiniAi-default-an-in), so copy the
    # built-in callbacks to <C-Space> (start/grow) and <BS> (shrink)
    # here, before mini.ai's setup in extraConfigLuaPost runs.
    extraConfigLuaPre = ''
      do
        local function builtin(lhs)
          return vim.fn.maparg(lhs, 'x', false, true).callback
        end
        local grow, shrink = builtin('an'), builtin('in')
        if grow and shrink then
          vim.keymap.set('x', '<C-Space>', grow, { desc = 'TS: grow selection' })
          vim.keymap.set('x', '<BS>', shrink, { desc = 'TS: shrink selection' })
          vim.keymap.set('n', '<C-Space>', function()
            vim.cmd('normal! v')
            grow()
          end, { desc = 'TS: start node selection' })
        end
      end
    '';

    extraConfigLuaPost = ''
      -- ======================================================================
      -- Supplementary plugins (own, actively-maintained repos; set up
      -- manually since they were pulled in via extraPlugins to avoid
      -- nixvim's plugins.treesitter dependency warning).
      -- ======================================================================
      pcall(function() require('treesitter-context').setup({}) end)
      pcall(function() require('nvim-ts-autotag').setup({}) end)

      -- ======================================================================
      -- Goto motions (]m [m ]M [M ]] [[ ][ []) from the textobjects queries.
      -- Set buffer-locally and only for captures the buffer's language
      -- actually has. They are installed via vim.schedule so they run
      -- after the ftplugin, whose own ]] / ]m maps (python, rust, go,
      -- ruby, vim, ...) would otherwise shadow them. Buffers without a
      -- textobjects query keep Vim's built-in motions. Markdown is left
      -- to mkdnflow, which maps ]] [[ ][ [] to heading navigation.
      -- ======================================================================
      local MOTIONS = {
        { ']m', 'function.outer', 'next', 'start', 'Next function start' },
        { '[m', 'function.outer', 'prev', 'start', 'Prev function start' },
        { ']M', 'function.outer', 'next', 'end',   'Next function end' },
        { '[M', 'function.outer', 'prev', 'end',   'Prev function end' },
        { ']]', 'class.outer',    'next', 'start', 'Next class start' },
        { '[[', 'class.outer',    'prev', 'start', 'Prev class start' },
        { '][', 'class.outer',    'next', 'end',   'Next class end' },
        { '[]', 'class.outer',    'prev', 'end',   'Prev class end' },
      }
      local MOTION_SKIP_FT = { markdown = true }

      local function goto_capture(capture, dir, edge)
        return function()
          local parser = vim.treesitter.get_parser(0, nil, { error = false })
          if not parser then return end
          local tree = parser:parse()[1]
          if not tree then return end
          local ok, query = pcall(vim.treesitter.query.get, parser:lang(), 'textobjects')
          if not ok or not query then return end
          local cur_row, cur_col = unpack(vim.api.nvim_win_get_cursor(0))
          cur_row = cur_row - 1
          local matches = {}
          for id, node in query:iter_captures(tree:root(), 0) do
            if query.captures[id] == capture then
              local sr, sc, er, ec = node:range()
              local r = (edge == 'start') and sr or er
              local c = (edge == 'start') and sc or math.max(ec - 1, 0)
              table.insert(matches, { r = r, c = c })
            end
          end
          table.sort(matches, function(a, b)
            if a.r ~= b.r then return a.r < b.r end
            return a.c < b.c
          end)
          local target
          if dir == 'next' then
            for _, m in ipairs(matches) do
              if m.r > cur_row or (m.r == cur_row and m.c > cur_col) then
                target = m; break
              end
            end
          else
            for i = #matches, 1, -1 do
              local m = matches[i]
              if m.r < cur_row or (m.r == cur_row and m.c < cur_col) then
                target = m; break
              end
            end
          end
          if target then vim.api.nvim_win_set_cursor(0, { target.r + 1, target.c }) end
        end
      end

      local function attach_motions(buf)
        if not vim.api.nvim_buf_is_valid(buf) or MOTION_SKIP_FT[vim.bo[buf].filetype] then
          return
        end
        local parser = vim.treesitter.get_parser(buf, nil, { error = false })
        if not parser then return end
        -- pcall: a query that does not compile against its parser (after a
        -- parser update) must not raise on every FileType event.
        local ok, query = pcall(vim.treesitter.query.get, parser:lang(), 'textobjects')
        if not ok or not query then return end
        local available = {}
        for _, name in ipairs(query.captures) do available[name] = true end
        for _, m in ipairs(MOTIONS) do
          if available[m[2]] then
            vim.keymap.set('n', m[1], goto_capture(m[2], m[3], m[4]), { buffer = buf, desc = m[5] })
          end
        end
      end

      -- ======================================================================
      -- Native treesitter activation (highlighting; folding comes from the
      -- global foldexpr in sets/set.nix) plus the goto motions above.
      -- ======================================================================
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('TreesitterEnable', { clear = true }),
        callback = function(args)
          local buf = args.buf
          if pcall(vim.treesitter.start, buf) then
            vim.schedule(function() attach_motions(buf) end)
          end
        end,
      })
    '';
  };
}
