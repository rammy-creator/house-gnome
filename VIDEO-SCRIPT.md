# Demo video script — House Gnome

**Target: 60–90 seconds. One take. No editing needed.**

Docs and demo are **20% of your score** — the easiest marks in the competition. A clear,
calm walkthrough beats a flashy one.

---

## Before you hit record

Open these four tabs, in this order:

1. **Lobby** — `https://gno.land/r/g1d56ulzpq8gf7jrkf39wgwt96462m8dmcn7r2hw/ninesquares`
2. **A finished game** — same URL with `:game/0` on the end
3. **The Source tab** — click **Source** in the realm page header
4. **The Actions tab** — click **Actions** in the realm page header

Close everything else. Silence your phone. Use the Codespaces terminal for the live move
(step 4) — it's the most reliable way to show a transaction landing.

**Recording tool:** press **Windows + G** to open the built-in recorder, or Windows + Alt + R
to start recording instantly. OBS is nicer if you have it.

---

## The script

### 0:00 — Say what it is (10s)

> "This is House Gnome. It's nine squares — tic-tac-toe — but you play against an opponent
> that lives on-chain, and it plays perfectly. You can't beat it. You can only draw."

**Show:** the lobby page.

---

### 0:10 — Show the source (20s)

Click the **Source** tab. Scroll to the `search` function.

> "This is the gnome's entire brain. It's a minimax search, about sixty lines.
> It only ever sees the board — there's no randomness, no clock, no network call.
> So it can't cheat, and it can't be bribed. Anyone can read this and check."

**Show:** `search()` in the source, highlight the `for` loop.

---

### 0:30 — Play a move live (25s)

Go to the terminal. Run:

```
bash hack/3-play.sh
```

Type the passphrase (it's invisible — say so, it makes good video).

> "One transaction. Watch what comes back."

Then open the game page.

> "There's my piece, and there's the gnome's reply — in the same transaction.
> No server, no second player, no waiting for someone else to move."

**Show:** the board with two pieces.

---

### 0:55 — The twist (15s)

> "Because it plays perfectly, a draw is the best possible result.
> Anyone who draws gets their address carved into the trophy wall on the lobby page.
> Permanently."

**Show:** the lobby, scroll to "Those who bled the House".

---

### 1:10 — Close (10s)

> "It's a realm on Gno, the code is public, and it has sixty-seven tests — including one
> that plays out every possible human line to prove the gnome never loses.
> Thanks for watching."

---

## Three tips

1. **Don't memorise the words.** Read them once, then just describe what's on screen in
   your own words. Stiff delivery reads worse than a small stumble.
2. **If you mess up, keep going.** Don't restart. A 70-second video with one awkward pause
   is fine. Ten retakes will exhaust you and you'll upload the tenth, tired one.
3. **Say the words "on-chain" and "testnet" at least once each.** That's what the judges are
   listening for.

---

## After recording

1. Upload to YouTube — **set it to Unlisted**, not Private. Private links fail for judges.
2. Copy the link.
3. Paste it into your DoraHacks submission.

---

## Avoid these two mistakes

- **Don't make it longer than 2 minutes.** Judges are scoring 200+ entries.
- **Don't record with your Discord notifications popping.** Silence everything.
