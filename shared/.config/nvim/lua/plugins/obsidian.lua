return {
  'obsidian-nvim/obsidian.nvim',
  version = '*',
  ft = 'markdown',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope.nvim',
  },
  init = function()
    vim.opt.conceallevel = 2
  end,
  keys = {
    { '<leader>on', '<cmd>Obsidian new<cr>', desc = '[O]bsidian [N]ew note' },
    { '<leader>os', '<cmd>Obsidian quick_switch<cr>', desc = '[O]bsidian [S]witch note' },
    { '<leader>og', '<cmd>Obsidian search<cr>', desc = '[O]bsidian [G]rep notes' },
    { '<leader>ot', '<cmd>Obsidian today<cr>', desc = '[O]bsidian [T]oday' },
    { '<leader>ob', '<cmd>Obsidian backlinks<cr>', desc = '[O]bsidian [B]acklinks' },
    { '<leader>o#', '<cmd>Obsidian tags<cr>', desc = '[O]bsidian tags' },
    { '<leader>oo', '<cmd>Obsidian open<cr>', desc = '[O]pen in [O]bsidian' },
  },
  opts = {
    legacy_commands = false,
    workspaces = {
      {
        name = 'work',
        path = '~/Documents/Work',
      },
    },
    daily_notes = {
      folder = 'daily',
      date_format = '%Y-%m-%d',
    },
    picker = {
      name = 'telescope.nvim',
    },
  },
}
