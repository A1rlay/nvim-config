-- Fixes for the snacks image viewer in WezTerm, which has no unicode placeholders:
-- there snacks paints the picture straight on the terminal and doesn't look after it.
local function patch()
  local terminal = require 'snacks.image.terminal'
  local placement = require 'snacks.image.placement'
  local state, hide, close, render = placement.state, placement.hide, placement.close, placement.render_fallback
  local new = placement.new
  local all = {} -- every open picture, by placement id
  local shown = {} -- the ones on the screen now
  local dirty = {} -- the ones Neovim has drawn over
  local painting = false

  local function erase(self)
    if shown[self.id] then
      shown[self.id] = nil
      terminal.request { a = 'd', d = 'i', i = self.img.id, p = self.id }
    end
  end

  -- Snacks only marks the picture as hidden, so the old one stayed under the next one
  function placement:hide()
    erase(self)
    hide(self)
  end

  function placement.new(...)
    local self = new(...)
    all[self.id] = self
    return self
  end

  function placement:close()
    erase(self)
    all[self.id] = nil
    close(self)
  end

  -- A window that moves without changing size needs a repaint too
  function placement:state()
    -- Ignore the print resolution saved in the file: 1x40 squashed a picture into one line,
    -- and 287x287 made another one small
    local dpi = self.img.info and self.img.info.dpi
    if dpi then
      dpi.width, dpi.height = 96, 96
    end
    local ret = state(self)
    ret.positions = vim.tbl_map(vim.api.nvim_win_get_position, ret.wins)
    return ret
  end

  -- Draw pending text first (it would wipe the picture), and put the terminal cursor back
  -- afterwards (Neovim doesn't know it moved and would write the next text in the wrong place)
  function placement:render_fallback(new_state)
    erase(self)
    if not self.opts.inline then
      vim.bo[self.buf].modified = false -- the loading message counted as an edit
    end
    painting = true
    pcall(vim.cmd.redraw)
    painting = false
    -- Snacks puts the picture in the top left corner: move it to the middle of its window
    local set_cursor, nth = terminal.set_cursor, 0
    terminal.set_cursor = function(pos)
      nth = nth + 1
      local win = new_state.wins[nth]
      local down = math.floor((vim.api.nvim_win_get_height(win) - new_state.loc.height) / 2)
      local right = math.floor((vim.api.nvim_win_get_width(win) - new_state.loc.width) / 2)
      set_cursor { pos[1] + math.max(down, 0), pos[2] + math.max(right, 0) }
    end
    terminal.write '\0277'
    pcall(render, self, new_state)
    terminal.write '\0278'
    terminal.set_cursor = set_cursor
    shown[self.id] = self
  end

  local function repaint()
    local todo = dirty
    dirty = {}
    for id, self in pairs(todo) do
      if all[id] and self.img.sent and self:valid() then
        local now = self:state()
        if #now.wins > 0 then
          self:render_fallback(now)
        else
          erase(self)
          self._state = nil
        end
      end
    end
  end

  -- Redrawing a window wipes its picture (this happens every time the cursor enters or leaves it).
  -- Telescope also swaps the file in its preview without telling anyone, so check that here too.
  vim.api.nvim_set_decoration_provider(vim.api.nvim_create_namespace 'custom-images', {
    on_win = function(_, _, buf)
      if painting then
        return false
      end
      for id, self in pairs(all) do
        if self.buf == buf then
          dirty[id] = self
        end
      end
      return false
    end,
    on_end = function()
      if painting then
        return
      end
      for id, self in pairs(shown) do
        if #self:wins() == 0 then
          dirty[id] = self
        end
      end
      if next(dirty) then
        vim.schedule(repaint)
      end
    end,
  })

  local group = vim.api.nvim_create_augroup('custom-images', { clear = true })

  -- A popup leaves a hole in the picture when it closes
  vim.api.nvim_create_autocmd('WinClosed', {
    group = group,
    callback = function(ev)
      local win = tonumber(ev.match)
      if next(shown) and win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative ~= '' then
        dirty = vim.tbl_extend('force', dirty, shown)
        vim.schedule(repaint)
      end
    end,
  })

  -- Snacks cleans up a moment after a buffer closes; if the file was opened again by then,
  -- it removed the new picture
  require('snacks').image.setup()
  vim.api.nvim_clear_autocmds { group = 'snacks.image', event = { 'BufWipeout', 'BufDelete' } }
  vim.api.nvim_create_autocmd({ 'BufWipeout', 'BufDelete' }, {
    group = group,
    callback = function(ev)
      placement.clean(ev.buf)
    end,
  })
end

return {
  'folke/snacks.nvim',
  config = function(_, opts)
    require('snacks').setup(opts)
    vim.schedule(patch)
  end,
}
