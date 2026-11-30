#!/bin/bash
# push-part.sh (Mac)
# Pushes one person's part of one sprint to the new NAAP repo, one commit per file, on that person's branch.
# The list of files is in plan.txt next to this script.
# Run from anywhere:
#   bash ~/naap-blueprint/sprints/push-part.sh Rujab 1

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(dirname "$HERE")"
case "$(echo "$1" | tr '[:upper:]' '[:lower:]')" in
  sabin) PERSON=Sabin ;; rujab) PERSON=Rujab ;; unish) PERSON=Unish ;; *) PERSON= ;;
esac
SPRINT="$2"
if [ -z "$PERSON" ] || { [ "$SPRINT" != 1 ] && [ "$SPRINT" != 2 ]; }; then
  echo "Say who and which sprint, for example:  push-part.sh Rujab 1"; exit 1
fi
if [ "$SPRINT" = 1 ]; then FROM="$HERE/sprint-1"; else FROM="$ROOT"; fi
ORDER=("1|Sabin" "1|Rujab" "1|Unish" "2|Sabin" "2|Rujab" "2|Unish")

DST="$HOME/NAAP-git"
if [ ! -d "$DST/.git" ]; then
  git clone -q https://github.com/sabinramtel/NAAP.git "$DST" || { echo "Clone failed. Nothing changed."; exit 1; }
fi
cd "$DST" || exit 1
git config core.pager ""
EMAIL="$(git config user.email)"
if [ -z "$EMAIL" ]; then
  echo "Git doesn't know your email yet. Run these two lines, then run this again:"
  echo "  git config --global user.name \"$PERSON\""
  echo "  git config --global user.email \"the email on your GitHub account\""
  exit 1
fi
echo "Committing as $(git config user.name) <$EMAIL>"
git fetch -q --prune origin || { echo "Couldn't reach GitHub. Nothing changed."; exit 1; }

# The person before you in the order must already be merged into main.
for i in "${!ORDER[@]}"; do
  if [ "${ORDER[$i]}" = "$SPRINT|$PERSON" ] && [ "$i" -gt 0 ]; then
    PREV="${ORDER[$((i-1))]}"
    while IFS='|' read -r s p f m; do
      if [ "$s|$p" = "$PREV" ] && ! git cat-file -e "origin/main:$f" 2>/dev/null; then
        echo "Wait until ${PREV#*|}'s Sprint ${PREV%%|*} pull request is merged into main. Nothing changed."; exit 1
      fi
    done < <(grep -v '^#' "$HERE/plan.txt")
  fi
done

# This folder is only for pushing, so start clean from the latest main.
git checkout -q -f -B "$PERSON" origin/main

made=0
while IFS='|' read -r s p file message; do
  [ "$s" = "$SPRINT" ] && [ "$p" = "$PERSON" ] || continue
  if [ ! -f "$FROM/$file" ]; then echo "Missing: $file"; continue; fi
  mkdir -p "$(dirname "$file")"
  cp "$FROM/$file" "$file"
  git add -- "$file"
  if git diff --cached --quiet; then echo "No change: $file"; else git commit -q -m "$message"; made=$((made+1)); fi
done < <(grep -v '^#' "$HERE/plan.txt" | tr -d '\r')

if [ "$made" -eq 0 ]; then echo "Nothing new to push."; exit 0; fi
echo "$made commits made on the $PERSON branch for Sprint $SPRINT."
git --no-pager log --oneline -n "$made"
git push --force origin "$PERSON"
echo
echo "Next: on GitHub open a pull request from $PERSON into main and merge it with Create a merge commit."
