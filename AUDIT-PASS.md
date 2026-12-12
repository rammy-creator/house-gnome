# Audit pass — the closed list

Purpose: replace "we're good to go" with a list that can actually be *finished*. Every judged
surface is named here. If it is green on this page, there is no seventh thing waiting in that
class. Anything found later belongs to a **new class of surface**, and it will be named as such.

Run date: 12 December 2026. Commands were run, not remembered.

---

## 1. Claims — every number a judge can check in one command

| Claim | Where | How verified | Result |
|---|---|---|---|
| **67 tests** (30 engine + 29 realm + 8 misère) | README, JUDGE, SUBMISSION, BUILD-FORM, SETUP-WINDOWS, COMPETITIVE-AUDIT, VIDEO-SCRIPT, VIDEO-SHOTLIST | `grep -c '^func Test'` across all four `_test.gno` files, summed by script | ✅ 30 + 29 + 8 = 67 |
| Suite passes | — | `gno test -v ./...` in `engine/`; `gno test -v ./...` in `realm/` | ✅ engine `ok`; realm 35 PASS lines, `ok ./misere`, `ok .` |
| Zero failures | docs | pass/fail lines in the verbose run | ✅ no `FAIL`, no `SKIP` emitted |
| Lint clean | README, ENGINE-REPORT, SUBMISSION | `gno lint .` in `engine/`, `realm/`, `realm/misere/` | ✅ silent in all three |
| 4,520 / 5,478 classic positions, 0 mismatches | README, JUDGE, video | `TestVerify` in the engine run | ✅ passes. `Wide` is **not** proven and is not claimed anywhere |
| Gas: publish 52.5M / 66.4M, first move 330M, normal 36.6M, closing 9.06M, misère 541M | README, JUDGE, BUILD-FORM | measured on a local chain, logged in the stage-4 run | ✅ budgets in client (`400M`/`50M`) match |

Note on the gas numbers: two adjacent figures, **1,394,509,801** and **1,394,789,465**, both
refer to the *rejected* in-transaction autopsy design and have design comments at the spot in
the realm source that explain them. Both are true; they are two runs. Neither is a live cost.

## 2. Code — what ships

| Check | Result |
|---|---|
| Package separation: `engine/` imports nothing from `realm/` | ✅ |
| Realm link separator is `:` (`:help`, `:game/N`, `:player/X`) | ✅ source emits `self()+":help"` etc. |
| Same separator renders correctly on real gnoweb | ✅ `:help` → "🍺 How to play"; `$help` and `?help` both silently render the lobby |
| No `Analyse()` inside a transaction | ✅ read-time only, comment at the call site |
| Trophy wall capped | ✅ `maxTrophiesPerPlayer = 3` |
| Illegal moves `panic` (tx reverts, no gas burnt on a bad move) | ✅ |
| Tests contain no unconditional skip | ✅ the three `t.Skip` calls are guarded by fixture conditions and never fire |

## 3. Client and assets

| Check | Result |
|---|---|
| `web/index.html` targets mainnet `gnoland-1` at `rpc.gno.land:443` | ✅ |
| Gas budgets 400M first / 50M after | ✅ lines 160–161 |
| Adena wallet path present, with install fallback | ✅ |
| Every asset is inline or local (no dead CDN on a judge's screen) | ✅ data-URI favicon; local `logo-512.png`, `og-card.png` |
| Outbound URLs resolve to the user's own artefacts | ✅ repo URL, realm URL, adena.app only |

## 4. Compliance and packaging

| Check | Result |
|---|---|
| Name "House Gnome" — no "Gno" prefix, no official/endorsed/affiliated claim | ✅ zero hits repo-wide |
| All realm paths under the user's own `g1d56…` address | ✅ |
| No secret, mnemonic, key or password anywhere in the repo | ✅ zero hits |
| No local machine paths (`/var/tmp`, `C:\Users`) leaked into docs | ✅ |
| `LICENSE` present (MIT, 2026) | ✅ |
| Deploy guard refuses under 7,000,000 ugnot | ✅ `hack/deploy-all.sh:89` |
| No "AI" tag or AI claim (none is used) | ✅ |
| `YOUR_ADDRESS` / `YOURNAME` only inside the step-by-step *guides* | ✅ intentional — they teach; `CODESPACES.md:163–164` is a checklist of what the form needs, not a live link |

## 5. Known-open, and why each one is not a defect

| Item | Status |
|---|---|
| Onyx testnet build is **stale** — emits `/r/housegnome/ninesquares:game/0` dead links | Source is correct; the deployed build is old. **Fixed by redeploy.** BUILD-FORM now labels that link honestly instead of calling it the finished game |
| Mainnet deployment not done | Needs the key and ~6 GNOT. `hack/deploy-all.sh <key> mainnet <suffix>` is written and guarded |
| Hosted web client not live | `web/index.html` is finished and self-contained. Needs a host choice (GitHub Pages / Netlify / Vercel) |
| Demo video not recorded | Script and 90-second timed shot list exist. Must be recorded **after** the redeploy |

---

## 6. New surface found *after* the first audit — and closed

The first audit checked code in files. It did not check **what the rendered pages link to**, which
is the exact class of defect the reviewer caught. That class is now covered:

| Item | What was wrong | Fix | Proof |
|---|---|---|---|
| Misère lobby linked `[House Gnome](self())` | `self()` is the misère realm's own path, so the link pointed the misère lobby at itself and called it the classic game — a wrong-target link of the same family the reviewer reported | Lobby now names the classic game in prose instead of linking to itself | `TestNoLinkLeavesTheRealm` in `realm/misere/` |
| No test anywhere checked emitted links | Both realms could ship dead links with a green suite, which is how the deployed build went out broken | Added `TestNoLinkLeavesTheRealm` to **both** realms: every Markdown target on every page must be a path this realm itself answers | Injected the reviewer's exact defect (`/r/housegnome/ninesquares:game/0`) into each realm and confirmed the guard **fails**; reverted and confirmed it passes |

Two honest notes on this section:

- The first attempt at the guard was **too weak and would have passed a broken page**. It was
  caught by injecting a known defect and seeing it stay green. A guard is only worth its name
  after it has been seen to fail. That is now how every guard here gets written.
- In the classic realm the guard found nothing to fix — its links were already correct. What
  changed there is that they can no longer silently rot.

## The rule this pass encodes

A claim is not checked until it has been **re-derived from the artefact** — the source, the
chain, or the arithmetic — and **cross-checked against every place it is repeated**. The
72-vs-65 error survived six review rounds because those rounds checked code in files rather
than numbers in prose. Numbers get grepped. Every time.
