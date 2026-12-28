-- Transparency and Monokai Pro colour tweaks, reapplied after every colorscheme load
vim.opt.fillchars:append { eob = ' ' }
vim.o.winblend = 10
vim.o.pumblend = 10

-- Monokai Pro greys (same palette as wezterm, vivid, p10k and the Claude theme)
local pro = {
  fg = '#fcfcfa',
  dimmed3 = '#727072',
  dimmed4 = '#5b595c',
  dimmed5 = '#403e41',
  dimmed1 = '#c1c0c0',
  dimmed2 = '#939293',
  yellow = '#ffd866',
  green = '#a9dc76',
  orange = '#fc9867',
  pink = '#ff6188', -- errors only
  line = '#29282b', -- current line: just above the terminal's near-black
}

-- Groups monokai-pro keeps solid even with `transparent_background = true`
local transparent_groups = {
  'NormalFloat',
  'CursorColumn',

  -- Neo-tree
  'NeoTreeNormal',
  'NeoTreeNormalNC',
  'NeoTreeFloatNormal',
  'NeoTreeEndOfBuffer',
  'NeoTreeStatusLine',

  -- popup menu
  'Pmenu',
  'PmenuSbar',
  'PmenuThumb',
}

-- Thin gray line between windows, like the edges of the start screen buttons
local separator_groups = { 'WinSeparator', 'VertSplit', 'WinSeparatorNC', 'NeoTreeWinSeparator' }

-- File tree: yellow only on the folders and the project name, as in the desktop's file manager
local tree = {
  RootName = { fg = pro.yellow, bold = true },
  DirectoryIcon = { fg = pro.yellow },
  -- Hidden and git-ignored items: the same look, softer
  HiddenFolder = { fg = '#a08a4e' },
  Dotfile = { fg = pro.dimmed2 },
  HiddenByName = { fg = pro.dimmed2 },
  Ignored = { fg = pro.dimmed2 },
  GitIgnored = { fg = pro.dimmed2 },
  DirectoryName = { fg = pro.dimmed1 },
  OpenFolder = { fg = pro.fg, bold = true },
  FileName = { fg = pro.dimmed1 },
  DimText = { fg = pro.dimmed3 },
  Message = { fg = pro.dimmed4, italic = true },
  IndentMarker = { fg = pro.dimmed5 },
  FloatBorder = { fg = pro.dimmed4 },
  FloatTitle = { fg = pro.yellow, bold = true },
  TitleBar = { fg = pro.yellow, bold = true },
  Modified = { fg = pro.yellow },
  GitUntracked = { fg = pro.green },
  GitAdded = { fg = pro.green },
  GitStaged = { fg = pro.green },
  GitModified = { fg = pro.orange },
  GitRenamed = { fg = pro.orange },
  GitDeleted = { fg = pro.pink },
  GitConflict = { fg = pro.pink, bold = true },
}

local function apply_transparency()
  local hl = vim.api.nvim_set_hl

  for _, group in ipairs(transparent_groups) do
    hl(0, group, vim.tbl_extend('force', vim.api.nvim_get_hl(0, { name = group, link = false }), { bg = 'none', ctermbg = 'none' }))
  end
  for _, group in ipairs(separator_groups) do
    hl(0, group, { fg = pro.dimmed4 })
  end
  for name, colors in pairs(tree) do
    hl(0, 'NeoTree' .. name, colors)
  end

  hl(0, 'LineNr', { fg = pro.dimmed3 })
  hl(0, 'LineNrAbove', { fg = pro.dimmed4 })
  hl(0, 'LineNrBelow', { fg = pro.dimmed4 })
  hl(0, 'CursorLineNr', { fg = pro.fg, bold = true })

  hl(0, 'PmenuSel', { bg = pro.dimmed5 })
  hl(0, 'CursorLine', { bg = pro.line })
  hl(0, 'NeoTreeCursorLine', { bg = pro.dimmed5 })
end

local group = vim.api.nvim_create_augroup('custom-transparent-ui', { clear = true })
vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = apply_transparency })
-- Neo-tree defines its highlight groups when it opens, after the colorscheme
vim.api.nvim_create_autocmd('FileType', { group = group, pattern = 'neo-tree', callback = apply_transparency })
