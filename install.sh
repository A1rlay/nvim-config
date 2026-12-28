#!/usr/bin/env bash
# Instala las dependencias y la configuración de Neovim (Arch Linux).
# Funciona tanto desde un clon ya existente en ~/.config/nvim como en una máquina nueva.
set -euo pipefail

REPO_URL="https://github.com/A1rlay/nvim-config"
NVIM_DIR="$HOME/.config/nvim"

echo "🚀 Instalando dependencias..."
# make/gcc: telescope-fzf-native, LuaSnip y parsers de treesitter
# tree-sitter-cli: nvim-treesitter (rama main) lo usa para compilar los parsers
# nodejs/npm: Mason los necesita para pyright, typescript-language-server y prettierd
# ttf-iosevka-nerd: la fuente (en WSL la que cuenta es la instalada en Windows)
sudo pacman -S --needed neovim git curl unzip ripgrep fd make gcc tree-sitter-cli nodejs npm imagemagick ttf-iosevka-nerd

NVIM_VERSION="$(nvim --version | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1)"
if [ "$(printf '%s\n' 0.12 "$NVIM_VERSION" | sort -V | head -1)" != "0.12" ]; then
  echo "⚠️  Neovim $NVIM_VERSION es muy viejo: esta config necesita 0.12 o superior (nvim-treesitter main)."
fi

echo "⚙️ Configurando Neovim..."
if git -C "$NVIM_DIR" remote get-url origin 2>/dev/null | grep -qi "A1rlay/nvim-config"; then
  echo "La configuración ya está clonada en $NVIM_DIR, no se toca."
else
  if [ -e "$NVIM_DIR" ]; then
    backup="$NVIM_DIR.bak.$(date +%s)"
    echo "Respaldando la configuración actual en $backup"
    mv "$NVIM_DIR" "$backup"
  fi
  git clone "$REPO_URL" "$NVIM_DIR"
fi

echo "✅ Listo. Abre Neovim con: nvim (Lazy y Mason instalarán todo en el primer arranque)"
