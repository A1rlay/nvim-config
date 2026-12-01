-- Prettier runs only in projects that configure it (a .prettierrc*/prettier.config.*
-- file or a "prettier" key in package.json): `require_cwd` makes conform skip it
-- when its root search finds nothing. Otherwise prettierd would fall back to its
-- bundled prettier and reformat whole files in repos that don't use prettier.
-- `lsp_format = 'never'` keeps tsserver from formatting those repos instead.
local function prettier()
  return { 'prettierd', 'prettier', stop_after_first = true, lsp_format = 'never' }
end

-- A project's own .clang-format always wins; this style applies only when there is none.
-- (Can't use --fallback-style for it: that flag accepts only predefined names like LLVM.)
local function clang_format_args(_, ctx)
  if vim.fs.root(ctx.dirname, { '.clang-format', '_clang-format' }) then
    return {}
  end
  return { '--style={BasedOnStyle: LLVM, ColumnLimit: 0}' }
end

return {
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        -- Explicit lsp_format: a manual format may use tsserver even without prettier
        require('conform').format { async = true, lsp_format = 'fallback' }
      end,
      mode = '',
      desc = '[F]ormat buffer',
    },
  },
  opts = {
    notify_on_error = false,
    -- Defaults, overridable per filetype (the prettier entries say 'never'). Putting
    -- lsp_format in format_on_save instead would override the per-filetype value.
    default_format_opts = { lsp_format = 'fallback' },
    format_on_save = { timeout_ms = 500 },
    formatters_by_ft = {
      c = { 'clang_format' },
      cpp = { 'clang_format' },
      lua = { 'stylua' },
      -- Explicit so tsserver never formats in prettier projects: the two disagree
      -- (tsserver indents `...(cond ? { … } : {})` a level shallower) and CI's
      -- prettier check rejects the result.
      typescript = prettier(),
      typescriptreact = prettier(),
      javascript = prettier(),
      javascriptreact = prettier(),
    },
    formatters = {
      clang_format = { prepend_args = clang_format_args },
      prettierd = { require_cwd = true },
      prettier = { require_cwd = true },
    },
  },
}
