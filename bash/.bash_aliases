
# Yazi
alias y='yazi'

# Commit and push ~/dotfiles
dotsync() (
  cd ~/dotfiles || exit
  git add -A
  git status --short
  git diff --cached --quiet || git commit -m "chore: sync dotfiles" || exit
  git pull --rebase && git push
)
