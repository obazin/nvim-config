-- Debug adapters are expected on $PATH (provided per-project by `nix develop`).
--
-- Loaded on the first debug key or :Dap command, or when another plugin
-- requires dap (rustaceanvim does when debugging Rust), so startup skips it.
return {
  'mfussenegger/nvim-dap',
  dependencies = {
    'rcarriga/nvim-dap-ui',
    'nvim-neotest/nvim-nio',
  },
  cmd = {
    'DapContinue',
    'DapToggleBreakpoint',
    'DapClearBreakpoints',
    'DapToggleRepl',
    'DapStepOver',
    'DapStepInto',
    'DapStepOut',
    'DapPause',
    'DapTerminate',
    'DapDisconnect',
    'DapRestartFrame',
    'DapNew',
    'DapEval',
    'DapSetLogLevel',
    'DapShowLog',
  },
  keys = {
    {
      '<leader>dl',
      function()
        require('dap').step_into()
      end,
      desc = 'Debug: Step Into',
    },
    {
      '<leader>dj',
      function()
        require('dap').step_over()
      end,
      desc = 'Debug: Step Over',
    },
    {
      '<leader>dk',
      function()
        require('dap').step_out()
      end,
      desc = 'Debug: Step Out',
    },
    {
      '<leader>dc',
      function()
        require('dap').continue()
      end,
      desc = 'Debug: Continue',
    },
    {
      '<leader>db',
      function()
        require('dap').toggle_breakpoint()
      end,
      desc = 'Debug: Toggle Breakpoint',
    },
    {
      '<leader>de',
      function()
        require('dap').terminate()
      end,
      desc = 'Debug: Reset',
    },
    {
      '<leader>dr',
      function()
        require('dap').run_last()
      end,
      desc = 'Debug: Run Last',
    },
    { '<leader>dt', '<cmd>RustLsp testables<CR>', desc = 'Debug: Testables' },
    {
      '<leader>dd',
      function()
        require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
      end,
      desc = 'Debug: Set Breakpoint',
    },
    {
      '<leader>du',
      function()
        require('dapui').toggle()
      end,
      desc = 'Debug: Toggle UI',
    },
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'

    -- Icons that work in every terminal.
    dapui.setup {
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸',
          play = '▶',
          step_into = '⏎',
          step_over = '⏭',
          step_out = '⏮',
          step_back = 'b',
          run_last = '▶▶',
          terminate = '⏹',
          disconnect = '⏏',
        },
      },
    }

    -- Open the UI with each session and close it when the session ends.
    dap.listeners.before.attach['dapui_config'] = dapui.open
    dap.listeners.before.launch['dapui_config'] = dapui.open
    dap.listeners.after.event_initialized['dapui_config'] = dapui.open
    dap.listeners.before.event_terminated['dapui_config'] = dapui.close
    dap.listeners.before.event_exited['dapui_config'] = dapui.close
  end,
}
