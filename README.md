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
  llama.cpp-tools gir1.2-ayatanaappindicator3-0.1
```

- `build-essential` compiles the Treesitter parsers.
- `nodejs`, `npm`, `python3-venv`, `curl` and `unzip` are used by Mason.
- `gir1.2-ayatanaappindicator3-0.1` lets `romulus` show its top-bar icon.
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
   for f in .bashrc .bash_aliases .profile .tmux.conf .config/ghostty .config/nvim .config/llama .config/engi .claude/CLAUDE.md .pi/agent/models.json .pi/agent/settings.json .pi/agent/agents; do [ -e ~/$f ] && mv ~/$f ~/$f.bak; done
   ```

3. Link the files. Create these folders first, so Stow links only the files in
   this repo into them instead of linking each whole folder to the repo. That
   would put other programs' files into the repo: credentials and conversation
   logs in `~/.claude`, other apps' login entries in `~/.config/autostart`,
   installed programs like `claude` in `~/.local/bin`.

   ```bash
   mkdir -p ~/.claude/skills ~/.config/autostart ~/.config/systemd/user ~/.local/bin ~/.pi/agent
   cd ~/dotfiles && stow -t ~ */
   ```

4. Open a new terminal, then run `nvim`. Plugins install on first launch.

Language servers are not included; install them from `:Mason`.

## Settings for one machine

`.bashrc` loads `~/.bashrc.local` first, if it exists. Put paths and aliases that
only suit one machine there. It stays out of this repo. Set `NO_AUTO_TMUX=1` in it
to stop tmux from starting by itself.

In WSL, stow only these: `stow -t ~ bash tmux nvim claude`. The rest is for the
Ubuntu desktop.

## romulus

`romulus` starts Basalt (the systemd user service `basalt`, from
`systemd/`) if it isn't already serving, then shows its state in the GNOME top
bar: red when a model is loaded, amber while one loads, green when nothing is
loaded. It runs at login from `autostart/`; `romulus --no-tray` only does the
start check. Basalt is built from source in `~/Source/basalt`; its config is in
`basalt/`. After stowing `systemd/`, run `systemctl --user daemon-reload`.

## Adding a config folder

`dotadd htop` moves `~/.config/htop` into this repo and links it back. Check the
listed files for secrets, then run `dotsync`.

## Claude Code

`claude/` holds my Claude Code instructions (`CLAUDE.md`) and personal skills.
Its `.gitignore` only lets those through; add a new skill folder to that
allowlist when you create one.

## engi

`engi/` holds the config of [engi](https://github.com/rabirabirara/engi): my
roles, playbooks and principles. `.defaults/` is engi's own record of the
defaults it installed, so keep it in the repo. This repo is public, so check
new files for private details before running `dotsync`.

## pi

`pi/` holds only pi's `models.json`, which adds Basalt as a provider. The rest
of `~/.pi/agent` (logins, sessions) stays out of this repo, which is why setup
creates `~/.pi/agent` before stowing.

## Syncing

`dotsync` commits everything in `~/dotfiles`, pulls and pushes. Pushing needs an
SSH key on GitHub and the SSH remote:

```bash
git -C ~/dotfiles remote set-url origin git@github.com:rabirabirara/dotfiles.git
```
