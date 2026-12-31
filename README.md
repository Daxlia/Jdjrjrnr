# Ziveta - Daily Logic Puzzles

16 puzzle con un pet in pixel art. Godot 4.8 + GDScript. Versione web: `daxlia.com/games/ziveta/`.

## Pubblicazione (Cloudflare Pages)
- Branch: `claude/web`
- Comando di build: nessuno
- Cartella di output: `public`

La build pronta e' gia' in `public/games/ziveta/`. Dopo una modifica al codice va rigenerata con
`GODOT=/percorso/godot tools/build_web.sh` (servono i template di esportazione web) e caricata.

## Prove
- `godot --headless -s tests/test.gd` livelli dei 16 giochi
- `godot --headless -s tests/flow.gd` schermate, crate, cuori (usare una HOME di prova: scrive il salvataggio)

## Ancora finto
Gli annunci danno il premio senza mostrare nulla. Sul web AdMob non funziona: servira' AdSense (o simile).
