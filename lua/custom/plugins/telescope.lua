local function builtin(picker, opts)
  return function()
    require('telescope.builtin')[picker](opts)
  end
end

local function set_preview_highlights()
  local ok, matching = pcall(vim.api.nvim_get_hl, 0, { name = 'TelescopeMatching', link = false })
  local preview_hl = vim.tbl_extend('force', ok and matching or { fg = '#fc9867', bold = true }, { nocombine = true, bg = 'none' })
  vim.api.nvim_set_hl(0, 'TelescopePreviewLine', preview_hl)
  vim.api.nvim_set_hl(0, 'TelescopePreviewMatch', preview_hl)
end

-- Telescope only previews text; pictures go to the snacks viewer (see images.lua)
local function preview(path, buf, opts)
  local image = require('snacks').image
  path = vim.fn.fnamemodify(vim.fs.normalize(path), ':p')
  if not (image.supports_file(path) and image.supports_terminal()) then
    return require('telescope.previewers').buffer_previewer_maker(path, buf, opts)
  end
  if not vim.b[buf].custom_image then -- Telescope keeps the buffer when you come back to a file
    vim.b[buf].custom_image = true
    image.buf.attach(buf, { src = path })
  end
end

return {
  'nvim-telescope/telescope.nvim',
  cmd = 'Telescope',
  dependencies = {
    'nvim-lua/plenary.nvim',
    {
      'nvim-telescope/telescope-fzf-native.nvim',
      build = 'make',
      cond = function()
        return vim.fn.executable 'make' == 1
      end,
    },
    { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
  },
  keys = {
    { '<leader>sh', builtin 'help_tags', desc = 'Search help' },
    { '<leader>sk', builtin 'keymaps', desc = 'Search keymaps' },
    { '<leader>sf', builtin 'find_files', desc = 'Search files' },
    { '<leader>ss', builtin 'builtin', desc = 'All searches' },
    { '<leader>sw', builtin 'grep_string', desc = 'Search current word' },
    { '<leader>sg', builtin 'live_grep', desc = 'Search text' },
    { '<leader>sd', builtin 'diagnostics', desc = 'Search diagnostics' },
    { '<leader>sr', builtin 'resume', desc = 'Last search again' },
    { '<leader>s.', builtin 'oldfiles', desc = 'Search recent files' },
    { '<leader><leader>', builtin 'buffers', desc = 'Find existing buffers' },
    { '<leader>/', builtin 'current_buffer_fuzzy_find', desc = 'Search in current buffer' },
    { '<leader>s/', builtin('live_grep', { grep_open_files = true, prompt_title = 'Live Grep in Open Files' }), desc = 'Search in open files' },
    { '<leader>sn', builtin('find_files', { cwd = vim.fn.stdpath 'config' }), desc = 'Search Neovim files' },
  },
  opts = {
    defaults = {
      layout_strategy = 'horizontal',
      layout_config = {
        width = 0.95,
        height = 0.95,
        preview_width = 0.55,
      },
      winblend = 0,
      border = true,
      dynamic_preview_title = true, -- the file's name instead of "Grep Preview"
      buffer_previewer_maker = preview,
    },
  },
  config = function(_, opts)
    require('telescope').setup(opts)
    pcall(require('telescope').load_extension, 'fzf')

    set_preview_highlights()
    vim.api.nvim_create_autocmd('ColorScheme', {
      group = vim.api.nvim_create_augroup('custom-telescope-preview', { clear = true }),
      callback = set_preview_highlights,
    })
  end,
}
