return {
  "mfussenegger/nvim-dap",
  dependencies = { "rcarriga/nvim-dap-ui", "nvim-neotest/nvim-nio" },
  config = function()
    local dap = require("dap")
    local ui = require("dapui")

    ui.setup()

    local lldb_dap = vim.fn.exepath("lldb-dap")
    if lldb_dap == "" then
      lldb_dap = vim.fn.trim(vim.fn.system("xcrun -f lldb-dap 2>/dev/null"))
    end
    if lldb_dap == "" or vim.v.shell_error ~= 0 then
      lldb_dap = vim.fn.trim(vim.fn.system("xcrun -f lldb-vscode 2>/dev/null"))
    end

    if lldb_dap ~= "" then
      dap.adapters.lldb = {
        type = "executable",
        command = lldb_dap,
        name = "lldb",
      }

      dap.configurations.rust = {
        {
          name = "Launch",
          type = "lldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
          args = {},
          initCommands = function()
            local rustc_sysroot = vim.fn.trim(vim.fn.system("rustc --print sysroot"))
            assert(
              vim.v.shell_error == 0,
              "failed to get rust sysroot using `rustc --print sysroot`: " .. rustc_sysroot
            )

            local script_file = rustc_sysroot .. "/lib/rustlib/etc/lldb_lookup.py"
            local commands_file = rustc_sysroot .. "/lib/rustlib/etc/lldb_commands"

            return {
              ([[!command script import '%s']]):format(script_file),
              ([[command source '%s']]):format(commands_file),
            }
          end,
        },
      }

      vim.keymap.set("n", "<space>d", dap.toggle_breakpoint)
      vim.keymap.set("n", "<space>gb", dap.run_to_cursor)
      vim.keymap.set("n", "<space>r", function()
        require("dap").repl.open()
      end)
      vim.keymap.set("n", "<leader>nd", function()
        require("dapui").close()
      end)

      vim.keymap.set("n", "<F1>", dap.continue)
      vim.keymap.set("n", "<F2>", dap.step_into)
      vim.keymap.set("n", "<F3>", dap.step_over)
      vim.keymap.set("n", "<F4>", dap.step_out)
      vim.keymap.set("n", "<F5>", dap.step_back)
      vim.keymap.set("n", "<F13>", dap.restart)

      dap.listeners.before.attach.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        ui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        ui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        ui.close()
      end
    else
      vim.notify("lldb-dap/lldb-vscode not found — install Xcode command line tools", vim.log.levels.WARN)
    end
  end,
}
