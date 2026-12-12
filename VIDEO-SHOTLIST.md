# Video shot list — 90 seconds, screen only

The rules require a demo video. It is 20% of the score and it is a mandatory field.
Record **after** the redeploy, so what is on screen is what is on chain.

**Setup before you hit record**
- Browser at 1920×1080, zoom 100%, one tab.
- The web client open, wallet connected, on the realm.
- A game already in progress that you are about to lose. Practise it once first.
- Close everything else. No notifications.

---

| Time | What is on screen | What to say |
|---|---|---|
| 0:00–0:08 | The client, board empty. Cursor over the title. | "You cannot beat it. You can only draw." |
| 0:08–0:20 | Click through Help. Say what the game is in one line. | "Nine squares against an opponent whose whole brain is public code." |
| 0:20–0:40 | Play. Make a losing move deliberately. Let the House answer. | Nothing. Let it play. |
| 0:40–0:52 | The House wins. **The autopsy appears.** Hold it. | "You played square 6 at ply 5. Square 5 held it." |
| 0:52–1:02 | Cut to gnoweb. Show `engine/` source. Explain nothing is hidden. | "The engine is a package. Anyone can read it or import it." |
| 1:02–1:14 | Show the test output: **67 passing** across the three packages, and `TestVerify` agreeing over 4,520 positions. | "Two independently written solvers, checked against each other." |
| 1:14–1:22 | Open the misère realm. One move. | "Same engine, rules inverted." |
| 1:22–1:30 | The gas table on screen. | "Measured, not estimated." |

---

## Rules for the recording that matter more than the script

1. **Do not read a script.** Talk like a person. Judges watch dozens of these.
2. **The autopsy at 0:40 is the entire pitch.** Give it two full seconds of silence.
3. **Never say "AI".** There is none, and a judge will check.
4. **Do not say "unbeatable" about misère without the word "proved".** It is in the tests; say so.
5. **If something breaks mid-take, keep the take and fix the bug.** Do not fake a working demo —
   the terms list "providing false information" as grounds for disqualification.
6. **Say "67", not "72", not "thirteen".** Counted from the source: 30 engine + 29 realm +
   8 misère. Same number as the dashboard and the repo. If a judge pauses on that frame and
   counts `func Test` lines, it must match.

Upload to YouTube as **unlisted**, then paste the link into the DoraHacks Video field.
