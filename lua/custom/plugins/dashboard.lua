-- Start screen (snacks.nvim, already installed for opencode). Shows only when nvim opens without a file.
local WIDE, NARROW, SMALL, TINY = 73, 61, 30, 9 -- columns the screen takes, by window size

-- Same colours as the shrimp that swims in the music bar
local art_colors = { o = '#ff6116', y = '#ff9100', e = '#302d30', b = '#78dce8' }

local buttons = {
  { key = 'f', icon = '', name = 'find', color = '#78dce8', action = ':Telescope find_files' },
  { key = 'r', icon = '', name = 'recent', color = '#ab9df2', action = ':Telescope oldfiles' },
  { key = 'g', icon = '󱎸', name = 'grep', color = '#a9dc76', action = ':Telescope live_grep' },
  { key = 'n', icon = '󰝒', name = 'new', color = '#fc9867', action = ':ene | startinsert' },
  { key = 'q', icon = '', name = 'quit', color = '#c1c0c0', action = ':qa' },
}
local selected = 1

local function set_colors()
  local hl = vim.api.nvim_set_hl
  for f, fg in pairs(art_colors) do
    hl(0, 'ShrimpArt_' .. f, { fg = fg })
    for b, bg in pairs(art_colors) do
      hl(0, 'ShrimpArt_' .. f .. b, { fg = fg, bg = bg })
    end
  end
  for _, b in ipairs(buttons) do
    hl(0, 'ShrimpIcon_' .. b.key, { fg = b.color })
  end
  hl(0, 'ShrimpAccent', { fg = '#ffd866', bold = true })
  hl(0, 'ShrimpEdge', { fg = '#5b595c' })
  hl(0, 'ShrimpEdgeOn', { fg = '#ffd866' })
  hl(0, 'ShrimpText', { fg = '#c1c0c0' })
  hl(0, 'ShrimpTextOn', { fg = '#ffd866', bold = true })
  hl(0, 'ShrimpQuiet', { fg = '#727072' })
  hl(0, 'ShrimpNoCursor', { blend = 100, nocombine = true })
end

-- Turn the blocks and their colours into { text, hl = group } pieces
local function shrimp()
  local art = require 'custom.shrimp'
  local pieces = {}
  for i, row in ipairs(art.rows) do
    for col, ch in ipairs(vim.fn.split(row, '\\zs')) do
      local hl = 'ShrimpArt_' .. (art.fg[i]:sub(col, col) .. art.bg[i]:sub(col, col)):gsub('%.', '')
      hl = hl ~= 'ShrimpArt_' and hl or 'ShrimpQuiet'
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

-- The buttons side by side; the selected one has a yellow edge
local function button_row(wide)
  local top, middle, bottom = {}, {}, {}
  for i, b in ipairs(buttons) do
    local on = i == selected
    local edge, text = on and 'ShrimpEdgeOn' or 'ShrimpEdge', on and 'ShrimpTextOn' or 'ShrimpText'
    local gap = i < #buttons and (wide and '  ' or ' ') or ''
    local inner = wide and 11 or 9
    local free = inner - 3 - #b.name
    local left = math.floor(free / 2)
    local dash = (inner - 3) / 2
    vim.list_extend(top, { { '╭' .. ('─'):rep(inner) .. '╮' .. gap, hl = edge } })
    vim.list_extend(middle, {
      { '│' .. (' '):rep(left), hl = edge },
      { b.icon .. '  ', hl = 'ShrimpIcon_' .. b.key },
      { b.name, hl = text },
      { (' '):rep(free - left) .. '│' .. gap, hl = edge },
    })
    vim.list_extend(bottom, {
      { '╰' .. ('─'):rep(dash) .. ' ', hl = edge },
      { b.key, hl = 'ShrimpAccent' },
      { ' ' .. ('─'):rep(dash) .. '╯' .. gap, hl = edge },
    })
  end
  top[#top][1] = top[#top][1] .. '\n'
  middle[#middle][1] = middle[#middle][1] .. '\n'
  return vim.list_extend(vim.list_extend(top, middle), bottom)
end

-- For small windows: icon and letter, or only the letter
local function small_row(icons)
  local row = {}
  for i, b in ipairs(buttons) do
    if icons then
      row[#row + 1] = { b.icon .. ' ', hl = 'ShrimpIcon_' .. b.key }
    end
    row[#row + 1] = { b.key .. (i < #buttons and (icons and '   ' or ' ') or ''), hl = i == selected and 'ShrimpAccent' or 'ShrimpText' }
  end
  return row
end

-- Snacks puts one item per line, so the row is one item (Enter runs the selected button)
-- and the letters are hidden items that only listen.
local function button_items(dashboard)
  local width = dashboard.opts.width
  local items = {
    {
      text = width >= NARROW and button_row(width == WIDE) or small_row(width == SMALL),
      align = 'center',
      action = function(self)
        self:action(buttons[selected].action)
      end,
    },
  }
  for _, b in ipairs(buttons) do
    items[#items + 1] = { key = b.key, action = b.action, hidden = true }
  end
  return items
end

-- Left and right move between the buttons, and the text cursor hides while the start screen has the focus
local function on_open()
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= 'snacks_dashboard' then
    return
  end
  local function move(step)
    return function()
      selected = (selected - 1 + step) % #buttons + 1
      require('snacks').dashboard.update()
    end
  end
  for _, lhs in ipairs { '<Right>', 'l', '<Down>', 'j' } do
    vim.keymap.set('n', lhs, move(1), { buffer = buf, nowait = true })
  end
  for _, lhs in ipairs { '<Left>', 'h', '<Up>', 'k' } do
    vim.keymap.set('n', lhs, move(-1), { buffer = buf, nowait = true })
  end

  local shown = vim.o.guicursor
  local function hide()
    vim.o.guicursor = 'n-v:block-ShrimpNoCursor,c:block'
  end
  local function show()
    vim.o.guicursor = shown
  end
  hide()
  vim.api.nvim_create_autocmd('BufEnter', { buffer = buf, callback = hide })
  vim.api.nvim_create_autocmd({ 'BufLeave', 'BufWipeout' }, { buffer = buf, callback = show })
  vim.api.nvim_create_autocmd('VimLeavePre', { callback = show })
end

return {
  'folke/snacks.nvim',
  opts = function(_, opts)
    set_colors()
    local group = vim.api.nvim_create_augroup('custom-dashboard', { clear = true })
    vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = set_colors })
    vim.api.nvim_create_autocmd('User', { group = group, pattern = 'SnacksDashboardOpened', callback = on_open })
    opts.dashboard = {
      enabled = true,
      width = WIDE,
      sections = {
        -- Too small a window: only the line and the buttons.
        -- Measure this window, not the whole screen: the file tree takes part of it.
        function(self)
          local size = self:size()
          self.opts.width = TINY
          for _, width in ipairs { WIDE, NARROW, SMALL } do
            if size.width >= width + 2 then
              self.opts.width = width
              break
            end
          end
          if size.height >= 31 and self.opts.width >= NARROW then
            return { text = shrimp(), align = 'center', padding = 1 }
          end
        end,
        -- "I have no interest in ordinary shrimp." (Haruhi says humans)
        function(self)
          if self.opts.width >= SMALL then
            return { text = { { 'ただのエビには興味ありません。', hl = 'ShrimpQuiet' } }, align = 'center', padding = 1 }
          end
        end,
        button_items,
      },
    }
  end,
}
