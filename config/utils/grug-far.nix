{ lib, config, ... }:
{
  options = {
    grug-far.enable = lib.mkEnableOption "Enable grug-far (project-wide search and replace)";
  };
  config = lib.mkIf config.grug-far.enable {
    # Search and replace across the project with a live preview, backed by
    # ripgrep (already on the wrapper's PATH).
    plugins.grug-far.enable = true;

    # Same key and behaviour as the LazyVim port: limit the files filter to
    # the current file's extension; in Visual mode the selection becomes
    # the search term. `transient` wipes the buffer once it is closed.
    keymaps = [
      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>sr";
        action.__raw = ''
          function()
            local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
            require("grug-far").open({
              transient = true,
              prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
            })
          end
        '';
        options.desc = "Search and Replace";
      }
    ];
  };
}
