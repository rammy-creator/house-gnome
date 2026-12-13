# Filling the DoraHacks form — field by field

The form is **"Create a new Build"**. Work top to bottom. Everything you need to
copy is in this file. Do not retype anything.

Leave these blank for now — we add them with **Edit** later:
- **Video** (we record it after the redeploy, so the video shows a working build)
- **Website** (we host the client on mainnet first)

---

## 1. Upload Logo

Click **Upload Logo** and choose:

```
web/logo-512.png
```

It is in the `house-gnome` folder, inside `web`. 512×512, 288 KB. Already made.

---

## 2. Name of your Build

```
House Gnome
```

---

## 3. Brief description of this Build

```
A perfect opponent that lives on-chain. You cannot beat it, you can only draw — and when you lose, it tells you the exact ply where your draw died and the square that would have held it.
```

---

## 4. Tags

Pick these if they are offered (exact wording may vary):

```
Gno.land · GameFi · Gaming · Blockchain · Smart Contracts · Go
```

If the list is fixed and none match, choose the closest game or Web3 tag.
**Do not tag AI** — we do not use AI anywhere, and a judge will check.

---

## 5. Team Info

Open it. Enter your name or handle. One person is fine — teams of one can submit.

---

## 6. Links

| Button | What to paste |
|---|---|
| **+ GitHub Repo** | `https://github.com/rammy-creator/house-gnome` |
| **+ Other** | `https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1` |

On the **+ Other** one, put this as the label: `Live realm (testnet, gnoweb)`

Leave **+ Video**, **+ Website**, **+ X**, **+ LinkedIn** empty.

> **Label it what it is.** That path is live on Onyx, but it is the *pre-engine* build: the page
> renders, and its in-page game links are dead until the redeploy. After the redeploy, prepend
> the mainnet link (section 9) and this testnet link becomes a bonus, not the headline.

---

## 7. Contact Info

Visible only to organisers. Put your email. It is never shown publicly.

---

## 8. "Describe your Build" (the big box)

This box accepts Markdown. Paste everything between the lines below, starting at
`**House Gnome is a perfect opponent`.

> ⚠️ The description contains a table. If the rich-text editor mangles it, switch
> the editor dropdown from **Normal** to **Markdown** before pasting.

---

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
| `NewGame()` | 2,494,434 |
| First `Move` (VM warms the engine) | 330,041,157 |
| Second `Move` | 36,624,071 |
| Later moves | 1,968,830 – 9,084,378 |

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
| `web/` | Browser client with the Adena wallet. No game logic — it renders what the chain returns. | — |

**67 tests, all passing.** Lint clean. No failures.

## Honest limits

- **Tic-tac-toe is solved, and perfect play is table stakes.** The achievement is not winning
  the game — it is proving the opponent never loses, generalising it as a package, and turning
  a loss into something a player learns from.
- **The exhaustive proof cannot run on chain.** Enumerating the position space costs
  1,632,061,536 gas and one naive evaluation exceeds the 10,000,000,000-gas block cap. The proof
  is a test-suite call. The opponent's affordability comes from the fast path.
- **Only 3x3 classic and misère are proved unbeatable.** The wider ruleset is search under a
  node budget and makes no claim of perfection.
- **No money is at stake.** Free to play by design: the realm holds no funds, takes no stake
  and moves no GNOT.

## Links

- Live realm (testnet): https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1
- Source: https://github.com/rammy-creator/house-gnome
- Judge's path: `JUDGE.md` in the repo

## Built with

Gno, Go, Adena wallet, vanilla HTML/CSS/JS

---

## 9. Create

Click **Create** (top right).

### If it refuses because a Video is required

Stop. Do not fabricate one. Tell me the exact error and we record a real 60-second
one first.

### If it saves

Tell me. Then the card exists, and we move to the next thing: getting the code
onto GitHub as real folders.

---

## After it saves — the two lines that must go at the top of Details

Once the mainnet deploy is done (a few steps from now), open
**My BUIDLs → House Gnome → Edit → Details** and put these two lines at the very
top, exactly as written:

```
Mainnet deployment link: [gnoweb URL]
Mainnet realm or package path: [gno.land/r/...]
```

The rules require those two lines. They are how a judge finds the final version,
and they are checked before the 18 December deadline.
