# Deploying House Gnome with GitHub Codespaces

No Linux install. No admin rights. No restarts. Just a browser tab.

Your laptop stays exactly as it is. The build happens on a free Linux machine in the
cloud.

> **Everything below was tested on the real toolchain before being written down.**
> Two helper scripts do the hard parts, so most steps are one line each.

---

## Before you start — two things you need

1. A **GitHub account** — free, and you need one for the hackathon submission anyway.
   Sign up at https://github.com/signup
2. **About 30–40 minutes** of unhurried time.

---

## Step 1 — Make a repository and put the files in it

A "repository" is just a folder on GitHub that holds a project. You need one because the
hackathon requires a public repo, and because Codespaces is built on top of it.

1. Go to https://github.com/new
2. **Repository name:** `house-gnome`
3. Choose **Public** (required — the hackathon needs public code)
4. Leave everything else alone. Click **Create repository**
5. On the next page, click the **uploading an existing file** link
6. Drag in **`realm/ninesquares.gno`**, **`realm/gnomod.toml`**, **`README.md`**,
   **`LICENSE`**, and the **`hack/`** folder
7. Click **Commit changes**

> Don't worry about getting the folder layout perfect. `ninesquares.gno` landing in the
> root is fine — the deploy script copies it to the right place itself.

---

## Step 2 — Open Codespaces

1. On your new repository page, click the green **Code** button
2. Click the **Codespaces** tab
3. Click **Create codespace on main**
4. Wait. It builds a Linux machine in your browser — takes 1–3 minutes
5. You'll land in a web version of VS Code with a **terminal** at the bottom

If you don't see a terminal: press **Ctrl + `** (the key above Tab), or click
**Terminal → New Terminal** in the top menu.

That black panel at the bottom is Linux. Everything goes there.

---

## Step 3 — Run the setup script

In that terminal, type this and press Enter:

```bash
bash hack/1-setup-key.sh
```

If the `hack` folder ended up nested (e.g. `house-gnome/hack`), adjust the path — run
`ls` first to see where you are.

The script will:
- install the Gno tools
- create your wallet key
- print your `g1...` address

**When it asks for a passphrase**, pick one and write it down. It asks twice.

### Then the important bit

It prints **24 words**. Those are your recovery phrase.

**Copy them out of Codespaces immediately** — email them to yourself, or write them on
paper. Codespaces can be deleted without warning, and if that happens without those words,
your key is gone.

Then the script prints your address, like:

```
Your address is:  g1a2b3c4d5...
```

**Copy that.**

---

## Step 4 — Get free test money

1. Go to https://faucet.gno.land
2. Paste your address
3. Request funds

You need about **8 GNOT** to deploy. Testnet money — fake, free, no value.

Then check it arrived:

```bash
gnokey query bank/balances/YOUR_ADDRESS -remote https://rpc.onyx.testnets.gno.land:443
```

You want to see a number ending in `ugnot`. If it's empty, wait a moment and check again.

---

## Step 5 — Deploy

```bash
bash hack/2-deploy.sh
```

This script:
- checks you have enough funds (and tells you if not)
- writes the config with the correct namespaced path
- **deploys the game to the testnet**
- plays one move

When it finishes it prints two links. Open the second one:

```
https://gno.land/r/YOUR_ADDRESS/ninesquares:game/0
```

**You should see a board with TWO pieces on it.** One is yours. One is the gnome's reply,
played inside the same transaction.

**When you see both pieces, it's real.** It's on the public testnet, anyone can play it,
and judges can open it.

---

## Step 6 — Record the demo video

Aim for 60 seconds. Judges score docs and demo at 20% — this is the easiest scoring in the
whole competition.

Do this in one take, no editing:

1. **Open the realm link.** Say what it is: *"This is House Gnome — nine squares against
   an opponent that lives on-chain."*
2. **Click the Source tab.** Scroll to `search()`. Say: *"This is the gnome's entire brain.
   It only sees the board, it has no randomness, so it can't cheat — anyone can read it."*
3. **Open the Actions tab.** Run `NewGame`.
4. **Make three moves.** Point out: *"The gnome replied in the same transaction. There's no
   server and no second player."*
5. **Show the finished board.** *"You can't win. Perfect play means the best you can do is
   draw. Drawing puts your address on the trophy wall permanently."*
6. **Show the lobby**, so the ledger and trophy wall are visible.

Don't script it word for word. Just say what you see.

Tools: **Windows + G** opens the built-in recorder. Or OBS if you have it.

---

## Step 7 — Submit

Go to the hackathon page → **Submit Build**. You'll need:

- **Repo link:** `https://github.com/YOURNAME/house-gnome`
- **Live realm:** `https://gno.land/r/YOUR_ADDRESS/ninesquares`
- **Demo video:** a YouTube/Drive link
- **Short description:** one or two sentences

Before you hit submit, open **README.md** and replace the live-realm line at the top with
your real link.

---

## If something goes wrong

| What you see | Fix |
|---|---|
| `No key found` | Step 3 didn't finish. Run `bash hack/1-setup-key.sh` again |
| `You need at least 7,700,000 ugnot` | Faucet hasn't sent enough. Request again |
| `PkgExistError` | That path is taken — you already deployed. That's fine, your game is live |
| `package name does not match path` | Don't hand-edit the path. Re-run `bash hack/2-deploy.sh` |
| `gnokey: command not found` | Run `source ~/.bashrc`, then try again |
| Script can't find `realm/ninesquares.gno` | You're in the wrong folder. `ls` to look around |

Paste any error to me and we'll sort it in one message.

---

## Why Codespaces is the right call here

We spent an evening on `wsl --install` failing with `0x8000...` on Windows. That was a
Windows problem, not a project problem. Nothing about your laptop was wrong — the tooling
just didn't want to cooperate.

Codespaces gives you the same Linux environment with none of that friction. It's a normal
way to work, not a workaround. Just remember: **save your 24 words outside Codespaces.**
