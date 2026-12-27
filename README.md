# Neovim config

**English** · [Español](README.es.md)

My personal **Neovim** (0.12+) setup. It started from [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim) and is now split into modules with **lazy.nvim**. I use it for full-stack TypeScript, Python and C/C++.

## What's in it

- **lazy.nvim**, with most plugins loading only when you open a file or use their shortcut
- **Monokai Pro** with a transparent background, matching my terminal and prompt
- **Telescope** (with fzf-native) to find files, text, symbols and help
- **Harpoon 2** to jump between the files I'm working on
- **Neo-tree** as the file explorer and **Lualine** as the status line
- **nvim-treesitter** (`main` branch) for highlighting and indentation
- **blink.cmp** with LuaSnip for completion
- **conform.nvim** to format on save: clang-format, prettier (only in projects that set it up) and stylua
- **Mason**, which installs the language servers and formatters: TypeScript, Lua, Python (pyright) and C/C++ (clangd)
- **opencode.nvim** to use opencode from the editor

## Install

```bash
git clone https://github.com/A1rlay/nvim-config ~/.config/nvim
~/.config/nvim/install.sh
nvim
```

`install.sh` is for Arch (it uses pacman). It installs ripgrep, fd, make, gcc, tree-sitter-cli, node and the font. On a new machine you can also run it on its own: it clones the repo and backs up any config you already have.

On the first start, Lazy installs the plugins and Mason installs the language servers.

## Structure

```
init.lua                  leader key, base modules and lazy.nvim
lua/custom/
  options.lua keymaps.lua autocmds.lua
  ui.lua                  transparency and Monokai Pro colors
  lsp.lua                 LSP shortcuts, diagnostics and servers
  plugins/                one file per plugin or group of plugins
```

## Useful shortcuts

| Shortcut | Action |
|---|---|
| `<leader>sf` / `<leader>sg` | Find a file / search text |
| `<leader><leader>` | Open buffers |
| `<leader>f` | Format the buffer |
| `<leader>a` / `<C-e>` | Add to Harpoon / open the Harpoon menu |
| `<leader>1` to `<leader>4` | Go to Harpoon file 1 to 4 |
| `gd` | Go to definition, in a vertical split |
| `grr` / `grn` / `gra` | References / rename / code action |
| `gl` / `gL` | Diagnostics for the line / all of them in quickfix |
| `\` | Neo-tree (press `?` inside for its shortcuts) |
| `<leader>sk` | Search every other shortcut |
