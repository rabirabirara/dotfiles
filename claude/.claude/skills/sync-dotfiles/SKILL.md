---
name: sync-dotfiles
description: Commit and push the user's dotfiles with their `dotsync` command. Use whenever the user asks to sync, save, commit, push or back up their dotfiles or config (bashrc, aliases, tmux, Neovim, Ghostty), or mentions dotsync or dotadd.
---

# Sync dotfiles

Dotfiles live in `~/dotfiles`, linked into the home folder with GNU Stow, so
editing `~/.bashrc` or `~/.config/nvim` edits the repo.

`dotsync` is a shell function in `~/.bash_aliases`. It stages everything,
commits, pulls with rebase and pushes. Arguments are added to the message:
`chore: sync dotfiles (your text)`.

## How to run it

1. Look first, because `dotsync` commits everything and the repo is **public**:

   ```bash
   git -C ~/dotfiles status --short
   git -C ~/dotfiles diff
   ```

   Read new (untracked) files too. If you see a key, token or password, or a
   change that looks unintended, stop and ask.

2. Run it. Your shell may not load aliases, so source the file:

   ```bash
   source ~/.bash_aliases && dotsync "short description"
   ```

3. Confirm it worked: `git -C ~/dotfiles status -sb` should show
   `main...origin/main` with no changes. Report what was pushed.

Sync only when the user asks. If the pull hits a conflict, show it to the user
and do not force push.

## Adding a new config folder

`dotadd <name>` moves `~/.config/<name>` into the repo and links it back. It does
not commit. Check the listed files for secrets before syncing.
