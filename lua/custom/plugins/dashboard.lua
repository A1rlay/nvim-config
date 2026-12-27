-- Start screen (snacks.nvim, already installed for opencode). Shows only when nvim opens without a file.
local function set_colors()
  vim.api.nvim_set_hl(0, 'ShrimpBody', { fg = '#fc9867' })
  vim.api.nvim_set_hl(0, 'ShrimpAccent', { fg = '#ffd866' })
  vim.api.nvim_set_hl(0, 'ShrimpQuiet', { fg = '#727072' })
end

-- Turn the dots and their colour mask into { text, hl = group } pieces
local function shrimp()
  local art = require 'custom.shrimp'
  local pieces = {}
  for i, row in ipairs(art.rows) do
    for col = 1, vim.fn.strchars(row) do
      local ch = vim.fn.strcharpart(row, col - 1, 1)
      local hl = art.mask[i]:sub(col, col) == '.' and 'ShrimpBody' or 'ShrimpAccent'
      local last = pieces[#pieces]
      if last and last.hl == hl then
        last[1] = last[1] .. ch
      else
        pieces[#pieces + 1] = { ch, hl = hl }
      end
    end
    if i < #art.rows then
      pieces[#pieces][1] = pieces[#pieces][1] .. '\n'
    end
  end
  return pieces
end

local keys = {
  { 'f', 'find', ':Telescope find_files' },
  { 'r', 'recent', ':Telescope oldfiles' },
  { 'g', 'grep', ':Telescope live_grep' },
  { 'n', 'new', ':ene | startinsert' },
  { 'q', 'quit', ':qa' },
}

-- All keys in one row. Snacks puts one item per line, so the row is the first key's item
-- (the cursor and Enter use it) and the other keys are hidden items that only listen.
local function key_row()
  local row = { key = keys[1][1], action = keys[1][3], align = 'center', text = {} }
  local items = { row }
  for i, k in ipairs(keys) do
    vim.list_extend(row.text, { { k[1], hl = 'ShrimpAccent' }, { ' ' .. k[2] .. (i < #keys and '   ' or ''), hl = 'ShrimpQuiet' } })
    if i > 1 then
      items[#items + 1] = { key = k[1], action = k[3], hidden = true }
    end
  end
  return items
end

return {
  'folke/snacks.nvim',
  opts = function(_, opts)
    set_colors()
    vim.api.nvim_create_autocmd('ColorScheme', { group = vim.api.nvim_create_augroup('custom-dashboard', { clear = true }), callback = set_colors })
    opts.dashboard = {
      enabled = true,
      width = 48,
      sections = {
        -- Too small a window: only the line and the keys
        function()
          if vim.o.lines >= 32 and vim.o.columns >= 50 then
            return { text = shrimp(), padding = 1 }
          end
        end,
        -- "I have no interest in ordinary shrimp." (Haruhi says humans)
        { text = { { 'ただのエビには興味ありません。', hl = 'ShrimpQuiet' } }, align = 'center', padding = 1 },
        key_row(),
      },
    }
  end,
}
