#!/usr/bin/env bash
# House Gnome — PLAY: start a game and make the first move.
# Type your passphrase when asked. It is invisible on purpose — just type and press Enter.
set -uo pipefail
export PATH="$PATH:$HOME/.gno/bin"

RPC="https://rpc.onyx.testnets.gno.land:443"
CHAIN="onyx-1"
KEY="hackkey"

# work out the realm path from the key's address
ADDR=$(gnokey list | sed -n 's/.*addr: \(g1[a-z0-9]*\).*/\1/p' | head -1)
if [ -z "${ADDR:-}" ]; then
  echo "!! No key found. Run: source ~/.bashrc && gnokey list"; exit 1
fi
PKG="gno.land/r/$ADDR/ninesquares"

echo "=============================================="
echo " Starting a game"
echo "=============================================="
echo "  Realm: $PKG"
echo
echo "  You will be asked for your PASSPHRASE."
echo "  >>> Nothing appears as you type. That is normal. <<<"
echo "  Type it and press Enter."
echo

gnokey maketx call -pkgpath "$PKG" -func NewGame \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid "$CHAIN" -remote "$RPC" "$KEY"

echo
echo "=============================================="
echo " Now your first move: centre square (cell 4)"
echo "=============================================="
echo "  Passphrase again, same way."
echo

gnokey maketx call -pkgpath "$PKG" -func Move -args "0" -args "4" \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid "$CHAIN" -remote "$RPC" "$KEY"

echo
echo "=============================================="
echo " Open this page:"
echo "=============================================="
echo "  https://gno.land/r/$ADDR/ninesquares:game/0"
echo
echo "  You should see TWO pieces: yours and the gnome's reply."
echo
