# House Gnome — judge guide

## 1. Play or inspect

Website: https://house-gnome.vercel.app

Classic testnet realm:
https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/ninesquares/v1

Misère testnet realm:
https://onyx.testnets.gno.land/r/g1yut75tquzzx2d53zx4l5l679quvcp8s7m8uzkl/misere/v1

You play first. The House responds in the same transaction. Against perfect
play, a draw is your best result. After a loss, the autopsy can identify the
ply where the draw was lost and a move that would have preserved it.

The site can be viewed without a wallet. Playing requires Adena configured
for Onyx testnet and sufficient testnet gas.

## 2. Read the code

The Gno engine is in `engine/`; the classic and misère realms are in `realm/`
and `realm/misere/`. The website is a single HTML client in `web/`.

The engine is deterministic: it searches the board rather than calling an
external AI service. The game realm stores the game history on-chain.

## 3. Check the tests

With Gno v1.8.1 and its standard libraries installed, run `gno test .`
separately in each of these directories:

- `engine/`
- `realm/`
- `realm/misere/`

The repository has 68 test functions: 31 engine, 29 classic realm and
8 misère realm. One engine test, `TestMachineNeverLosesWide`, is deliberately
skipped; it does not claim a proof of perfect 4x4 play. Use `-v` to see it.

For the independent-solver comparison, run from the engine directory:

    gno test -v -run TestVerify .

This is not a quick test: in our measured runs it took about 4½ minutes.
The output included:

    verified 4520/5478 classic positions, 4520 compared, 0 mismatches
    verified 4520 misere positions, 0 mismatches

The two solvers use separate implementations. The comparison covers the
4,520 non-terminal legal positions under each ruleset.

## 4. Current limits

- The realms are live on Onyx testnet. Mainnet deployment is pending.
- The website leaderboard ranks up to 12 recent finished games using separate
  chain reads. If an individual score cannot be read, the site reports it as
  unavailable. The realm's aggregate `RankJSON` read can exceed its gas limit.
- Moves are transactions and require network gas. The realm takes no stake.