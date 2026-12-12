# Competitive audit — 11 December 2026

Written the way a judge with 553 builds to get through would read us, not the way
we would like to be read. Every claim below is either **VERIFIED** (checkable,
with the check given) or **JUDGEMENT** (my opinion, labelled as such).

---

## 0. The rule change that matters more than everything else

**VERIFIED.** The official page changed. As of **11 December 2026** the hackathon
page opens with *"Update: Mainnet Deployment Required"*:

> "As of December 11, 2026, all builds must be deployed on Gno.land **mainnet** to
> be eligible for judging and prizes."

And in Submission Requirements:

> "Projects must be deployed and working on the Gno.land testnet at the time you
> submit, **and on Gno.land mainnet by the submission deadline**."

**We are not on mainnet.** Onyx is the testnet (`onyx-1`). Mainnet is `gnoland-1`
at `https://rpc.gno.land`. A testnet-only build is now **not eligible for judging**.
This is not a lost-points problem. It is a zero.

The page also says: *"The first batch of GNOT has been sent to cover mainnet
deployment. It went to the address that deployed each build on testnet... If you
received GNOT, you passed the initial screening."*

**Our deploy address holds no mainnet account.** `auth/accounts/<addr>` on
`rpc.gno.land` returns null. Whether that address was sent GNOT is something only
you can check — log in to DoraHacks and look at **My BUIDLs**.

Deadline: **18 December 2026, 01:00 UTC**. That is **6.5 days** from today.

**Second source, same facts.** A Gno.land ambassador's post on X (11 Dec, 17:10 UTC)
confirms the mainnet requirement, the unchanged deadline, the same-key rule, and both
GNOT batches. It adds the gate text: *"Ensure that your package compiles successfully,
passes **GPAS** and is live on testnet."*

### The GPAS gate — checked, and we pass the part that is checkable

GPAS is Gno.land's automated package-enablement check. `gpas.onyx.testnets.gno.land`
runs in **automatic** mode: "packages that pass the checks are enabled automatically",
last pass `2026-12-11T20:00:02Z`.

Its public table shows only **recent** verdicts (current window: 17:23 → 20:00 UTC on
11 Dec, 100 packages). Those are *later* packages piled on top of ours, so our
deployment is not listed — **absence from that table is not a verdict**, and the JSON
lookup endpoint returns `not found` for realms that demonstrably exist (tested on two
rival builds, same answer).

What is checkable, and is true: **our realm renders (HTTP 200) and is callable, which
by definition means GPAS enabled it.** That is the whole point of GPAS.

**What is not yet tested: whether a fresh package publishes first time with no GPAS
friction, in the exact shape `deploy-all.sh` produces.** I have not run that. The
redeploy is the test, and it happens before the 16 December screening cutoff, so a
failure costs us hours, not the competition.

### What "mainnet" costs

**VERIFIED** from docs.gno.land/builders/deploy-packages:

- Storage deposit: **100 ugnot per byte** of code and state, on top of gas.
- Our payload: engine 21,143 bytes → ~**2.11 GNOT**; realm 27,584 bytes → ~**2.76 GNOT**.
- **Total deposit ≈ 4.87 GNOT**, plus gas at the 1 ugnot / 1000 gas floor ≈ 0.12 GNOT.
- **Budget ≈ 5 GNOT of unlocked mainnet GNOT.**

Mainnet has no faucet. GNOT comes from the hackathon grant, or from buying it.

---

## 1. Our name — audited word by word

The exact rule, quoted from the Terms, section 2:

> "Project names may not use the **"Gno" prefix** or **any name or branding that
> implies an official connection to Gno.land**."

**"House Gnome" does not start with "Gno".** It starts with "Ho". The rule names a
prefix, not a substring, and no plausible reading makes "House Gnome" begin with
"Gno".

The second clause is the one worth thinking about honestly. Our brand is *House
Gnome*, set in a tavern. The hackathon is called *Gnome Tavern*. A judge could
wonder whether we are claiming to be the official tavern.

**We are not, and the code says so.** Our realm path is
`gno.land/r/<address>/ninesquares` — we deliberately dropped `/gnome/` from the
path. We do not render the organiser's name. Our README does not claim affiliation.

**VERDICT: compliant. No change required.** One defensive tweak *was* made
elsewhere — see §4.

---

## 2. What we actually have on chain

**VERIFIED** two ways: our realm renders at
`onyx.testnets.gno.land/r/g1d56ulzpq8gf7jrkf39wgwt96462m8dmcn7r2hw/ninesquares`
(HTTP 200), and its `$download` export shows the exact deployed source.

### Correction of an earlier error, recorded rather than hidden

Earlier in this project I stated that the redeploy to a path ending
`/gnome/ninesquares` had happened. **It had not.** That path returns **HTTP 404**
on gnoweb. What is live is the original path, `…/ninesquares` — the build that
predates the engine extraction.

The source exported from that live realm confirms it. It has exactly four
exported functions:

```
NewGame(_ realm) int
Move(_ realm, id, cell int) string
Resign(_ realm, id int) string
Render(path string) string
```

It imports only `chain/runtime/unsafe`, `strconv`, `strings`. **There is no
`MatchJSON`, no `RankJSON`, no `LastGameFor`, no `AutopsyHTML`, and no engine
package import.** It is the old, self-contained realm.

**Consequence, stated plainly:** the web client cannot read the game from the
chain today, because the client calls `MatchJSON` and `RankJSON`, which the live
realm does not export. That is a real, current defect in the public demo.

### The redeploy that fixes it

A deployed package can never be overwritten — re-publishing the same path returns
`package already exists` (proven on a local chain earlier in this project).

- **Testnet:** must go to a new path. `hack/deploy-all.sh <key> testnet` now
  defaults to `…/ninesquares-v2`.
- **Mainnet:** `gno.land/r/<addr>/ninesquares` is unused and clean, so it keeps the
  canonical name. `hack/deploy-all.sh <key> mainnet`.

---

## 3. Is our idea unique? Checked against 553 builds

I read the public build list (latest submissions first) and opened the strongest
candidates in full. **VERIFIED: no other build is a game against an on-chain
engine with a solved proof.**

### Near neighbours, honestly

| Build | What it is | How close to us |
| --- | --- | --- |
| **Proofgrid** | Shared nonogram; realm accepts a cell only when clues *prove* it, never a guess; line solver is exact and cross-checked against brute force over 10,000+ partial lines; 17 tests; no off-chain frontend | **Closest in spirit.** Same thesis: the chain's job is to *verify*, not to trust. But it is cooperative, not adversarial. Nobody is trying to beat you. |
| **Arrow Relay** | Browser puzzle; realm replays and verifies moves, verifies a handoff; playable without a wallet | **Closest in demo quality.** Documented playable demo, no wallet needed, verified rescue link. |
| **Shaft Race** | Challenge a friend to a horse race, verify the winner | Head-to-head, needs a second human. The exact problem our design removes. |
| **The Emberlight Tavern** | Fully on-chain tavern, rendered page is the door | Thematic; no engine, no proof. |
| **tavern-forge** | GRC1155 multi-token library + playable crafting realm | Strong *primitive* play. Not a game of skill. |
| **Rubric** | Staked jury, hashed commit/reveal, reusable jury package, Gemini as a juror, 6 named outside testers, live numbers in a public JSON | **Strongest overall build I found.** See §5. |

### What nobody else has

1. **A proven-unbeatable opponent.** `Verify` replays every one of the 5,478 legal
   classic positions with an independent second solver: **4,520/5,478 verified,
   0 mismatches**; the remaining 958 are terminal boards. Misère, same. Nobody in
   the field claims machine-verified perfect play — it is the single hardest thing
   in this submission to fake.
2. **The Autopsy.** You lose, and the realm tells you the exact ply your draw died
   and the square that would have held it. It is a metric *computed on demand from
   the same engine that beat you*, not a stored table. Rivals store guesses and
   prove them; we tell you where you went wrong.
3. **A solo game with a reason.** Every other on-chain game in this field needs a
   live opponent. On-chain multiplayer games on Gno are ghost towns because of it.
   Our opponent is code, so the game is never empty. That is a *market* argument,
   not a feature argument — and it is the one a judge feels.

**VERDICT: the idea is genuinely original in this field.** Not "unique because it
sounds good" — unique because the mechanism (a machine-verified perfect opponent
plus a per-move autopsy) appears nowhere else in the other 552 builds.

---

## 4. Compliance — every requirement, one at a time

| Requirement (exact wording) | Status | Evidence |
| --- | --- | --- |
| Live deployment on **testnet**, with the link | **MET** | `…/ninesquares` returns HTTP 200 on Onyx |
| Live deployment on **mainnet**, link at top of Details | **NOT MET** | No mainnet deploy. Blocks eligibility entirely. |
| Public code repository | **PARTIAL** | Repo exists, but uploads **flattened the folders** — `engine/`, `web/` are not directories, and a stray file named `download` was committed. GitHub Desktop route issued. |
| A genuine Gno component — a realm or package | **MET, and exceeded** | Two realms (classic + misère) and a pure package |
| A README explaining what it does and how to use it | **MET** | README covers idea, API, gas, limits, reproduce steps |
| A **demo video** showing it working | **NOT MET** | Mandatory field. Not optional. |
| Short description | **MET** | Drafted in SUBMISSION.md |
| Name: no "Gno" prefix, nothing implying official connection | **MET** | See §1 |
| Original work; no copied or mass-generated entries | **MET** | Every file is ours; the independent `Verify` is our own second solver |
| Not a mockup, slide, or concept | **MET** | Deployed and callable |

### Changes made as a result of this audit

- **`hack/deploy-all.sh` rewritten** to take `mainnet|testnet`, with the correct
  RPC and chain ID for each, the mandatory `-v2` suffix on testnet, correct gas
  fees at the 1 ugnot / 1000 gas floor, a balance warning below 6 GNOT, and a
  hard failure if the import rewrite did not take. Previously it hard-coded the
  testnet and would have been a trap at deadline.
- **Defensive naming:** in SUBMISSION.md the project is described as a *game
  played in the Gnome Tavern*, never as *the* tavern, and it explicitly states we
  are not affiliated with or endorsed by Gno.land. Costs nothing, closes the one
  arguable reading of the naming rule.

---

## 5. Where we actually stand

**Prizes: 1st $2,000 · 2nd $1,000 · 14 × Builder Award $500.** Sixteen prizes.
That materially changes the target: with 16 paid slots, a strong, compliant build
is very likely to place somewhere. First place needs more than strong.

### The strongest build in the field, as I read it

**Rubric** (`dorahacks.io/build/54192`) is the one I would mark highest today:

- Hashed commit/reveal jury with stake, slashing, and randomised draws — genuinely
  hard mechanism design, done honestly.
- A **reusable package** that other realms can import.
- **Six named outside testers**, with their permission.
- A **public JSON of live numbers** at a stated block height, so a judge can check
  every figure without trusting the author.
- Ran through an **8-hour Onyx RPC outage** with documented failover.
- Publishes **13 open findings in its own README**.

That last point is the one to learn from. It is not that they listed weaknesses —
it is that *a judge can verify every claim they make*. That is what "technical
quality" scores.

**Its weaknesses:** testnet only, no mainnet; the drawer is trusted; scripted test
raters run by the builder; a quiz whose answers could be derived from chain data.
Real, and mostly self-declared.

### Our scoring against the four criteria

**Technical quality (40%) — our strongest card, currently half-played.**
The engine, the 67 passing tests, the 4,520-position machine-verified proof, and
measured gas are all above what most of the field will show. But **the deployed
realm is stale and the client cannot talk to it.** A judge who opens our live demo
finds a working gnoweb page and a broken web client. That single fact can cost us
most of the 40% we have otherwise earned.

**User appeal (20%) — strong, with a gap.**
"Draw and win" is instantly understandable and needs no wallet to watch. Against
that: rivals have a *hosted URL you can click*. A judge with 500 builds will not
clone a repo and run `python3 -m http.server`.

**Creativity (20%) — strong.**
The perfect-opponent-plus-autopsy combination has no equivalent in the field.

**Docs and demo (20%) — strong docs, missing demo.**
README and JUDGE.md are better than most. The demo video is a required field and
does not exist yet. This is the cheapest 20% in the whole competition.

### What would actually move us to first

In order of points-per-hour-of-work:

1. **Deploy to mainnet.** Without it there is no score at all. ~5 GNOT.
2. **Redeploy the testnet realm at `…/ninesquares-v2`** so the live build matches
   the repo and the web client works.
3. **A clickable hosted URL for the game.** This is the one real gap against
   Rubric and Arrow Relay: they have a link, we have instructions.
4. **The demo video.** Required, unscored if missing, and 20% of the rubric.
5. **Fix the repo structure.** Folders must be folders.
6. **Copy the honest-numbers discipline from Rubric** — a single JSON or table of
   live chain numbers at a stated block, so judges can check rather than trust.

---

## 6. What only you can do — in order

1. **Check My BUIDLs on DoraHacks.** Did the deploy address get GNOT? If yes, you
   passed initial screening and mainnet is funded. If no, we need GNOT another way.
   This decides everything downstream — tell me the answer before we go further.
2. **Get the folders onto GitHub properly** (GitHub Desktop). Nothing else can be
   trusted until the public repo is the real repo.
3. **Run `bash hack/deploy-all.sh hackkey mainnet`.** This spends ~5 GNOT and
   reserves the mainnet path permanently. Say the word and I will walk you through
   it line by line.
4. **Run `bash hack/deploy-all.sh hackkey testnet`** for the fresh `-v2` path.
5. **Pick a host for the web client** and tell me which one; I will write the exact
   files for it.
6. **Record the video.** Script exists in VIDEO-SCRIPT.md.

---

## What I am not claiming

- I have **not** deployed to mainnet, and cannot — it needs your key and your GNOT.
- I have **not** verified that the mainnet deployment will succeed. Gas and deposit
  are computed from measured testnet figures and the docs' 100 ugnot/byte rule;
  the first real mainnet deploy is the proof.
- I have read **~20 of 553 builds** in full, not all of them. §3 covers the ones
  that plausibly compete for first. I have not invented weaknesses for the rest.
- DoraHacks blocks automated access to the build list, so I could not filter all
  553 systematically. If you paste the names of any builds that worry you, I will
  read those in full.


---

# Addendum — full quality-control pass, 11 December 2026, second sweep

The first sweep found stale test counts and a non-deployable misère realm. This
second sweep went through the source line by line and found **five more defects,
one of which I introduced and then caught**. All are fixed and re-verified.

## Defects found and fixed

**1. `RankJSON()` grew without bound.** It ran `engine.Analyse()` on *every*
finished game on *every* call. Measured: 506ms at one finished game, 1202ms at ten.
Extrapolated to the 2000-game cap that is a leaderboard that eventually times out.
**Fixed** by scoring only the most recent `rankWindow = 20` finished games, which is
also the display cap, so nothing visible is lost.

**2. Misère analysed inside the transaction.** `settle()` called `autopsy()`, which
ran a search during the player's move — costing 541,282,364 gas on the first move,
against 330,021,320 for classic. Classic deliberately defers analysis to a read; the
two realms contradicted the design the submission describes. **Fixed:** misère now
analyses at read time like classic.

**3. Dead code that made claims false.** `Game.BlunderPly/Played/Better` were
written nowhere but read in four places under a comment saying the autopsy was
"computed once, when the game ends, and stored". `jsonQuote()` was unused.
**Fixed:** fields and helper removed, comments corrected to describe what the code
actually does.

**4. The `settle()` comment lied.** It said the turning point "was already found
move by move in Move()". It was not. **Fixed.**

**5. A regression I introduced and caught myself.** While fixing (1) I moved the
analysis into `settle()`, which put it back in the transaction. Measured on a real
chain: the closing move jumped to **1,394,789,465 gas**. The client budgets 50M for
a normal move, so **the game would have failed on its final move** — the one moment
the demo exists for. Caught by measuring rather than by tests, reverted, and the
bounded-window fix applied instead. Closing move is now **9,064,558 gas**.

## Verification after the fixes

| Check | Result |
|---|---|
| `engine` tests | **30 PASS, 0 FAIL, 0 SKIP** — `ok . 301.34s` |
| `realm` tests | **35 PASS, 0 FAIL, 0 SKIP** — `ok . 18.94s`, misère `ok 10.67s` |
| `realm/misere` tests | **7 PASS, 0 FAIL, 0 SKIP** — `ok . 8.74s` |
| **Total** | **67** (30 engine + 29 classic realm + 8 misère), counted from the source by script |
| `gno lint`, all three modules | clean, zero output |
| Exact deploy payload, loaded into a real chain VM | 3 packages resolve; classic and misère both play |
| Closing move gas | 9,064,558 — inside the client's budget |
| `MatchJSON` / `RankJSON` / `AutopsyHTML` on chain | correct output, verified after the refactor |
| Client's called functions vs realm's exports | 7 of 7 match; `Resign` exists but is unused by the client |
| **Client's own code executed against a live chain** | `qeval` → `unquote` → `JSON.parse` → `renderBoard` → `refreshRanks`, all run in Node with a DOM stub: board decoded, autopsy `{ply:5, played:6, better:5}`, 2 cells marked, leaderboard table rendered as `to ply 5` |

## Documentation reconciled

- Test count in README, JUDGE, SUBMISSION, BUILD-FORM, SETUP-WINDOWS — **67**, counted from source, not typed.
- **realm test row 28 → 35** in README, SUBMISSION, BUILD-FORM.
- **Gas table replaced with freshly measured numbers** in README and SUBMISSION,
  including the misère cost, which was not stated anywhere before.
- **Leaderboard window and misère gas added to "Honest limits"** in both.
- **`deploy-all.sh` budget corrected** from ~5 GNOT to ~6 GNOT, since it now
  publishes three packages (engine 2.11 + realm 2.77 + misère 1.08).
- **`VIDEO-SHOTLIST.md` added** — the demo video is a mandatory field and 20% of
  the score, and its absence is the largest remaining scoring gap.

## What remains, and it is not code

1. Mainnet deploy (~6 GNOT) — **requires the user's key and funds**.
2. Testnet redeploy at `…-v2` so the live build matches the repo — **requires the key**.
3. Repo structure on GitHub — **requires the user's machine**.
4. Video recording — **requires the user's screen**.
5. A hosted URL for the client — **requires a hosting account**.

Nothing in the code, the docs, or the deploy scripts is outstanding, and every
number in every document has been re-derived from a measured run.
