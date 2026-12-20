# AGENTS.md

GNU Stow dotfiles. Every top-level directory is a Stow package that mirrors `~`. Each machine stows `shared/` plus its own package: `work/`, `personal-mac/`, or `personal-omarchy/`. Files in `~` are links into this repo, so editing `~/.zshrc` on the work Mac edits `work/.zshrc`.

- This repo is public. Never commit secrets, tokens, internal hostnames, work-internal agent config, or personal data such as document paths, hosts, and addresses. Machine-only shell settings go in `~/.zshrc.local`.
- A file goes in `shared/` only when every machine uses the same contents. Otherwise it goes in each machine's package.
- Stow with `--ignore='^Brewfile$'` so the Brewfiles in `work/` and `personal-mac/` stay out of `~`.
- Regenerate `work/Brewfile` with `brew bundle dump --force --no-mas --file work/Brewfile` instead of editing it by hand.
- Run `./check work`, `./check personal-mac`, or `./check personal-omarchy` after you change packages or Stow files. It exits 1 when the machine and the repo differ.
- Each Neovim plugin spec lives in its own file under `shared/.config/nvim/lua/plugins/`.

## Personal Mac desktop

`personal-mac/bin/mac-defaults` (stowed to `~/bin`) is the single source of truth for
the desktop: the wallpaper, Dock, Finder, menu bar, screenshots, Raycast on
Command-Space and login items. Edit the lists at the top and rerun it; it is safe to
run repeatedly.

- Spaceman is the window manager (Option-N switches workspaces, Option-Shift-N moves
  a window). There is one native macOS Space; don't add more.
- Spaceman keeps its settings in `~/Library/Application Support/Spaceman` and rewrites
  `config.toml` atomically, so it isn't stowed.
