# 🍺 House Gnome

**You cannot beat it. You can only draw. Drawing is the trophy.**

House Gnome is an on-chain tic-tac-toe game against a deterministic opponent
written in Gno. You move first; the House responds in the same transaction.

## Play or watch

- **Website:** https://house-gnome.vercel.app
- **Classic realm on Onyx testnet:** https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1
- **Misère realm on Onyx testnet:** https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/misere/v1
- **Judge guide:** [JUDGE.md](JUDGE.md)

You can view the site and inspect finished games without a wallet. To play,
you need Adena configured for Onyx testnet and enough testnet gas.

**Deployment status:** the classic and misère realms are live on testnet.
Mainnet deployment is pending.

## The idea

A game opponent should be available when you are—and its rules should be
open to inspection. House Gnome's search engine and game logic are public
Gno code, rather than an external AI service.

The House plays perfect 3×3 tic-tac-toe. After a loss, the game can explain
the turning point: the ply where the draw was lost and a move that would
have preserved it.

The project also includes **misère**: a variant in which making a line of
three loses.

## How it works

- The engine uses minimax search with alpha-beta pruning.
- A player's move and the House's response happen in one transaction.
- Game history is stored on-chain so a finished game can be inspected.
- The autopsy is calculated as a chain read rather than during the closing
  transaction.
- The website ranks up to 12 recent finished games by how long the player
  held the draw. If an individual score cannot be read, it reports that
  score as unavailable.

The realm's aggregate `RankJSON` query can exceed the read gas limit. The
website uses separate reads for the recent-game board instead.

## Verify the engine

The repo contains two independently written solvers. Their results were
compared over **4,520 non-terminal legal positions** under each of the
classic and misère rulesets, with **zero mismatches**.

With Gno v1.8.1 and its standard libraries installed, run the comparison from
the engine directory:

```sh
cd engine
gno test -v -run TestVerify .
```

In our measured runs, this took about 4½ minutes. The output included:

```text
verified 4520/5478 classic positions, 4520 compared, 0 mismatches
verified 4520 misere positions, 0 mismatches
```

For the full test suites, run `gno test .` separately in `engine/`, `realm/`
and `realm/misere/`.

There are 68 test functions: 31 in the engine, 29 in the classic realm and
8 in misère. One engine test, `TestMachineNeverLosesWide`, is deliberately
skipped: the project does not claim a proof of perfect 4×4 play. Use `-v`
to see the skip.

If Gno reports missing standard libraries after installation, check that
`GNOROOT` points to the matching Gno source release. The binary alone may
retain a build-machine path.

## Project structure

| Directory | Purpose |
|---|---|
| `engine/` | Search engine, independent reference solver and tests |
| `realm/` | Classic game realm and tests |
| `realm/misere/` | Misère game realm and tests |
| `web/` | Single-page website |
| [JUDGE.md](JUDGE.md) | Quick guide for judges |
| [ENGINE-REPORT.md](ENGINE-REPORT.md) | Engine design and measured gas work |

The realm modules use local replacement directives so their tests can resolve
the engine in a clone. Publishing requires a deployment copy without those
local replacement directives.

## Costs and limits

- Moves are transactions and require network gas. The realm takes no stake.
  A rejected or reverted transaction may still incur network fees; do not
  assume an illegal move is free.
- This is one player against the House, not human-versus-human matchmaking.
- Perfect-play claims here apply to the tested 3×3 classic and misère rules,
  not the wider 4×4 ruleset.
- Chain reads can be limited by RPC gas and availability, even though the
  player does not sign a transaction for a read.
- Mainnet deployment and its submission link are still outstanding.

## Licence

MIT — see [LICENSE](LICENSE).