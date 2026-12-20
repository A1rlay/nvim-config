-- Start screen (snacks.nvim, already installed for opencode). Shows only when nvim opens without a file.
local function set_colors()
  vim.api.nvim_set_hl(0, 'HaruhiFace', { fg = '#c1c0c0' })
  vim.api.nvim_set_hl(0, 'HaruhiRibbon', { fg = '#ffd866' })
  vim.api.nvim_set_hl(0, 'HaruhiQuiet', { fg = '#727072' })
end

-- Turn the dots and their colour mask into { text, hl = group } pieces
local function haruhi()
  local art = require 'custom.haruhi'
  local pieces = {}
  for i, row in ipairs(art.rows) do
    for col = 1, vim.fn.strchars(row) do
      local ch = vim.fn.strcharpart(row, col - 1, 1)
      local hl = art.mask[i]:sub(col, col) == '.' and 'HaruhiFace' or 'HaruhiRibbon'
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

local function key(letter, desc, action)
  return { key = letter, action = action, align = 'center', text = { { letter, hl = 'HaruhiRibbon' }, { '  ' .. desc, hl = 'HaruhiQuiet' } } }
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
            return { text = haruhi(), padding = 1 }
          end
        end,
        -- "I have no interest in ordinary humans."
        { text = { { 'ただの人間には興味ありません。', hl = 'HaruhiQuiet' } }, align = 'center', padding = 1 },
        key('f', 'find file', ':Telescope find_files'),
        key('r', 'recent   ', ':Telescope oldfiles'),
        key('g', 'grep     ', ':Telescope live_grep'),
        key('n', 'new file ', ':ene | startinsert'),
        key('q', 'quit     ', ':qa'),
      },
    }
  end,
}
