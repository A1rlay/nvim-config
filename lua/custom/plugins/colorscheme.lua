return {
  'loctvl842/monokai-pro.nvim',
  name = 'monokai',
  lazy = false,
  priority = 1000, -- load before every other plugin
  config = function()
    require('monokai-pro').setup {
      terminal_colors = true,
      filter = 'pro',
      -- Clears most backgrounds; custom/ui.lua handles the ones the theme keeps
      transparent_background = true,
    }
    vim.cmd.colorscheme 'monokai-pro'
  end,
}
