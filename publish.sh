#!/bin/zsh
# press.micgames.net: the press kits of Mic Games' Steam games, served by GitHub Pages from this folder's repo.
# Copies each game's built press kit in, points its canonical links at this site, and force-pushes one fresh commit.
#   ./publish.sh                    all six
#   ./publish.sh financelife        one (bagdrop | grandavenue | corruptstate | financelife | ferryline | teacherofthenile)
#   NO_PUSH=1 ./publish.sh          copy only, push nothing
# Build a kit first with its game's script:
#   bagdrop      monorepo-rnapps/airfield/Tools/presskit/make.sh       → airfield/Builds/press/presskit
#   grandavenue  hotel-simulator/Tools/presskit/make.sh                → Builds/press/presskit
#   corruptstate corrupt-tycoon/tools/presskit/make.sh                 → build/press/presskit
#   financelife  finance-life/tools/presskit/make.sh                   → build/press/presskit
#   ferryline    ferry-simulator/Unity/tools/presskit/make.sh          → Unity/generated/press/presskit
#   teacherofthenile monorepo-rnapps/pharaoh/Tools/presskit/make.sh   → pharaoh/Builds/press/presskit
# Why one commit: Pages serves the tree, and a history of 60–90 MB zips would soon push the repo past GitHub's 1 GB.
# Every file must stay under GitHub's 100 MB limit (the zips are 34–83 MB).
set -uo pipefail
cd "${0:A:h}"
P=$HOME/Desktop/projects
typeset -A SRC=(
  bagdrop      $P/monorepo-rnapps/airfield/Builds/press/presskit
  grandavenue  $P/hotel-simulator/Builds/press/presskit
  corruptstate $P/corrupt-tycoon/build/press/presskit
  financelife  $P/finance-life/build/press/presskit
  ferryline    $P/ferry-simulator/Unity/generated/press/presskit
  teacherofthenile $P/monorepo-rnapps/pharaoh/Builds/press/presskit
)
games=("$@"); (( $# )) || games=(bagdrop grandavenue corruptstate financelife ferryline teacherofthenile)
for g in $games; do
  src=${SRC[$g]:-}
  [[ -n $src ]] || { echo "unknown game $g (bagdrop, grandavenue, corruptstate, financelife, ferryline, teacherofthenile)"; exit 1; }
  [[ -f $src/index.html ]] || { echo "no press kit at $src: build it first"; exit 1; }
  rsync -a --delete --exclude .DS_Store "$src/" "$g/presskit/"
  sed -i '' "s#https://micgames.net/$g/presskit#https://press.micgames.net/$g/presskit#g" "$g/presskit/index.html" "$g/presskit/press-release.md"
  big=$(find "$g/presskit" -type f -size +95M)
  [[ -z $big ]] || { echo "over GitHub's 100 MB file limit: $big"; exit 1; }
  echo "$g ← $src ($(du -sh "$g/presskit" | cut -f1))"
done
[[ ${NO_PUSH:-} == 1 ]] && exit 0

git checkout -q --orphan next || exit 1
git add -A && git commit -q -m "Press kits $(date +%F)" || exit 1
git branch -D main >/dev/null 2>&1; git branch -m main
git -c http.postBuffer=524288000 push -f origin main && echo "pushed: https://press.micgames.net/ (Pages takes a minute or two)"
