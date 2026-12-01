{
  lib,
  config,
  ...
}:
{
  options = {
    set.enable = lib.mkEnableOption "Enable set module";
  };
  config = lib.mkIf config.set.enable {
    # Disable Vim's built-in netrw — we use snacks.explorer for local
    # directory browsing and don't use netrw's remote-file features
    # (scp://, ftp://). Setting these globals before plugin sourcing
    # is the standard way to keep netrwPlugin.vim out of runtime.
    globals = {
      loaded_netrw = 1;
      loaded_netrwPlugin = 1;
    };

    # Markdown: enable line wrap so long prose lines don't require
    # horizontal scrolling, broken at word boundaries (linebreak) rather
    # than in the middle of a word. Spell stays globally disabled (see
    # `opts.spell = false` below) — nothing flips it on per filetype.
    autoCmd = [
      {
        event = "FileType";
        pattern = "markdown";
        command = "setlocal wrap linebreak";
      }
    ];

    opts = {
      # Enable relative line numbers
      number = true;
      relativenumber = true;

      # Yanks and deletes use the system clipboard
      clipboard = "unnamedplus";

      # Indent with 4 spaces; smartindent indents new lines after { and
      # the like.
      tabstop = 4;
      softtabstop = 4;
      shiftwidth = 4;
      expandtab = true;
      smartindent = true;

      # 1 = only show the tabline with ≥2 tab pages; bufferline raises
      # this to 2 (always) itself during setup.
      showtabline = 1;
      hidden = true;

      # Wrapped lines keep their indentation (only where wrap is on, i.e.
      # markdown; see https://stackoverflow.com/questions/1204149/smart-wrap-in-vim)
      breakindent = true;

      # Highlight all matches, also while the pattern is being typed
      hlsearch = true;
      incsearch = true;

      # Keep the working directory instead of following the current file
      autochdir = false;

      # No line wrap (markdown turns it on, see autoCmd above)
      wrap = false;

      # Better splitting
      splitbelow = true;
      splitright = true;

      # Enable mouse mode
      mouse = "a"; # Mouse

      # Enable ignorecase + smartcase for better searching
      ignorecase = true;
      smartcase = true; # Don't ignore case with capitals
      grepprg = "rg --vimgrep";
      grepformat = "%f:%l:%c:%m";

      spell = false;

      # CursorHold after 100 ms instead of 4 s
      updatetime = 100;

      # Set completeopt for built-in ins-completion (<C-x> family);
      # blink.cmp manages its own menu behaviour independently of this.
      completeopt = [
        "menuone"
        "noselect"
        "noinsert"
      ];

      # No swap or backup files; undo history persists across sessions
      swapfile = false;
      backup = false;
      writebackup = false;
      undofile = true;

      # Enable 24-bit colors
      termguicolors = true;

      # Enable the sign column to prevent the screen from jumping
      signcolumn = "yes";

      # Enable cursor line highlight
      cursorline = true; # Highlight the line where the cursor is located

      # Treesitter-based folding, all folds open by default.
      foldcolumn = "0";
      foldlevel = 99;
      foldlevelstart = 99;
      foldenable = true;
      foldmethod = "expr";
      foldexpr = "v:lua.vim.treesitter.foldexpr()";

      # Always keep 8 lines above/below cursor unless at start/end of file
      scrolloff = 8;

      showcmd = false;
      ruler = false;

      # Wait 200 ms for the rest of a mapped key sequence (gr, ...)
      timeoutlen = 200;

      # File name in the terminal title
      title = true;

      # No 'encoding'/'fileencoding' here: Neovim is always UTF-8 and new
      # files are written as UTF-8 anyway. Setting the buffer-local
      # 'fileencoding' at startup fails with E21 under `nvim -M` and
      # aborted the rest of the init.

      # 0 = hide the cmdline by default; it only appears while a `:`,
      # `/` or `?` is being typed. Frees one screen row.
      cmdheight = 0;

      showmode = false;

      # Maximum number of items to show in the popup menu (0 means "use available screen space")
      pumheight = 10;

      # gq formats through conform (its LSP fallback included); gw keeps
      # Vim's own text wrapping, it ignores 'formatexpr'.
      formatexpr = "v:lua.require'conform'.formatexpr()";

      laststatus = 3; # (https://neovim.io/doc/user/options.html#'laststatus')

      inccommand = "split"; # (https://neovim.io/doc/user/options.html#'inccommand')
    };
  };
}
