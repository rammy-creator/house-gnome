# Engine — build report

Internal notes. Verified facts only; every number below was measured, not estimated.

---

## What exists now

`engine/` — a standalone, public, reusable Gno **package** (not a realm):

```
gno.land/p/ADDRESS/engine
```

It is a rule-parameterised perfect-play solver. Nothing about a 3×3 board is hardcoded;
board size, run length and misère are fields on `Rules`.

### Public API

```gno
type Rules struct { Size, Win int; Misere bool }
var Classic, ClassicMisere, Wide Rules

type Ctx struct { ... }                    // precomputed search context

func NewCtx(r Rules) *Ctx
func NewBoard(size int) []int
func BoardCopy(b []int) []int
func Lines(r Rules) [][]int
func Status(r Rules, b []int) int
func BestMove(r Rules, b []int, turn int) int
func BestMoveCtx(c *Ctx, b []int, turn int) int
func Analyse(r Rules, moves []int) (Mistake, bool)
```

Three games ship as presets: `Classic` (3×3, three wins), `ClassicMisere` (3×3, three
**loses**), `Wide` (4×4, four wins).

---

## Test results

**30 tests, all passing, `gno lint` clean.**

The two that matter:

| Test | What it proves |
|---|---|
| `TestMachineNeverLosesClassic` | Brute force over **every possible human line**; the machine never loses |
| `TestMachineNeverLosesMisere` | The same proof under inverted win conditions |
| `TestDeterministic` | 25 repeated searches return the identical move |
| `TestSearchDoesNotMutateInput` | The engine is pure — it cannot corrupt a realm's state |
| `TestMisereMachineAvoidsCompleting` | Misère logic genuinely inverts strategy |
| `TestAnalyseFindsMistake` | The post-game analysis finds a real blunder (verified by exhaustive probe, not assumed) |

---

## Integration verified on a live chain

A separate realm imported the deployed package and ran it. Not a claim — measured:

| | |
|---|---|
| Package deploy | 7,246,800 ugnot |
| Dependency declaration | `[dependencies] "gno.land/p/ADDR/engine" = "0.0.0"` works |
| **One move, engine imported** | **22,058,101 gas** |

### The optimisation that made it shippable

First working version cost **3,308,993,456 gas** for a single move — unusable, would be
rejected on a real network. Cause: `Lines()` and the move order were recomputed at *every*
search node, thousands of times per transaction.

Fix: precompute both once per move into a `Ctx` and thread it through the search.
**Result: 150× cheaper, same answers, all tests still pass.**

Test suite runtime also fell from 146s to 15.5s.

---

## What this unlocks

The package is the substrate for the submission:

1. **Nine Squares** — realm using `engine.Classic`
2. **Misère** — realm using `engine.ClassicMisere`
3. **The Oracle** — `engine.Analyse` replays your loss and names the exact move that
   forfeited the draw, and the move you should have played

Two realms, one brain, zero duplicated logic. That is composability that can be clicked,
not a diagram.

---

## Known next steps

- [ ] Realms that consume the engine (Classic + Misère)
- [ ] Oracle wired into the game page after a loss
- [ ] Static frontend with Adena connect
- [ ] Deploy package + both realms to Onyx
- [ ] Re-verify every link and number against the live chain before submitting

---

## Rules learned the hard way

- A package path's **final element must match the `package` name**. To redeploy without
  renaming the package, nest the path (`.../ninesquares-v2`) or use a fresh account.
- `gno fmt -w ./...` writes; plain `gno fmt ./...` prints to stdout. Costs five minutes if
  you forget which.
- Anything expensive inside a search loop is a gas bug, not a style issue. Measure the
  on-chain cost of one call before declaring anything done.
