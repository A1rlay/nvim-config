return {
  { -- Detect tabstop and shiftwidth automatically
    'NMAC427/guess-indent.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {},
  },

  { -- Git signs in the gutter
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      signs = {
        add = { text = '▎' },
        change = { text = '▎' },
        delete = { text = '▁' },
        topdelete = { text = '▔' },
        changedelete = { text = '▎' },
      },
    },
  },

  { -- Shows pending keybinds
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      delay = 0,
      win = { border = 'rounded', title = false },
      icons = { mappings = vim.g.have_nerd_font, separator = '', group = '' },
      replace = {
        desc = {
          { '<Plug>%(?(.*)%)?', '%1' },
          { '^%+', '' },
          { '<[cC]md>', '' },
          { '<[cC][rR]>', '' },
          { '<[sS]ilent>', '' },
          { '^lua%s+', '' },
          { '^call%s+', '' },
          { '^:%s*', '' },
          { '^', ' ' }, -- room after the icon, which is two cells wide
        },
      },
      spec = {
        { '<leader>s', group = 'Search' },
        { '<leader>t', group = 'Toggle' },
        { '<leader>o', group = 'Opencode', mode = { 'n', 'x' } },
      },
    },
  },

  { -- Small independent modules
    'echasnovski/mini.nvim',
    event = 'VeryLazy',
    config = function()
      -- Around/inside textobjects: va), yinq, ci'
      require('mini.ai').setup { n_lines = 500 }
      -- Surroundings: saiw) add, sd' delete, sr)' replace
      require('mini.surround').setup()
    end,
  },
}
