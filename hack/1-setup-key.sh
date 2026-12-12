#!/usr/bin/env bash
# House Gnome — STEP 1: install the Gno tools and create your wallet key.
# Run this in the Codespaces terminal. It does not touch the blockchain yet.
set -uo pipefail

echo "=============================================="
echo " STEP 1 of 2 — tools + your wallet key"
echo "=============================================="
echo

echo ">> Installing the Gno tools (takes a minute)..."
curl -fsSL https://raw.githubusercontent.com/gnolang/gno/master/misc/install.sh | sh || {
  echo "!! Installer failed. Stop and tell your helper."; exit 1; }

grep -q '.gno/bin' "$HOME/.bashrc" 2>/dev/null || echo 'export PATH="$PATH:$HOME/.gno/bin"' >> "$HOME/.bashrc"
export PATH="$PATH:$HOME/.gno/bin"

echo
echo ">> Installed versions:"
gno version
gnokey version

echo
echo "=============================================="
echo " Now creating your key."
echo "=============================================="
echo
echo "  You will be asked for a passphrase TWICE."
echo "  Then you get 24 words."
echo
echo "  *** THE 24 WORDS ARE YOUR RECOVERY PHRASE ***"
echo "  Copy them somewhere OUTSIDE Codespaces right now"
echo "  (email them to yourself, or write them on paper)."
echo "  Codespaces can be deleted. The words cannot be recovered."
echo
read -r -p "  Press Enter when you are ready... " _

gnokey add hackkey || { echo "!! Key creation failed. Stop and tell your helper."; exit 1; }

echo
echo "=============================================="
echo " YOUR ADDRESS"
echo "=============================================="
gnokey list

ADDR=$(gnokey list | sed -n 's/.*addr: \(g1[a-z0-9]*\).*/\1/p' | head -1)

echo
echo "  Your address is:  $ADDR"
echo
echo "  >>> COPY THAT ADDRESS. <<<"
echo "  Next: go to https://faucet.gno.land , paste it, and request funds."
echo "  You need about 8 GNOT (8,000,000 ugnot) to deploy."
echo
echo "  When the faucet has sent the money, run:  bash hack/2-deploy.sh"
echo
