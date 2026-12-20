# dots

My dotfiles, linked into `~` with [GNU Stow](https://www.gnu.org/software/stow/).

This repo is public. Keep secrets, tokens, and work-internal details out of it. Put machine-only shell settings in `~/.zshrc.local`, which the work Mac's `.zshrc` loads when the file exists. The work Mac's agent config in `~/.config/opencode` and `~/.agents` stays out of this repo for the same reason.

## Layout

Each top-level directory is a Stow package. Every machine stows `shared/` plus its own package.

- `shared/` has the Neovim, Starship, and IdeaVim config that every machine uses as is.
- `work/` has the work Mac's zsh, git, and Ghostty config and its `Brewfile`.
- `personal-mac/` has the personal Mac's zsh, git, fish, Ghostty, and OpenCode config, `mac-defaults`, and its `Brewfile`.
- `personal-omarchy/` has Hyprland config for Omarchy.
- `check` tells you whether a machine matches the repo.

## Set up a machine

Install [Homebrew](https://brew.sh) on a Mac and clone this repo to `~/dots`. Then run the commands for that machine. The `--ignore` flag keeps the Brewfiles out of `~`.

```sh
cd ~/dots

# Work Mac
brew bundle --file work/Brewfile
stow --target ~ --ignore='^Brewfile$' shared work

# Personal Mac
brew bundle --file personal-mac/Brewfile
stow --target ~ --ignore='^Brewfile$' shared personal-mac
mac-defaults

# Omarchy
stow --target ~ shared personal-omarchy
```

`mac-defaults` applies the personal Mac's desktop setup, including the wallpaper, Dock, Finder, menu bar, Raycast, and login items. Spaceman, the window manager, isn't on Homebrew. Install it from its own download.

Stow won't replace a real file. Move the existing file aside and run Stow again.

## Keep it in sync

Files in `~` are links into this repo, so your edits land here. After you install or remove a package on the work Mac, regenerate its Brewfile.

```sh
brew bundle dump --force --no-mas --file work/Brewfile
```

Run the check for the machine. It exits 1 and prints the difference when the machine and the repo disagree.

```sh
./check work
```

When a pull moves files between packages, restow the machine's packages so its links point at the new paths.

```sh
stow --restow --target ~ --ignore='^Brewfile$' shared work
```

Review `git status`, then commit and push.
