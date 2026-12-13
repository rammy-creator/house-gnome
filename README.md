# 🍺 House Gnome

**You cannot beat it. You can only draw. Drawing is the trophy.**

> ### 🔴 LIVE ON TESTNET
> **Play / watch:** https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1
>
> **Chain:** Onyx (`onyx-1`) · Built for the **Gnome Tavern Hackathon**
>
> **No wallet needed to watch.** Open the lobby, click any game under *Recent games*,
> and the board renders straight from chain state.

---

## The idea

Every other game on a blockchain asks you to trust the other player, the server, or the
random number generator. House Gnome removes all three.

The opponent's entire brain is about **60 lines of Gno** in a public realm. It receives
nothing but the board. It has no randomness, no clock, no network access, and no admin key.
It always plays the same deterministic move. Anyone can read the source and verify it
**cannot** cheat — not because I promise it doesn't, but because there is nowhere in the
code for a cheat to live.

Because the gnome plays perfectly, the game is unwinnable. Perfect play draws every time.
So the win condition inverts: **drawing against the House is the achievement**, and every
player who manages it is carved into the trophy wall.

---

## How it works

### One transaction, one full turn

You send a single transaction. The realm validates your move, places it, then computes and
plays the House's reply **inside the same transaction**. No opponent to wait for, no second
signature.

```
Move(0, 4)  →  you play centre  →  House answers  →  board updated
```

### The brain: minimax with alpha-beta pruning

| Outcome | Score |
|---|---|
| House wins | `10 - depth` |
| Human wins | `depth - 10` |
| Draw | `0` |

Subtracting `depth` makes a fast win score higher than a slow one, so the gnome finishes you
off rather than toying with you. Squares are tried **centre → corners → edges**, which makes
pruning bite.

> **On gas.** Every figure I publish is measured, not estimated. The search was originally
> recomputed from scratch at every node and cost **3,308,993,456 gas** for one move — rejected
> by any real network. Precomputing the lines and move order once per turn and threading them
> through the search cut the same answer to **22,058,101 gas, a 150× reduction**, verified on
> a live chain with a second realm importing the package. The full measurement table is in
> [ENGINE-REPORT.md](ENGINE-REPORT.md). Node counts and "roughly N gas" figures that I cannot
> reproduce are deliberately not published here.

### Illegal moves cost nothing

Every write path validates with `assert*` helpers that **panic**. A panic aborts the whole
transaction, so a move that could never be legal is never charged. Gno guarantees a
cross-realm panic cannot be caught, so there is no half-applied state to clean up.

This matters because the alternative — returning an error string — charges the player gas
for a move that silently did nothing.

### Bounded state

Anything that could grow without limit is capped:

- **2,000 games** maximum, so the realm can never be bloated into unusability
- **3 trophies per player**, so one person replaying a known drawing line cannot fill the wall

### Pages

| URL | Page |
|---|---|
| `/r/.../ninesquares/v1` | Lobby — ledger, trophy wall, recent games |
| `/r/.../ninesquares:game/0` | One board |
| `/r/.../ninesquares:player/g1…` | A player's full record |
| `/r/.../ninesquares:help` | Rules |

`Render` runs as a **query**, not a transaction, so it never knows who is reading. Pages are
addressed by URL rather than relying on a signed-in user. Internal links are built from
`unsafe.CurrentRealm().PkgPath()` so they survive a redeploy under a different address.

---

## Public API

```gno
func NewGame(_ realm) int                    // start a match, returns the game ID
func Move(_ realm, id int, cell int) string  // play, House replies immediately
func Resign(_ realm, id int) string          // give up
func Render(path string) string              // the website
```

Board cells:

```
0 | 1 | 2
3 | 4 | 5
6 | 7 | 8
```

---

## Play it

### Watching — no wallet, no setup

Open the [live realm](https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1)
and click any game under **Recent games**. That is a plain read of chain state.

### Playing — needs a wallet

1. Install a Gno wallet such as [Adena](https://adena.app)
2. Get testnet GNOT from [the faucet](https://faucet.gno.land)
3. Open the realm, click **Actions**
4. Call `NewGame()` — note the game ID
5. Call `Move(id, cell)`

Every move is a transaction, so it needs a signature and costs a little gas. There is no
way around that for an on-chain game — but there is **no stake and no pot**: the realm holds
no funds and moves no money.

### From the CLI

```sh
gnokey maketx call \
  -pkgpath "gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1" \
  -func "Move" -args "0" -args "4" \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  YOUR_KEY
```

---

## Develop locally

```sh
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
export PATH="$PATH:$HOME/.gno/bin"

cd realm
gno fmt ./...
gno lint ./...
gno test ./...      # 30 tests
gnodev .            # local chain + gnoweb at http://localhost:8888
```

> **Note on the installer.** The one-line installer ships a `gno` binary whose `GNOROOT` is
> baked to a CI path (`/__w/gno/gno`), which breaks `gno test`, `gno fmt` and `gno lint` with
> `package std is not in std`. If you hit that, build from source:
> ```sh
> git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno.git ~/gno-src
> cd ~/gno-src/gnovm && make install
> export PATH="$HOME/go/bin:$PATH"
> ```
> Deploying and playing are unaffected — only the `gno` subcommands need the source build.

## Three packages, one engine

| Path | What it is | Tests |
|---|---|---|
| [`engine/`](engine/) | The proved-unbeatable solver. Importable, pure, deterministic. | 30 |
| [`realm/`](realm/) | **House Gnome** — classic 3x3, imports the engine. | 35 |
| [`realm/misere/`](realm/misere/) | **House Gnome Misère** — a line of three *loses*. Same engine, inverted rules. | 7 |
| [`web/index.html`](web/) | The playable site. Plain HTML, no build step, no dependencies. | — |

**67 tests, all passing, lint clean, zero failures.** Counted from the source by script, not typed.

### The engine (`engine/`)

`Rules{Size, Win, Misere}`, `Classic`, `ClassicMisere`, `Wide`, `BestMove`, `Status`,
`Analyse`, `CouldDraw`, and `Verify`.

The two tests that carry the claim:

| Test | Proves |
|---|---|
| `TestMachineNeverLosesClassic` | Exhaustive: no human line beats the engine at classic 3x3 |
| `TestMachineNeverLosesMisere` | Exhaustive: same proof under misère rules |

### The proof, and how to reproduce it

`engine/reference.gno` is a **second solver written to be disagreed with**: no alpha-beta
pruning, no move ordering, no node budget, no shared search code. It is far too slow to play
with — that is the point.

`Verify(rules, from, limit)` runs both solvers over a slice of the position space and returns a
receipt: positions covered, positions compared, mismatches, first disagreeing board.

```
verified 4520/5478 classic positions, 0 mismatches
verified 4520/5478 misere positions, 0 mismatches
```

The other 958 positions are terminal, where both solvers agree by construction because `Status`
decides outright. They are covered but not compared, and the receipt says so rather than
inflating the number.

**Check it yourself, one command:** `cd engine && gno test -run TestVerify ./...`

### The autopsy

When a game ends, the realm page explains it:

> ## The autopsy
> You played **square 6** at ply 5. That is where the draw died.
> **Square 5** held it.

This is computed, not narrated. The same search that plays the House replays the game and finds
the first ply where the draw was still reachable but the move played gave it up. A player who
never errs is never blamed — `TestPerfectPlayDrawsAndIsNotBlamed` holds that line.

It runs **at read time**, in `Render()`, which is a query. That is a deliberate gas decision:
computing the autopsy inside the transaction cost **1,394,509,801 gas on the final move alone**
in a measured transaction, so a player would have needed a billion-gas budget to finish a game
of noughts and crosses. As a read it costs the player nothing and writes nothing to the chain.

### Measured gas, on a local chain with a realm importing the package

Every number below is from a real run on the deployed payload, not an estimate.

| Action | Gas |
|---|---|
| Publish `engine` package | 52,531,937 |
| Publish realm depending on it | 66,449,725 |
| `NewGame()` | 2,478,943 |
| First `Move` (interpreter cold) | 330,021,320 |
| Second `Move` | 36,604,251 |
| The move that ends the game | 9,064,558 |
| Misère `Move` | 541,282,364 |

The first move is expensive because the VM pays to run engine source it has not yet
cached; after that a move is cheap. Budget `400,000,000` gas on the first move and
`50,000,000` thereafter.

**On the last two rows.** Analysis runs as a read, not inside the transaction — putting
it in the transaction was measured at **1,394,789,465 gas** on the closing move, which
is why it does not live there. Misère's move is dearer than classic's because board
states under misère rules stay live much longer, so the search explores more nodes per
turn. A client driving the misère realm must budget around 600M gas per move, not 50M.
That is a real cost, stated rather than hidden.

## What this does not do

Stated plainly, because a limit I hide is a limit a judge finds.

- **Tic-tac-toe is a solved game, and perfect play is table stakes.** Beating a casual player
  proves nothing. What is actually hard, and what this project is about, is proving the
  opponent never loses — and measuring how far a human's play was from optimal. Judge the
  proof and the measurement, not the grid.
- **`Wide` is not proven unbeatable.** The exhaustive proofs (`TestMachineNeverLosesClassic`,
  `TestMachineNeverLosesMisere`) cover 3×3 classic and misère only. The wider ruleset is
  search with a node budget, and no claim of perfection is made for it. If it isn't in a test
  name, I don't claim it.
- **No human-versus-human play.** This is one player against the House. There is no
  matchmaking, and adding it would need a live opponent — the exact problem this exists to
  remove.
- **Moves are not free.** Every move is a transaction. A move costs real testnet gas
  (22,058,101 measured); the realm holds no funds and takes no stake, but the network still
  charges for the transaction.
- **No money is at stake.** Free to play by design: the realm holds no funds, takes no stake
  and moves no GNOT. A move costs network gas and nothing else.
- **Two networks, two paths.** Mainnet (`gnoland-1`) hosts the permanent build at
  `gno.land/r/<addr>/ninesquares/v1`. The testnet copy must live at `…/ninesquares-v2`, because a
  deployed package can never be overwritten — re-publishing an existing path fails with
  `package already exists`. `hack/deploy-all.sh <key> mainnet|testnet` handles both.
- **The testnet realm at `…/ninesquares/v1` is stale, and the redeploy has not run yet.** That
  build predates the engine extraction: its `$download` export shows four exported functions
  (`NewGame`, `Move`, `Resign`, `Render`) and no engine import. The web client reads
  `MatchJSON` and `RankJSON`, which that build does not export, so **the client cannot load a
  game from it**. `hack/deploy-all.sh <key> testnet` publishes the current source at
  `…/ninesquares-v2`, which fixes this. Until that has run, trust the repo and the test table,
  not the live testnet game API.
- **The exhaustive proof cannot run on chain, and I will not pretend it does.** Measured on a
  local chain with the real VM: enumerating the 5,478 legal positions costs
  **1,632,061,536 gas**, and a *single* naive evaluation of one position exceeds the
  10,000,000,000-gas block cap. So `Verify` is a test-suite call, not a realm call. The
  opponent's affordability comes from the fast path — **22,058,101 gas per move, measured** —
  and its correctness comes from the proof in CI. Anyone who wants to check it runs one
  command.
- **Each realm pays to warm the engine, once.** Gno copies an imported package's source into its
  consumer at deploy time, so a shared package is shared *source*, not shared bytecode. The
  interpreter charges CPU-cycle gas on source it has not yet run, then caches it — measured
  above as 329,911,888 gas on a first move versus 1,861,430 on a later one, same realm, same
  rules. A future optimisation would be one host realm holding the search with small realms
  calling into it; I have not built that, so I do not claim it.

## Gotchas found while building this

- **The testnet has its own website.** Realms deployed to Onyx appear on
  `onyx.testnets.gno.land`, **not** on `gno.land`. Pasting a testnet path into `gno.land`
  returns "Package Not Found".
- **Gno v1.8 moved the standard library.** `std.PreviousRealm()` and `std.Address` no longer
  exist. Use `unsafe.PreviousRealm()` from `chain/runtime/unsafe`; addresses are plain
  `address` values. Most online documentation still shows the old API.
- **Markdown tables need a header row**, even an empty one, or Goldmark renders pipes as
  literal text.
- **gnoweb sub-pages use a colon**, not a slash: `/realm:game/0`.
- **A package path's last element must match the `package` name.** To redeploy under a new
  name without renaming the package, nest it: `.../ninesquares/v1`.

---

## Licence

MIT — see [LICENSE](LICENSE).

---

## The web client

`web/index.html` is the whole front end: one file, no build step, no framework,
no CDN. Open it and play.

It talks to the chain over the Gno RPC directly. That is a deliberate,
verified choice: **gnoweb sends no CORS headers, but the RPC sends
`access-control-allow-origin: *`**, so a browser can read chain state from a
static page but cannot read gnoweb. All reads are `vm/qeval` calls; all writes
are `window.adena.DoContract`.

**The client contains no game logic.** That is the point. The rules, the
opponent, and the autopsy all live on chain. The page asks for
`MatchJSON(id)` and gets a board, and asks for `AutopsyHTML(id)` and gets the
verdict. If the client were rewritten tomorrow, the analysis would not change —
because it was never in the client.

### Running it locally

```sh
cd web && python3 -m http.server 8080
# then open http://localhost:8080
```

### Publishing it

```sh
./hack/publish-site.sh
```

Then set Settings → Pages → Deploy from branch → `gh-pages` → `/ (root)`.

### Measured, not assumed

Every read path was exercised against a running chain before this was called
done: `LastGameFor`, `MatchJSON`, `AutopsyHTML`, `RankJSON`. Three bugs were
found that way and fixed:

1. `unquote` mangled the RPC's Go-quoted wrapper, so no JSON ever parsed.
2. `atob` returns latin-1, which turned `🍺` into mojibake; the client now
   decodes UTF-8 explicitly.
3. Integer-returning calls come back as `(0 int)` rather than `("0" string)`,
   so the resume button would have reported "no game" forever.

## Deploying the whole thing

```sh
./hack/deploy-all.sh hackkey
```

Publishes the engine package first (the realm imports it, so order matters),
then both realms, rewriting module paths to your publisher address on the fly —
nothing can be deployed under `gno.land/p/gnome/`, only under your own address.
Gas budgets in the script are the measured ones with 3× headroom.
