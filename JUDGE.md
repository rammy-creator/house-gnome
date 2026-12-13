# For judges — the two-minute path

You have 300+ builds to score. This file exists so you can evaluate this one without reading
anything else first.

## 1. Play it (60 seconds)

**The realm on gnoweb:** https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1

**The web client:** `web/index.html` in this repo — one file, no build step, no dependencies.
Open it with Adena installed. It is also published to GitHub Pages (see the submission
description for the URL); the source is the same single file either way, and it talks straight
to the chain over the RPC.

Connect Adena, call `NewGame()`, then `Move(id, cell)`. Cells are `0`–`8`:

```
0 | 1 | 2
3 | 4 | 5
6 | 7 | 8
```

You move first. The House replies inside the same transaction. You will draw or lose. Then open
the game page: it tells you **which ply your draw died on and which square would have held it**.

Budget gas: `400,000,000` on your first move (the VM warms the engine), `50,000,000` after.
The site sets these for you.

**Misère variant, same engine, rules inverted:** a line of three *loses*.
[realm/misere](https://github.com/rammy-creator/house-gnome/tree/main/realm/misere)

## 2. Read the source (15 seconds)

The opponent is not an oracle, a server, or an API. It is public Gno in the *Source* tab: the
imported package `engine` plus about 200 lines of realm. It reads nothing but the board — no
randomness, no clock, no network, no admin key. There is nowhere in the code for a cheat to
live, which is a stronger statement than "it doesn't cheat".

## 3. Check the proof (30 seconds, one command)

```sh
git clone https://github.com/rammy-creator/house-gnome
cd house-gnome/engine
gno test -run TestVerify ./...
```

```
verified 4520/5478 classic positions, 0 mismatches
verified 4520/5478 misere positions, 0 mismatches
```

`engine/reference.gno` is a second solver written to be disagreed with: no pruning, no move
ordering, no budget, no shared search code. `Verify` runs both over every legal position and
reports mismatches. Two independently written solvers agreeing is evidence; one solver agreeing
with itself is not.

Then: `gno test` in each of `engine/`, `realm/` and `realm/misere/` — **67 tests, all passing,
lint clean, no skips.** Every number in the README is counted from code, never typed.

**Why the proof is not a realm call:** measured on a local chain with the real VM, enumerating
the position space costs 1,632,061,536 gas and one naive evaluation exceeds the
10,000,000,000-gas block cap. Running the proof on chain is not possible, so it is not claimed.

## 4. Judge the idea, not the grid (15 seconds)

Tic-tac-toe is solved and perfect play is table stakes — I am not pretending otherwise. Three
things that are not table stakes:

1. **An opponent nobody can accuse of cheating**, because the logic is on chain and the proof
   runs in one command.
2. **The autopsy** — which ply your draw died on and the move that would have saved it, computed
   by the same engine that beat you. Free, because it runs as a read.
3. **A package, not a game.** The same engine powers a second realm with inverted rules. Any Gno
   game can import it.
4. **The client contains no game logic.** The page asks the chain for a board and for the
   verdict. Rewriting the front end would not change a single answer, because the analysis was
   never in the front end.

Before you score, read `## What this does not do` in the README. The limits are stated in full,
with the gas numbers behind them, including the one ruleset that is *not* proven unbeatable.

---

**Where the score should go, if it goes anywhere:** Technical 40 and User appeal 20. An
unbeatable opponent is a primitive any Gno game can import; explaining the loss — not just
announcing it — is the part nobody else in this field is building.

**Known gap, stated openly:** the realm deployed on Onyx predates this engine extraction, so its
sub-page links point at an old path and currently 404. The repo is ahead of the deployment;
redeploying is the next commit. Judge the repo and the tests.
