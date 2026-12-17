
# Yazi
function y() {
    local tmp cwd
    tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}

# Commit and push ~/dotfiles. Arguments are added to the commit message.
dotsync() (
  msg="chore: sync dotfiles${*:+ ($*)}"
  cd ~/dotfiles || exit
  git add -A
  git status --short
  git diff --cached --quiet || git commit -m "$msg" || exit
  git pull --rebase && git push
)

# Move ~/.config/<name> into ~/dotfiles and link it back
dotadd() {
  local name=${1%/}
  local src=~/.config/$name pkg=~/dotfiles/$name
  if [[ -z $name || $name == */* || $name == .* ]]; then
    echo "usage: dotadd <folder in ~/.config>" >&2; return 2
  fi
  [[ -d $src && ! -L $src ]] || { echo "dotadd: $src is not a folder, or is already linked" >&2; return 1; }
  [[ ! -e $pkg ]] || { echo "dotadd: $pkg already exists" >&2; return 1; }
  [[ -z $(find "$src" -name .git -print -quit) ]] || { echo "dotadd: $src contains a git repository; not moving it" >&2; return 1; }

  mkdir -p "$pkg/.config" && mv "$src" "$pkg/.config/" || return 1
  if ! stow -d ~/dotfiles -t ~ "$name"; then
    mv "$pkg/.config/$name" "$src" && rmdir "$pkg/.config" "$pkg"
    echo "dotadd: stow failed; $src was put back" >&2; return 1
  fi

  echo "Added $name. Check these for secrets before running dotsync:"
  (cd "$pkg" && find . -type f | sed 's|^\./|  |')
}

# Dual boot: reboot once into the chosen OS
alias reboot-windows='reboot-to "Windows Boot Manager"'
alias reboot-ubuntu='reboot-to Ubuntu'
