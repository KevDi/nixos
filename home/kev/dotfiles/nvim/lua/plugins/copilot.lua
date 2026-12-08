return {
  {
    -- Core Copilot plugin
    'zbirenbaum/copilot.lua',
    cmd = 'Copilot',
    build = ':Copilot auth',
    event = 'InsertEnter',
    config = function()
      require('copilot').setup {
        suggestion = { enabled = false }, -- disable inline ghost text
        panel = { enabled = false }, -- disable side panel
      }
    end,
  },

  {
    -- Bridge Copilot into nvim-cmp
    'zbirenbaum/copilot-cmp',
    dependencies = { 'zbirenbaum/copilot.lua' },
    config = function()
      require('copilot_cmp').setup()
    end,
  },
}
