{ lib, config, pkgs, ... }:
{
  options = {
    conform.enable = lib.mkEnableOption "Enable conform module";
  };
  config = lib.mkIf config.conform.enable {
    # The formatter binaries used in formatters_by_ft below, so the flake
    # does not depend on host packages; taplo and ruff come with their
    # language servers already. Deliberately not conform's autoInstall:
    # it adds one PATH entry per formatter *and filetype* (prettierd ten
    # times), and the wrapper script, which drops duplicates at every
    # start, then took 3 ms longer.
    extraPackages = with pkgs; [
      nixfmt
      prettierd
      rustfmt
      shfmt
      stylua
    ];
    plugins.conform-nvim = {
      enable = true;
      settings = {
        notify_on_error = true;
        # Applies to every conform.format() call (<leader>cf, <leader>cF,
        # gq): languages without a conform formatter (Go, C/C++, Java,
        # Kotlin, Zig, XML) fall back to their LSP. A top-level
        # `lsp_format` key is ignored by conform. 3 s (conform's default is
        # 1 s) leaves room for a cold prettierd or jdtls; same as LazyVim.
        default_format_opts = {
          lsp_format = "fallback";
          timeout_ms = 3000;
        };
        # Format-on-save hook, honouring the :FormatToggle commands below.
        # OFF by default (see globals.disable_autoformat) — saving never
        # reformats unless explicitly enabled for the session/buffer.
        # A buffer-local value (set by :FormatToggle!) overrides the
        # global switch in both directions. Returning nil skips
        # formatting for that write.
        format_on_save.__raw = ''
          function(bufnr)
            local disabled = vim.b[bufnr].disable_autoformat
            if disabled == nil then
              disabled = vim.g.disable_autoformat
            end
            if disabled then
              return
            end
            return { timeout_ms = 1000, lsp_format = "fallback" }
          end
        '';
        formatters_by_ft = {
          json = [ "prettierd" ];
          json5 = [ "prettierd" ];
          yaml = [ "prettierd" ];
          markdown = [ "prettierd" ];
          typescriptreact = [ "prettierd" ];
          javascriptreact = [ "prettierd" ];
          javascript = [ "prettierd" ];
          typescript = [ "prettierd" ];
          html = [ "prettierd" ];
          css = [ "prettierd" ];
          nix = [ "nixfmt" ];
          rust = [ "rustfmt" ];
          python = [ "ruff_format" "ruff_organize_imports" ];
          sh = [ "shfmt" ];
          bash = [ "shfmt" ];
          zsh = [ "shfmt" ];
          toml = [ "taplo" ];
          lua = [ "stylua" ];
        };
      };
    };

    # Formatting a file that has no newline at its end left an empty line
    # there: conform then keeps the formatter's final newline as a line of
    # its own, and the write adds another one ('fixeol'). Mark the buffer as
    # ending in a newline first, which the write does anyway.
    autoCmd = [
      {
        event = "User";
        pattern = "ConformFormatPre";
        callback.__raw = ''
          function(args)
            local bo = vim.bo[args.buf]
            if bo.fixeol and not bo.eol and not bo.binary then
              bo.eol = true
            end
          end
        '';
      }
    ];

    # Format-on-save is opt-in per session: the master switch starts
    # disabled, <leader>uf / :FormatToggle flips it on. The buffer-local
    # toggle overrides the global switch for the current buffer, so it
    # can also enable formatting for a single buffer.
    globals.disable_autoformat = true;

    # :FormatToggle (global) / :FormatToggle! (buffer-local). The
    # buffer variant flips the buffer's *effective* state, so the
    # notification always matches what the next save will do.
    userCommands.FormatToggle = {
      bang = true;
      desc = "Toggle format-on-save (! = buffer-local)";
      command.__raw = ''
        function(args)
          if args.bang then
            local disabled = vim.b.disable_autoformat
            if disabled == nil then
              disabled = vim.g.disable_autoformat
            end
            vim.b.disable_autoformat = not disabled
            vim.notify(("Format-on-save (buffer): %s")
              :format(vim.b.disable_autoformat and "off" or "on"))
          else
            vim.g.disable_autoformat = not vim.g.disable_autoformat
            vim.notify(("Format-on-save (global): %s")
              :format(vim.g.disable_autoformat and "off" or "on"))
          end
        end
      '';
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>uf";
        action = ":FormatToggle<CR>";
        options = {
          desc = "Toggle format-on-save (global)";
          silent = true;
        };
      }
      {
        mode = "n";
        key = "<leader>uF";
        action = ":FormatToggle!<CR>";
        options = {
          desc = "Toggle format-on-save (buffer)";
          silent = true;
        };
      }
      {
        mode = "n";
        key = "<leader>cf";
        action = "<cmd>lua require('conform').format()<cr>";
        options = {
          silent = true;
          desc = "Format Buffer";
        };
      }
      {
        mode = "x";
        key = "<leader>cF";
        action = "<cmd>lua require('conform').format()<cr>";
        options = {
          silent = true;
          desc = "Format selection";
        };
      }
    ];
  };
}
