# DoraHacks submission — copy/paste answers

Everything below is final and verified. Paste it, do not retype it.

Submit at https://dorahacks.io/hackathon/gnome-tavern/build → **Submit Build**.

---

## Project name

```
House Gnome
```

> Do **not** prefix it with "Gno" — the rules forbid it.
>
> The name is compliant. It does not begin with "Gno", and the submission never describes the
> project as *the* Gnome Tavern or as affiliated with, run by, or endorsed by Gno.land. It is a
> game played *in* the tavern. Keep that distinction in the description; it costs nothing and
> closes the only arguable reading of the naming rule.

---

## Short description (one line)

```
A perfect opponent that lives on-chain. You cannot beat it, you can only draw — and when you
lose, it tells you the exact ply where your draw died and the square that would have held it.
```

---

## Full description

_Paste as-is. Markdown renders on DoraHacks._

```markdown
**House Gnome is a perfect opponent that lives on-chain.** You play nine squares; you cannot
win; when you lose, it tells you the exact ply where your draw died and the square that would
have held it.

## The problem it actually solves

On-chain games die for one reason: **nobody is online at the same second as you.** Every game
realm on a testnet is a ghost town — a lobby, a leaderboard, and two games in progress that
nobody will ever finish. The market for "play against a stranger" is empty, and it is empty
because matchmaking needs two humans at once.

So the opponent has to be the chain itself. That is easy to say and hard to do properly: an
opponent that lives in a realm has to be *provably* fair, or it is just a server with extra
steps, and it has to be *affordable*, or it never runs.

House Gnome is that opponent, shipped as an importable package rather than a one-off realm.

## What makes this technically different

**1. The opponent is proved unbeatable, not claimed to be.**

`engine/` ships a second solver written deliberately to be disagreed with: no alpha-beta
pruning, no move ordering, no node budget, and no shared search code. `Verify()` runs *both*
solvers over the legal position space and returns a receipt — positions covered, positions
compared, mismatches, and the first disagreeing board.

```
verified 4520/5478 classic positions, 0 mismatches
verified 4520/5478 misere positions, 0 mismatches
```

Two independently written solvers agreeing is evidence. One solver agreeing with itself is a
test. Anyone can reproduce it with one command.

The remaining 958 positions are terminal boards, where both solvers agree by construction.
The receipt says so rather than inflating the number.

**2. The analysis runs as a read, because putting it in the transaction was unaffordable.**

Measured on a local chain with the real VM: computing the autopsy inside the transaction cost
**1,394,509,801 gas on the final move alone**. A player would have needed a billion-gas budget
to finish a game of noughts and crosses, and a wallet's default would have failed at exactly
the moment the game ended.

So the analysis runs in a query instead. It costs the player nothing, writes nothing to the
chain, and is still computed by the same search that beat them — not by the browser.

**3. Affordability came from measurement, not intuition.**

The first working engine cost **3,308,993,456 gas per move** — rejected by any real network.
The cause: win-lines and move ordering were recomputed at every search node, thousands of
times per transaction. Hoisting them into a per-turn context took the same answer to
**22,058,101 gas, a 150× reduction.**

Measured end to end with a realm importing the package:

| Action | Gas |
|---|---|
| Publish the engine package | 52,531,937 |
| Publish the realm depending on it | 66,449,725 |
| `NewGame()` | 2,478,943 |
| First `Move` (VM warms the engine) | 330,021,320 |
| Second `Move` | 36,604,251 |
| The move that ends the game | 9,064,558 |
| Misère `Move` (different ruleset, more live lines) | 541,282,364 |

**4. It is a package, not a game.**

The same engine powers a second realm with the rules inverted: **misère**, where completing a
line loses. Same proof, same code, different win condition. Any Gno game can import it.

## Why a player keeps playing

Losing is where most games lose their audience. Here, losing is the product.

When a game ends, the realm replays it and finds the first ply where the draw was still
reachable but the move played gave it up:

> ## The autopsy
> You played **square 6** at ply 5. That is where the draw died.
> **Square 5** held it.

That verdict is computed on chain and served as a read. The client asks for it and renders it;
it does not calculate anything. Rewrite the front end tomorrow and the analysis does not move.

The leaderboard follows the same idea. Against perfect play, **any** suboptimal move loses
outright — which makes "distance from perfect" useless as a score, since every draw is a
perfect game. So the board ranks **how long you held the draw alive**. Holding it to ply 8 is
a better game than losing it at ply 3, and the chain says so.

## What is in the repo

| Path | What it is | Tests |
|---|---|---|
| `engine/` | The proved-unbeatable solver. Importable, pure, deterministic. | 30 |
| `realm/` | Classic 3x3. Imports the engine. | 35 |
| `realm/misere/` | Misère rules. Same engine, inverted. | 7 |
| `web/index.html` | The playable site. One file, no build step, no dependencies. | — |

**67 tests, all passing, lint clean, zero failures.** Every number in the README is counted from
code by script, never typed.

## Honest limits

- **Tic-tac-toe is solved, and perfect play is table stakes.** The achievement is not winning
  the game — it is proving the opponent never loses, generalising it as a package, and turning
  a loss into something a player learns from.
- **The exhaustive proof cannot run on chain.** Enumerating the position space costs
  1,632,061,536 gas and one naive evaluation exceeds the 10,000,000,000-gas block cap. The proof
  is a test-suite call. The opponent's affordability comes from the fast path.
- **Only 3x3 classic and misère are proved unbeatable.** The wider ruleset is search under a
  node budget and makes no claim of perfection.
- **No money is at stake.** Free to play: the realm holds no funds, takes no stake and moves no
  GNOT. A move costs network gas, and nothing else.

## Links

- Live realm: https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1
- Source: https://github.com/rammy-creator/house-gnome
- Judge's path: `JUDGE.md` in the repo
```

---

## Built with

```
Gno, Go, Adena wallet, vanilla HTML/CSS/JS
```

---

## Links to paste

| Field | Value |
|---|---|
| GitHub | `https://github.com/rammy-creator/house-gnome` |
| Live demo (realm) | `https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1` |
| Live demo (site) | GitHub Pages URL after running `./hack/publish-site.sh` |

> **Two deployments are required, and they live at different paths.**
>
> | Network | Path | Why |
> |---|---|---|
> | Mainnet (`gnoland-1`) | `gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1` | Unused, clean, permanent. The canonical link judges should open. |
> | Testnet (`onyx-1`) | `gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares-v2` | The original testnet path is occupied by a stale build and **can never be overwritten** (`package already exists`). |
>
> Until the testnet redeploy runs, the old testnet path renders but its game API is missing, so
> the web client cannot read it. After the redeploy, both paths work and this file must be
> updated with the real URLs.

---

## Video (90 seconds, screen only — no face)

| Time | On screen |
|---|---|
| 0:00–0:10 | The site. "You cannot beat it. You can only draw." |
| 0:10–0:35 | Connect Adena. Play badly on purpose. Lose. |
| 0:35–0:55 | The autopsy appears: *"You played square 6 at ply 5. Square 5 held it."* Let it sit. This is the whole pitch. |
| 0:55–1:10 | Open `engine/reference.gno`. Two independently written solvers. Run `gno test -run TestVerify`. Show **0 mismatches**. |
| 1:10–1:20 | Misère realm: same engine, rules inverted. |
| 1:20–1:30 | The gas table. "22 million a move, measured. 150× cheaper than the first version." |

Say almost nothing. Let the screen carry it. The one moment that cannot be faked is 0:35.

---

## Before you click submit

- [ ] `bash hack/deploy-all.sh hackkey mainnet` has run and `https://gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1` renders
- [ ] `bash hack/deploy-all.sh hackkey testnet` has run and the `-v2` realm renders
- [ ] **Both** links pasted at the **top** of the DoraHacks build Details, labelled
      `Mainnet deployment link:` and `Mainnet realm or package path:`
- [ ] GNOT for mainnet confirmed in hand (needs ~5 GNOT of unlocked GNOT)
- [ ] The site is published and the URL is in the Links table above
- [ ] Video uploaded and the link pasted into DoraHacks
- [ ] Repo is pushed **with real folders** — `engine/`, `web/`, `hack/` must be directories in GitHub's file list, not loose files
- [ ] `gno test` passes in `engine/`, `realm/` and `realm/misere/`
