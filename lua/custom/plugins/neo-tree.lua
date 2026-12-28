-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim
-- Its colours are in custom/ui.lua

local function is_root(node)
  return node:get_depth() == 1
end

-- A shrimp for the project, and a space after every icon (the glyphs are two cells wide)
local function icon(config, node, state)
  if is_root(node) then
    return { text = '🦐 ', highlight = 'NeoTreeRootName' }
  end
  local ret = require('neo-tree.sources.common.components').icon(config, node, state)
  ret.text = vim.trim(ret.text) .. '  '
  if node.type == 'directory' and node.filtered_by then
    ret.highlight = 'NeoTreeHiddenFolder'
  end
  return ret
end

-- The project's name stands out; the path before it is quiet, and left out when it's long. Open folders are brighter.
local function name(config, node, state)
  if is_root(node) then
    local path = vim.fn.fnamemodify(node.path, ':~')
    local parent, tail = path:match '^(.*/)([^/]+)$'
    if #path > 32 then
      parent = nil -- no room: the name matters more
    end
    return {
      { text = parent or '', highlight = 'NeoTreeDimText' },
      { text = tail or path, highlight = 'NeoTreeRootName' },
    }
  end
  local ret = require('neo-tree.sources.filesystem.components').name(config, node, state)
  if node.type == 'directory' and node:is_expanded() and not node.filtered_by then
    ret.highlight = 'NeoTreeOpenFolder'
  end
  return ret
end

return {
  'nvim-neo-tree/neo-tree.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-tree/nvim-web-devicons', -- not strictly required, but recommended
    'MunifTanjim/nui.nvim',
  },
  lazy = false,
  keys = {
    { '\\', ':Neotree reveal<CR>', desc = 'NeoTree reveal', silent = true },
  },
  opts = {
    popup_border_style = 'rounded',
    default_component_configs = {
      indent = { last_indent_marker = '╰' },
      icon = { default = '' }, -- files of no known type
      modified = { symbol = '● ' },
      name = { use_git_status_colors = false }, -- the mark on the right is enough
      git_status = {
        symbols = {
          added = '',
          modified = '●',
          deleted = '✖',
          renamed = '→',
          untracked = '●',
          ignored = '',
          unstaged = '',
          staged = '✓',
          conflict = '!',
        },
      },
    },
    filesystem = {
      components = { icon = icon, name = name },
      window = {
        mappings = {
          ['\\'] = 'close_window',
        },
      },
    },
  },
}
