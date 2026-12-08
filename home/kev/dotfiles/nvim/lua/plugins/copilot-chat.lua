return {
  {
    'CopilotC-Nvim/CopilotChat.nvim',
    dependencies = {
      { 'nvim-lua/plenary.nvim', branch = 'master' },
    },
    build = vim.fn.filereadable '/etc/NIXOS' == 0 and 'make tiktoken' or nil,
    opts = {
      -- See Configuration section for options
    },
  },
}
