# AGENTS.md

Documentation for AI assistants working with this dot-vault.

## Overview

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/). Configuration is split into shared and machine-specific packages.

## Structure

```
~/dots/
├── README.md                  - Stow setup documentation
├── shared/                    - Configuration used on every machine
│   ├── .ideavimrc
│   └── .config/
│       └── nvim/
│           ├── init.lua           - lazy.nvim bootstrap + imports
│           ├── .stylua.toml       - Lua formatter config
│           ├── lua/
│           │   ├── core/          - Core configuration
│           │   │   ├── options.lua    - Vim options/settings
│           │   │   ├── keymaps.lua    - Keybindings
│           │   │   └── autocmds.lua   - Autocommands
│           │   └── plugins/       - Plugin specifications
│           │       ├── opencode.lua   - OpenCode AI assistant
│           │       ├── editor.lua     - Editor plugins
│           │       ├── lsp.lua        - LSP configuration
│           │       ├── ui.lua         - UI/theme plugins
│           │       └── ...
│           └── after/
│               └── ftplugin/      - Filetype-specific settings
├── work/                      - Work macOS Homebrew manifest
├── personal-mac/              - Personal macOS configuration
│   ├── Brewfile               - Everything installed with Homebrew/mas
│   ├── .zshrc, .zprofile, .gitconfig
│   ├── bin/mac-defaults       - Applies the desktop setup (see below)
│   └── .config/               - atuin, gh, ghostty and opencode themes, wallpapers
└── personal-omarchy/          - Personal Omarchy configuration
```

## Personal Mac Desktop

`personal-mac/bin/mac-defaults` (stowed to `~/bin`) is the single source of truth for
the desktop: the wallpaper, Dock, Finder, menu bar, screenshots, Raycast on
Command-Space and login items. Edit the lists at the top and rerun it; it is safe to
run repeatedly.

- Spaceman is the window manager (Option-N switches workspaces, Option-Shift-N moves
  a window). There is one native macOS Space; don't add more.
- Spaceman keeps its settings in `~/Library/Application Support/Spaceman` and rewrites
  `config.toml` atomically, so it isn't stowed.
- This repo is public. Keep personal data (paths to documents, hosts, addresses)
  out of it.

## Neovim Configuration

### Plugin Management
- Uses [lazy.nvim](https://github.com/folke/lazy.nvim) for plugin management
- Plugins are defined in `shared/.config/nvim/lua/plugins/*.lua`
- Each file returns a lazy.nvim spec table (array of plugins)

### Adding a Plugin

1. Create `shared/.config/nvim/lua/plugins/<name>.lua` with the plugin spec:
   ```lua
   return {
     "author/repo-name",
     -- Optional: configuration
     opts = {},
     config = function() ... end,
   }
   ```

2. Keybindings go in `shared/.config/nvim/lua/core/keymaps.lua`

3. Run `:Lazy sync` to install

### Core Configuration
- `shared/.config/nvim/lua/core/options.lua` - Vim options (`vim.o.*`)
- `shared/.config/nvim/lua/core/keymaps.lua` - Global keybindings
- `shared/.config/nvim/lua/core/autocmds.lua` - Autocommands

### Key Conventions
- Mini.nvim for AI, surround, statusline
- TokyoNight theme
- snacks.nvim for input/picker/terminal
- which-key.nvim for keybinding hints

## Commands

### Sync changes to git
```bash
cd ~/dots
git add -A && git commit -m "message" && git push
```

### Stow a work machine
```bash
cd ~/dots
stow -t ~ shared
```

### Stow a personal macOS machine
```bash
cd ~/dots
stow -t ~ --ignore='^Brewfile$' shared personal-mac
mac-defaults
```
