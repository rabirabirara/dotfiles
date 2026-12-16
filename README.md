# dotfiles

As of 2026, I've started fresh on my dotfiles with my new computer. Let's try and continue to use dotfiles properly from here on out.

## Installation

### Requirements

This script installs everything on Ubuntu 26.04:

```bash
sudo apt update
sudo apt install -y \
  git stow curl unzip build-essential \
  neovim tmux ghostty \
  zoxide eza yazi \
  nodejs npm python3-venv \
  llama.cpp-tools
```

- `build-essential` compiles the Treesitter parsers.
- `nodejs`, `npm`, `python3-venv`, `curl` and `unzip` are used by Mason.
- `llama.cpp-tools` provides `llama-server` for llama.vim. I build llama.cpp
  from source for GPU support, and `.bashrc` prefers that build if present.

Also install a [Nerd Font](https://www.nerdfonts.com/) (I use Iosevka).

### Steps

1. Clone into your home folder:

   ```bash
   git clone https://github.com/rabirabirara/dotfiles.git ~/dotfiles
   ```

2. Move any existing files out of the way, or Stow will refuse to link over them:

   ```bash
   for f in .bashrc .bash_aliases .profile .tmux.conf .config/ghostty .config/nvim; do [ -e ~/$f ] && mv ~/$f ~/$f.bak; done
   ```

3. Link the files:

   ```bash
   cd ~/dotfiles && stow -t ~ */
   ```

4. Open a new terminal, then run `nvim`. Plugins install on first launch.

Language servers are not included; install them from `:Mason`.

## Adding a config folder

`dotadd htop` moves `~/.config/htop` into this repo and links it back. Check the
listed files for secrets, then run `dotsync`.

## Syncing

`dotsync` commits everything in `~/dotfiles`, pulls and pushes. Pushing needs an
SSH key on GitHub and the SSH remote:

```bash
git -C ~/dotfiles remote set-url origin git@github.com:rabirabirara/dotfiles.git
```
