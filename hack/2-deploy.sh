#!/usr/bin/env bash
# House Gnome — STEP 2: deploy the realm to the Onyx testnet and play one move.
# Run this in the Codespaces terminal AFTER the faucet has funded your address.
set -uo pipefail
export PATH="$PATH:$HOME/.gno/bin"

RPC="https://rpc.onyx.testnets.gno.land:443"
CHAIN="onyx-1"

echo "=============================================="
echo " STEP 2 of 2 — deploy to the Onyx testnet"
echo "=============================================="
echo

# --- find the key ---------------------------------------------------------
KEY=$(gnokey list | sed -n 's/^[0-9]*\. \([^(]*\) (local).*/\1/p' | head -1 | xargs)
if [ -z "${KEY:-}" ]; then
  echo "!! No key found. Run step 1 first:  bash hack/1-setup-key.sh"; exit 1
fi
ADDR=$(gnokey list | sed -n 's/.*addr: \(g1[a-z0-9]*\).*/\1/p' | head -1)
echo ">> Using key '$KEY'  (address $ADDR)"
echo

# --- check we have money --------------------------------------------------
BAL_RAW=$(gnokey query "bank/balances/$ADDR" -remote "$RPC" 2>/dev/null)
echo ">> Balance: $BAL_RAW"
BAL=$(echo "$BAL_RAW" | sed -n 's/.*"\([0-9]*\)ugnot".*/\1/p')
if [ -z "${BAL:-}" ] || [ "$BAL" -lt 7700000 ]; then
  echo
  echo "!! You need at least 7,700,000 ugnot (7.7 GNOT) and you have ${BAL:-0}."
  echo "   Go to https://faucet.gno.land , paste $ADDR, request funds, then run this again."
  echo "   If the faucet gave less than that, wait for its cooldown and request again."
  exit 1
fi
echo ">> Enough funds. Good."
echo

# --- build a deploy folder with the correct namespaced path ---------------
WORK="$HOME/deploy-ninesquares"
rm -rf "$WORK"; mkdir -p "$WORK"
cp "$(dirname "$0")/../realm/ninesquares.gno" "$WORK/" || {
  echo "!! Cannot find realm/ninesquares.gno. Are you in the house-gnome folder?"; exit 1; }

cat > "$WORK/gnomod.toml" <<EOF
module = "gno.land/r/$ADDR/ninesquares"
gno = "0.9"
EOF

PKGPATH="gno.land/r/$ADDR/ninesquares"
echo ">> Realm path will be: $PKGPATH"
echo

# --- deploy ---------------------------------------------------------------
echo ">> Deploying... (enter your passphrase)"
gnokey maketx addpkg \
  -pkgdir "$WORK" \
  -pkgpath "$PKGPATH" \
  -gas-fee 5000000ugnot -gas-wanted 900000000 \
  -broadcast -chainid "$CHAIN" -remote "$RPC" \
  "$KEY" || { echo "!! Deploy FAILED. Copy the error above to your helper."; exit 1; }

echo
echo "=============================================="
echo " DEPLOYED"
echo "=============================================="
echo "  https://gno.land/r/$ADDR/ninesquares"
echo
echo ">> Now playing one move to prove it works..."

gnokey maketx call -pkgpath "$PKGPATH" -func NewGame \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid "$CHAIN" -remote "$RPC" "$KEY" >/dev/null 2>&1

gnokey maketx call -pkgpath "$PKGPATH" -func Move -args "0" -args "4" \
  -gas-fee 1000000ugnot -gas-wanted 400000000 \
  -broadcast -chainid "$CHAIN" -remote "$RPC" "$KEY" >/dev/null 2>&1

echo
echo "  Look at this page — you should see TWO pieces on the board:"
echo "  https://gno.land/r/$ADDR/ninesquares:game/0"
echo
echo "  One is yours. One is the gnome's reply."
echo "  When you see both, the deployment is real and working."
echo
echo "  >>> NOW: copy that realm link into README.md, then record your demo video."
echo
