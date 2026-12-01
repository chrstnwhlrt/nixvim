{ lib, config, ... }:
{
  options = {
    nvim-dap.enable = lib.mkEnableOption "Enable Debug Adapter Protocol module";
  };
  config = lib.mkIf config.nvim-dap.enable {
    plugins = {
      dap = {
        enable = true;
        # nvim-dap defines no highlight groups for its signs (DapBreakpoint
        # & co. stayed undefined, so the dots had no colour); use the
        # diagnostic colours, which every colorscheme sets.
        signs = {
          dapBreakpoint = {
            text = "●";
            texthl = "DiagnosticError";
          };
          dapBreakpointCondition = {
            text = "●";
            texthl = "DiagnosticWarn";
          };
          dapLogPoint = {
            text = "◆";
            texthl = "DiagnosticInfo";
          };
        };
        # Attach to a JVM started with
        #   -agentlib:jdwp=transport=dt_socket,server=y,suspend=n,address=*:5005
        # The `java` adapter is defined in extraConfigLuaPost below.
        configurations = {
          java = [
            {
              type = "java";
              request = "attach";
              name = "Debug (Attach) - Remote";
              hostName = "127.0.0.1";
              port = 5005;
            }
          ];
        };
      };

      dap-python.enable = true;

      dap-ui = {
        enable = true;
        settings.floating.mappings = {
          close = [
            "<ESC>"
            "q"
          ];
        };
      };

      dap-virtual-text.enable = true;
    };

    # Java debug adapter: jdtls loads the java-debug bundle (see
    # lsp/lsp-nvim.nix) and starts a DAP server on request; nvim-dap then
    # connects to the port it returns. Same mechanism nvim-jdtls uses.
    extraConfigLuaPost = ''
      require('dap').adapters.java = function(callback)
        local client = vim.lsp.get_clients({ name = 'jdtls' })[1]
        if not client then
          vim.notify('Java debugging needs a running jdtls: open a .java file first',
            vim.log.levels.ERROR)
          return
        end
        client:request('workspace/executeCommand',
          { command = 'vscode.java.startDebugSession' },
          function(err, port)
            if err or not port then
              vim.notify('java-debug: ' .. (err and err.message or 'no port returned'),
                vim.log.levels.ERROR)
              return
            end
            callback({ type = 'server', host = '127.0.0.1', port = port })
          end)
      end
    '';

    keymaps = [
      {
        mode = "n";
        key = "<leader>dB";
        action = "<cmd>lua require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))<cr>";
        options = {
          silent = true;
          desc = "Breakpoint Condition";
        };
      }
      {
        mode = "n";
        key = "<leader>db";
        action = ":DapToggleBreakpoint<cr>";
        options = {
          silent = true;
          desc = "Toggle Breakpoint";
        };
      }
      {
        mode = "n";
        key = "<leader>dc";
        action = ":DapContinue<cr>";
        options = {
          silent = true;
          desc = "Continue";
        };
      }
      {
        mode = "n";
        key = "<leader>da";
        action.__raw = ''
          function()
            vim.ui.input({ prompt = 'Args: ' }, function(input)
              if not input then return end
              local args = vim.split(input, ' ', { trimempty = true })
              require('dap').continue({ before = function(cfg)
                cfg = vim.deepcopy(cfg)
                cfg.args = args
                return cfg
              end })
            end)
          end
        '';
        options = {
          silent = true;
          desc = "Run with Args";
        };
      }
      {
        mode = "n";
        key = "<leader>dC";
        action = "<cmd>lua require('dap').run_to_cursor()<cr>";
        options = {
          silent = true;
          desc = "Run to cursor";
        };
      }
      {
        mode = "n";
        key = "<leader>dg";
        action = "<cmd>lua require('dap').goto_()<cr>";
        options = {
          silent = true;
          desc = "Go to line (no execute)";
        };
      }
      {
        mode = "n";
        key = "<leader>di";
        action = ":DapStepInto<cr>";
        options = {
          silent = true;
          desc = "Step into";
        };
      }
      {
        mode = "n";
        key = "<leader>dj";
        action = "<cmd>lua require('dap').down()<cr>";
        options = {
          silent = true;
          desc = "Down in stack";
        };
      }
      {
        mode = "n";
        key = "<leader>dk";
        action = "<cmd>lua require('dap').up()<cr>";
        options = {
          silent = true;
          desc = "Up in stack";
        };
      }
      {
        mode = "n";
        key = "<leader>dl";
        action = "<cmd>lua require('dap').run_last()<cr>";
        options = {
          silent = true;
          desc = "Run Last";
        };
      }
      {
        mode = "n";
        key = "<leader>do";
        action = ":DapStepOut<cr>";
        options = {
          silent = true;
          desc = "Step Out";
        };
      }
      {
        mode = "n";
        key = "<leader>dO";
        action = ":DapStepOver<cr>";
        options = {
          silent = true;
          desc = "Step Over";
        };
      }
      {
        mode = "n";
        key = "<leader>dp";
        action = "<cmd>lua require('dap').pause()<cr>";
        options = {
          silent = true;
          desc = "Pause";
        };
      }
      {
        mode = "n";
        key = "<leader>dr";
        action = ":DapToggleRepl<cr>";
        options = {
          silent = true;
          desc = "Toggle REPL";
        };
      }
      {
        mode = "n";
        key = "<leader>ds";
        action = "<cmd>lua require('dap').session()<cr>";
        options = {
          silent = true;
          desc = "Session";
        };
      }
      {
        mode = "n";
        key = "<leader>dt";
        action = ":DapTerminate<cr>";
        options = {
          silent = true;
          desc = "Terminate";
        };
      }
      {
        mode = "n";
        key = "<leader>du";
        action = "<cmd>lua require('dapui').toggle()<cr>";
        options = {
          silent = true;
          desc = "Dap UI";
        };
      }
      {
        mode = "n";
        key = "<leader>dw";
        action = "<cmd>lua require('dap.ui.widgets').hover()<cr>";
        options = {
          silent = true;
          desc = "Widgets";
        };
      }
      {
        mode = [
          "n"
          "x"
        ];
        key = "<leader>de";
        action = "<cmd>lua require('dapui').eval()<cr>";
        options = {
          silent = true;
          desc = "Eval";
        };
      }
    ];
  };
}
