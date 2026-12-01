{
  lib,
  config,
  pkgs,
  ...
}:
{
  options = {
    mkdnflow.enable = lib.mkEnableOption "Enable mkdnflow module";
  };
  config = lib.mkIf config.mkdnflow.enable {
    plugins.mkdnflow = {
      enable = true;
      # Where a mkdnflow key does not apply (o/O and Insert <CR>, <Tab>,
      # <C-t>, ... outside a list or table), mkdnflow feeds the original
      # key with nvim_feedkeys(key, 'n', true). That appends it to the
      # typeahead, so in a macro, with :normal or with fast typing it ran
      # after the keys that followed (a macro `ofoo<Esc>` typed "foo" in
      # Normal mode first). Insert it at the front ('i') instead;
      # escape_ks has to be false, as the keys already went through
      # nvim_replace_termcodes. --replace-fail breaks the build if
      # upstream changes these lines.
      package = pkgs.vimPlugins.mkdnflow-nvim.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace lua/mkdnflow/maps.lua \
            --replace-fail "nvim_feedkeys(fallback, 'n', true)" \
                           "nvim_feedkeys(fallback, 'ni', false)"
          substituteInPlace lua/mkdnflow/lists/init.lua \
            --replace-fail "nvim_feedkeys(utils.keycode(alt), 'n', true)" \
                           "nvim_feedkeys(utils.keycode(alt), 'ni', false)"
          substituteInPlace lua/mkdnflow/tables/init.lua \
            --replace-fail "nvim_feedkeys(utils.keycode('<CR>'), 'n', true)" \
                           "nvim_feedkeys(utils.keycode('<CR>'), 'ni', false)" \
            --replace-fail "nvim_feedkeys(utils.keycode('<C-I>'), 'n', true)" \
                           "nvim_feedkeys(utils.keycode('<C-I>'), 'ni', false)"
        '';
      });
      # Resolve relative links from the CURRENT file's directory, not
      # from the first markdown file opened in the session (mkdnflow's
      # "first" default). Matches standard markdown-renderer / browser
      # behaviour: `[x](sub/y.md)` in `a/b.md` points at `a/b/sub/y.md`.
      # (`perspective.priority` was renamed to `path_resolution.primary`.)
      settings.path_resolution.primary = "current";
      # The complete set of keys mkdnflow maps in markdown buffers; every
      # default not wanted here is set to false explicitly.
      settings.mappings = {
        MkdnCreateLink = false;
        MkdnCreateLinkFromClipboard = [ [ "n" "v" ] "<leader>p" ];
        MkdnDecreaseHeading = [ "n" "-" ];
        # Vim's own g- / g+ (undo states by time) stay; + and - change
        # the heading level already.
        MkdnDecreaseHeadingOp = false;
        MkdnDedentListItem = [ "i" "<C-d>" ];
        MkdnDestroyLink = [ "n" "<M-CR>" ];
        MkdnEnter = [ [ "n" "v" "i" ] "<CR>" ];
        MkdnExtendList = false;
        # Folding a section needs foldmethod=manual or marker; here the
        # folds come from treesitter, which folds markdown sections by
        # itself (zc / zo / za). This also keeps <leader>f for the finder.
        MkdnFoldSection = false;
        MkdnFollowLink = false;
        MkdnGoBack = [ "n" "<BS>" ];
        MkdnGoForward = [ "n" "<Del>" ];
        MkdnIncreaseHeading = [ "n" "+" ];
        MkdnIncreaseHeadingOp = false;
        MkdnIndentListItem = [ "i" "<C-t>" ];
        MkdnMoveSource = [ "n" "<F2>" ];
        MkdnNewListItemAboveInsert = [ "n" "O" ];
        MkdnNewListItemBelowInsert = [ "n" "o" ];
        MkdnNextHeading = [ "n" "]]" ];
        MkdnNextHeadingSame = [ "n" "][" ];
        MkdnNextLink = false; # free <Tab> for BufferLineCycleNext in markdown
        MkdnPrevHeading = [ "n" "[[" ];
        MkdnPrevHeadingSame = [ "n" "[]" ];
        MkdnPrevLink = false; # free <S-Tab> for BufferLineCyclePrev in markdown
        # Insert <Tab>/<S-Tab>: indent/dedent an empty list item, jump to
        # the next/previous table cell, otherwise a normal Tab.
        MkdnSTab = [ "i" "<S-Tab>" ];
        MkdnTab = [ "i" "<Tab>" ];
        MkdnTableAlignCenter = [ "n" "<leader>ac" ];
        MkdnTableAlignDefault = [ "n" "<leader>ax" ];
        MkdnTableAlignLeft = [ "n" "<leader>al" ];
        MkdnTableAlignRight = [ "n" "<leader>ar" ];
        MkdnTableCellNewLine = [ "i" "<S-CR>" ];
        # mkdnflow's defaults <leader>dc / <leader>dr are the DAP keys.
        MkdnTableDeleteCol = [ "n" "<leader>iD" ];
        MkdnTableDeleteRow = [ "n" "<leader>id" ];
        MkdnTableNewColAfter = [ "n" "<leader>ic" ];
        MkdnTableNewColBefore = [ "n" "<leader>iC" ];
        MkdnTableNewRowAbove = [ "n" "<leader>iR" ];
        MkdnTableNewRowBelow = [ "n" "<leader>ir" ];
        # MkdnTab covers table cells and treats an empty list item `- `
        # as a list item (MkdnTableNextCell swallowed <Tab> there).
        MkdnTableNextCell = false;
        MkdnTableNextRow = false;
        MkdnTablePrevCell = false;
        MkdnTablePrevRow = [ "i" "<M-CR>" ];
        MkdnTagSpan = [ "v" "<M-CR>" ];
        MkdnToggleToDo = [ [ "n" "v" ] "<C-Space>" ];
        MkdnUnfoldSection = false;
        MkdnUpdateNumbering = [ "n" "<leader>nn" ];
        # A plain `ya` swallowed Vim's ya{object} (yap, yaw, ya( ...) in
        # markdown; yaa is mkdnflow's own default by now.
        MkdnYankAnchorLink = [ "n" "yaa" ];
        MkdnYankFileAnchorLink = [ "n" "yfa" ];
      };
    };
  };
}
