# Neovim Configuration

This is a modularized Neovim configuration based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim). It has been reorganized to have a cleaner structure with separate files for plugins and core settings.

## Prerequisites

Before installing, ensure you have the following installed on your system:

- **Neovim** (v0.11.7 or later, with LuaJIT)
- **Git**
- **Make** and a C compiler (GCC or Clang) - required for `telescope-fzf-native`
- **Ripgrep** - required for `telescope` live grep searching
- **curl**, **tar**, **unzip** - for downloading and extracting tools and parsers
- **Python 3** with `venv` and **Node.js** with `npm` - for Python tooling installed by Mason
- **Rust** with `cargo` - to build the Zeru language server. The `zeru` compiler is needed for formatting and compiler diagnostics.
- A clipboard provider such as `wl-clipboard` or `xclip` for system clipboard integration
- **Nerd Font** (Optional but recommended) - for file icons

## Installation

### 1. Backup your existing configuration

If you already have a Neovim configuration, make sure to back it up:

```bash
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak
```

### 2. Clone the repository

Clone this repository into your Neovim configuration directory:

```bash
git clone https://github.com/gonzaloolmo19/nvim-config.git ~/.config/nvim
```

### 3. Start Neovim

Start Neovim:

```bash
nvim
```

On the first launch, `lazy.nvim` will automatically bootstrap and install all plugins. This might take a minute. If you see any errors, try running `:Lazy update` or restarting Neovim.

## Editing

`Space` is the leader; `\` is the local leader. Press `Space` to see the available groups.

- `-` opens the current file's directory, or the working directory from the start screen.
- `Space a` adds a file to Harpoon, `Ctrl-e` edits the list, and `Alt-1` through `Alt-4` jump to entries.
- `Space h` shows Git actions in tracked buffers: `n`/`p` navigate changes, `v` previews a hunk, and `s` stages or unstages a hunk or visual selection.
- `Space th` toggles inlay hints for the current buffer when supported by its language server.
- `Space bf` formats the buffer or selection. Saving formats Python with Ruff; C, C++ and Lua are manual only. Pylint and BasedPyright provide Python diagnostics.

## Project Structure

```
~/.config/nvim
├── init.lua              # Entry point
├── lua
│   ├── core              # Core configuration
│   │   ├── init.lua      # Loads core modules
│   │   ├── options.lua   # Vim options (tabstop, line numbers, etc.)
│   │   ├── keymaps.lua   # Global keymaps
│   │   ├── lazy.lua      # Lazy.nvim bootstrapping and setup
│   │   └── colorscheme.lua # Colorscheme loading
│   └── plugins           # Plugin specifications (managed by Lazy)
│       ├── blink.lua
│       ├── telescope.lua
│       ├── treesitter.lua
│       └── ...
└── lazy-lock.json        # Plugin lockfile
```
