# press.micgames.net

Press kits for Mic Games' Steam games, served by GitHub Pages from this repo (branch `main`, root; custom domain in
`CNAME`, DNS: `press` CNAME → the GitHub Pages host of the account).

- `bagdrop/presskit/`, `grandavenue/presskit/`, `corruptstate/presskit/`, `financelife/presskit/`, `ferryline/presskit/`, `teacherofthenile/presskit/` are copies of each game's built press kit;
  `./publish.sh [game…]` refreshes them and force-pushes a single commit (see the script's header).
- `index.html` lists the kits.
- micgames.net keeps a small redirect page at each old address (`micgames.net/<game>/presskit/`), so links already
  sent to the press still work; the home page links here directly.
