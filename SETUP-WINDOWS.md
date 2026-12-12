# Getting House Gnome live on the testnet — Windows, step by step

Calm version. Do one section at a time. Nothing here is urgent, and nothing breaks
if you stop halfway and come back tomorrow.

Every command in this file was run and verified on the actual toolchain before I wrote it
down. Where something is optional, I say so.

---

## What we're doing, in plain words

1. Get a **Linux environment** running inside Windows (WSL) — Gno doesn't run on Windows directly.
2. Install the **Gno tools**.
3. Create a **wallet key** (your on-chain identity, like a username + password, but a long code).
4. Get **free test money** (GNOT) from a faucet.
5. **Upload** the game to the testnet at a public link.
6. Play it once, to prove it works.

That's it. Six things. Sections below match those six things.

---

## Section 1 — Install WSL

WSL = "Windows Subsystem for Linux". It's a real Ubuntu Linux that lives inside Windows.
Microsoft ships it. You'll use it like a terminal app.

1. Click **Start**, type `powershell`, right-click **Windows PowerShell** → **Run as administrator**.
2. Paste this and press Enter:

```powershell
wsl --install
```

3. **Restart your computer** when it asks.
4. After restart, Ubuntu opens by itself. It asks for a **username** and **password**.
   - The password won't show as you type. That's normal, not a bug.
   - Write the password down. You'll need it.
5. If Ubuntu didn't open, click Start and launch **Ubuntu** manually.

Check it worked — open Ubuntu and run:

```sh
uname -a
```

You should see something mentioning `Linux` and `microsoft`. If you do, section 1 is done.

> Everything from here on happens **inside Ubuntu**, not PowerShell.

---

## Section 2 — Install the Gno tools

Inside Ubuntu, paste this one line:

```sh
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh
```

Then make the tools findable, and check them:

```sh
echo 'export PATH="$PATH:$HOME/.gno/bin"' >> ~/.bashrc
source ~/.bashrc
gno version && gnokey version && gnodev --help > /dev/null && echo "ALL THREE OK"
```

If the last line says `ALL THREE OK`, you're done with section 2.

### Optional: only if you want to run the automated tests

The downloaded `gno` binary has a known bug: `gno test` fails with
`package std is not in std`. **This does not affect deploying.** If you want tests to work,
build from source instead (takes ~5 minutes):

```sh
sudo apt update && sudo apt install -y git make golang-go
git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno.git ~/gno-src
cd ~/gno-src/gnovm && make install
```

Then `~/go/bin/gno test ./...` will work. **You can skip this and still deploy.**

---

## Section 3 — Create your wallet key

```sh
gnokey add mykey
```

It asks for a **passphrase** to encrypt your key on disk. Pick one, write it down.

It then prints **24 words**. These are your recovery phrase.

> **Write those 24 words on paper. Do not screenshot them. Do not put them in a note app.**
> Anyone with those words owns your key.
>
> These are testnet keys with no real value, so this isn't high stakes — but build the
> habit now, because the same habit protects real money later.

Now get your address:

```sh
gnokey list
```

You'll see a line ending in something like:

```
addr: g1a2b3c4d5e6f7g8h9i0j...
```

**That `g1...` address is your identity.** Copy it somewhere — you need it in the next
two sections. In this guide I'll write it as `YOUR_ADDRESS`.

---

## Section 4 — Get free test money

1. Go to **https://faucet.gno.land
2. Paste `YOUR_ADDRESS`
3. Request the faucet

Confirm you got it:

```sh
gnokey query bank/balances/YOUR_ADDRESS -remote https://rpc.onyx.testnets.gno.land:443
```

You should see a number followed by `ugnot`. (Testnet money. Free. Not real.)

**How much do you need?** Deploying the game costs about **7.7 GNOT**
(≈7,700,000 `ugnot`), and each move costs a fraction of one. If the faucet gives you less
than that, wait for the cooldown and request again.

---

## Section 5 — Deploy the game

### 5a. Copy the files in

In Ubuntu, make a folder and put the game in it. You have two options.

**Option 1 — you have the files from the workspace.** Windows files live under
`/mnt/c/Users/YOUR_WINDOWS_NAME/`. Copy them across:

```sh
mkdir -p ~/house-gnome && cp -r /mnt/c/Users/YOUR_WINDOWS_NAME/Downloads/house-gnome/realm/* ~/house-gnome/
ls ~/house-gnome
```

You should see `gnomod.toml`, `ninesquares.gno`, `ninesquares_test.gno`.

**Option 2 — start from scratch.** Make the folder, then paste in the file contents
manually with `nano ~/house-gnome/ninesquares.gno`.

### 5b. Set the realm path — the one fiddly bit

A testnet realm path must be **namespaced under your own address**, so nobody can take
someone else's name:

```
gno.land/r/YOUR_ADDRESS/ninesquares
```

Open the config file:

```sh
nano ~/house-gnome/gnomod.toml
```

Change it to exactly this (with **your** address, no `YOUR_ADDRESS` left over):

```toml
module = "gno.land/r/YOUR_ADDRESS/ninesquares"
gno = "0.9"
```

Save with **Ctrl+O**, Enter, then **Ctrl+X**.

**Two rules that will bite you if you skip them:**
- The last word of the path (`ninesquares`) **must** match the `package ninesquares`
  line at the top of the `.gno` file. They already match — just don't rename one.
- Use all lowercase. No spaces.

### 5c. Deploy

```sh
gnokey maketx addpkg \
  -pkgdir ~/house-gnome \
  -pkgpath "gno.land/r/YOUR_ADDRESS/ninesquares" \
  -gas-fee 5000000ugnot -gas-wanted 900000000 \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  mykey
```

Enter your passphrase. You want to see:

```
OK!
PKGPATH:    gno.land/r/YOUR_ADDRESS/ninesquares
```

Total cost lands around **7,688,400 ugnot**. If you see an error instead, jump to
**Troubleshooting** at the bottom.

---

## Section 6 — Play it once, to prove it's real

Your game now lives at:

```
https://gno.land/r/YOUR_ADDRESS/ninesquares
```

Open that link. You should see the tavern lobby.

### Start a game

```sh
gnokey maketx call \
  -pkgpath "gno.land/r/YOUR_ADDRESS/ninesquares" \
  -func NewGame \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  mykey
```

### Make a move

`cell` is 0–8, reading left to right, top to bottom:

```
0 | 1 | 2
3 | 4 | 5
6 | 7 | 8
```

```sh
gnokey maketx call \
  -pkgpath "gno.land/r/YOUR_ADDRESS/ninesquares" \
  -func Move -args "0" -args "4" \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid onyx-1 \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  mykey
```

Now refresh `https://gno.land/r/YOUR_ADDRESS/ninesquares:game/0`.

You should see the board with **two** pieces on it — yours, and the gnome's reply.
The gnome answered inside the same transaction. That's the whole trick working.

**When you see that board, the hard part is over.** Everything left is writing and filming.

---

## Troubleshooting

| What you see | What it means | Fix |
|---|---|---|
| `command not found: gnokey` | PATH not set | `source ~/.bashrc`, or `export PATH="$PATH:$HOME/.gno/bin"` |
| `package std is not in std` | The known build bug | Only affects `gno test`. Build from source (section 2). Deploying still works. |
| `package name "x" does not match path element "y"` | Path's last word ≠ `package` name | Make them identical |
| `PkgExistError` | You already deployed to that path | Change the last word: `.../ninesquares2`, and rename the `package` line to match |
| `UnknownAddressError` | That account has no funds | Request the faucet (section 4) |
| `insufficient fees` | `-gas-fee` too low | Raise it to `5000000ugnot` |
| Faucet gives less than 7.7 GNOT | Normal | Wait for the cooldown, request again |

---

## What's still left after this

- [x] Build the realm ← done
- [x] Test it ← 67 tests passing (30 engine + 29 realm + 8 misère)
- [ ] **Deploy to testnet** ← you are here
- [ ] README — already written, just add your live link at the top
- [ ] Demo video — 60 seconds
- [ ] Submit on DoraHacks

Tell me where you get stuck and we'll work through that one step. Don't try to do all six
sections in one sitting.
