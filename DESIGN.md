# Ziveta - Daily Logic Puzzles

App in inglese, offline, senza login. Android, Godot.

## Giochi
| Gioco | Regola |
|---|---|
| Crowns | una corona per riga, colonna e colore; le corone non si toccano |
| Sun & Moon | metà soli e metà lune per riga e colonna; mai tre uguali di fila |
| Pixels | numeri sui bordi: colora le celle e scopri il disegno |
| Trail | un unico percorso che tocca i numeri in ordine e riempie la griglia |

Ogni gioco ha un percorso a livelli e un puzzle del giorno. Ogni puzzle deve avere una sola soluzione.

## Vite (in comune)
- Massimo 5; una ricarica ogni 30 minuti.
- 3 errori in un livello = livello fallito = -1 vita.
- Con un annuncio premiato: +1 vita.

## Pet (Ziv, nome modificabile)
- Cibo e acqua da 0 a 100; cibo -4/ora, acqua -5/ora, calcolati anche ad app chiusa.
- Entrambi sopra 60: +20% monete. Sotto 20: aspetto triste. Il pet non muore mai e non si perdono skin.

| Oggetto | Effetto | Come si ottiene |
|---|---|---|
| Acqua | +30 acqua | gratis, 3 al giorno |
| Kibble | +25 cibo | negozio (20 monete), regalo giornaliero |
| Juice | +40 acqua | negozio (15 monete) |
| Berry | +30 cibo, +10 acqua | crate di fine livello |
| Star cake | riempie tutto | Star Crate del 7° giorno |

## Crate
A ogni livello: monete, a volte cibo, a volte una skin. L'annuncio si sceglie PRIMA di aprire.

| | Normale | Con annuncio | Star Crate |
|---|---|---|---|
| Probabilità di skin | 10% | 35% | 100% |
| Comune | 80% | 45% | 0% |
| Rara | 17% | 40% | 60% |
| Epica | 3% | 14% | 32% |
| Leggendaria | 0% | 1% | 8% |

Skin doppia: diventa monete. Le probabilità sono mostrate in app.

## Streak
- Vale con almeno un puzzle risolto nel giorno.
- 3 salvataggi al mese, usati in automatico, non si accumulano, ricaricati il giorno 1.
- Ogni giorno un regalo; ogni 7 giorni lo Star Crate.

## Annunci
- Interstitial ogni 6 livelli completati, solo tra un livello e l'altro.
- Premiati (sempre facoltativi): +1 vita, crate potenziato.
- Per ora una funzione finta che concede subito il premio; AdMob si collega dopo.

## Tutorial (primo avvio, saltabile)
1. Incontri il pet e gli dai un nome.
2. Primo Crowns guidato su griglia piccola, mossa per mossa.
3. Primo crate, con una skin comune garantita.
4. Dai da mangiare al pet.
5. Streak, vite e salvataggi in una schermata.

## Da decidere
- Pubblico: proposto 13+ (un'app per bambini ha regole pubblicitarie più strette).
- Senza login, disinstallando si perdono i progressi (salvo backup di Android, da verificare).
- Nome "Ziveta": non ancora controllato su Play Store e marchi.
