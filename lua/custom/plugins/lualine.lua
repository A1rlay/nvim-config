-- Plain names for windows that aren't files
local names = {
  ['neo-tree'] = 'Files',
  ['neo-tree-popup'] = 'Files',
  TelescopePrompt = 'Search',
  snacks_dashboard = 'Start',
  lazy = 'Plugins',
  mason = 'Tools',
  harpoon = 'Harpoon',
  qf = 'List',
  snacks_input = 'Input',
  snacks_picker_input = 'Choose',
  snacks_terminal = 'Terminal',
}

local function is_file()
  return names[vim.bo.filetype] == nil
end

return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    require('lualine').setup {
      options = {
        icons_enabled = true,
        theme = 'auto',
        component_separators = { left = '│', right = '│' },
        section_separators = { left = '', right = '' },
        always_divide_middle = true,
        globalstatus = true,
        refresh = {
          statusline = 1000,
          tabline = 1000,
          winbar = 1000,
        },
      },
      sections = {
        lualine_c = {
          {
            'filename',
            symbols = { modified = '●', readonly = '󰌾' },
            fmt = function(name)
              return names[vim.bo.filetype] or name
            end,
          },
        },
        -- Encoding and line endings show only when they are unusual
        lualine_x = {
          {
            'encoding',
            cond = function()
              return is_file() and vim.bo.fileencoding ~= '' and vim.bo.fileencoding ~= 'utf-8'
            end,
          },
          {
            'fileformat',
            cond = function()
              return is_file() and vim.bo.fileformat ~= 'unix'
            end,
          },
          { 'filetype', cond = is_file },
        },
      },
    }
  end,
}
