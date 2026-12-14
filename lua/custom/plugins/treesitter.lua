-- nvim-treesitter `main`: a rewrite for Neovim 0.12+. It only installs parsers and
-- queries; highlighting is Neovim's own `vim.treesitter.start()`, enabled below.
-- Needs `tree-sitter-cli` (pacman, not npm) and a C compiler. Doesn't lazy-load.
-- See `:help nvim-treesitter` and `:help treesitter-highlight`.
local ensure_installed = {
  'bash',
  'c',
  'cpp',
  'diff',
  'html',
  'javascript',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
}

-- Ruby's indent rules depend on vim's regex highlighting, so it keeps both
local regex_highlighting = { ruby = true }

-- Treesitter indent returns column 0 inside blocks for these on Neovim 0.13
-- (e.g. after `if (x) {`); Neovim's own indent scripts handle them fine
local builtin_indent = { javascript = true, typescript = true, tsx = true, python = true }

local function enable(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
    return
  end
  if regex_highlighting[lang] then
    vim.bo[buf].syntax = 'on'
  elseif not builtin_indent[lang] then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ts = require 'nvim-treesitter'
    ts.install(ensure_installed)

    local available = {}
    for _, lang in ipairs(ts.get_available()) do
      available[lang] = true
    end

    vim.api.nvim_create_autocmd('FileType', {
      desc = 'Start treesitter, installing the parser first if needed',
      group = vim.api.nvim_create_augroup('custom-treesitter', { clear = true }),
      callback = function(args)
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang then
          return
        end
        if vim.treesitter.language.add(lang) then
          enable(args.buf, lang)
        elseif available[lang] then -- what `auto_install = true` did on master
          ts.install(lang):await(vim.schedule_wrap(function()
            enable(args.buf, lang)
          end))
        end
      end,
    })
  end,
}
