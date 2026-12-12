#!/usr/bin/env bash
# Publish House Gnome to a Gno network, in the right order, with the right gas,
# and stop on the first failure.
#
# Usage:
#   ./hack/deploy-all.sh <key-name> [mainnet|testnet] [path-suffix]
#
# Examples:
#   ./hack/deploy-all.sh hackkey testnet        # Onyx, fresh path (…/ninesquares-v2)
#   ./hack/deploy-all.sh hackkey mainnet        # gnoland-1, canonical path (…/ninesquares)
#
# Why the network argument exists:
#   The hackathon requires a working deployment on BOTH Gno.land testnet and
#   Gno.land mainnet. They are different chains with different RPCs and chain IDs.
#   Using the wrong pair is the most common way a deploy silently fails.
#
# Why the order matters:
#   1. The realm imports the engine package. A realm cannot be published before
#      the package it depends on exists, so the package goes first.
#   2. Package paths must sit under the publisher's own address — you can only
#      deploy under gno.land/{p,r}/<your-g1-address>/. The script does that
#      rewrite into a temp copy and leaves your source untouched.
#   3. Gas budgets are measured, not guessed. See table below.
#
# Measured gas (real deployments, not estimates):
#   engine package publish : 52,531,937
#   realm publish          : 66,449,725
#   NewGame                :  2,494,434
#   Move   (first, cold)   : 330,041,157
#   Move   (typical)       :   1,968,830 – 36,624,071
#
# Storage deposit is charged on top of gas: 100 ugnot per byte of code+state.
# The engine is 21,143 bytes → ~2.11 GNOT. The realm is 27,584 bytes → ~2.76 GNOT.
# Budget ~6 GNOT of unlocked GNOT for a fresh mainnet deploy of all three:
#   engine 2.11 GNOT + classic realm 2.77 GNOT + misere realm 1.08 GNOT,
#   plus gas. Measured on the exact payload, at 100 ugnot per byte.
set -euo pipefail

KEY="${1:?usage: $0 <key-name> [mainnet|testnet] [path-suffix]}"
NET="${2:-mainnet}"
SUFFIX="${3:-}"

case "$NET" in
  mainnet)
    RPC="https://rpc.gno.land:443"
    CHAIN="gnoland-1"
    GNOWEB="https://gno.land"
    DEFAULT_SUFFIX=""          # canonical path, reserved for mainnet
    ;;
  testnet)
    RPC="https://rpc.onyx.testnets.gno.land:443"
    CHAIN="onyx-1"
    GNOWEB="https://onyx.testnets.gno.land"
    # The original testnet deployment already occupies …/ninesquares and is
    # stale (it predates the engine extraction). A new path is mandatory:
    # a deployed package can never be overwritten — re-publishing the same
    # path fails with "package already exists".
    DEFAULT_SUFFIX="-v2"
    ;;
  *)
    echo "unknown network '$NET' — use mainnet or testnet"; exit 1 ;;
esac

SUFFIX="${SUFFIX:-$DEFAULT_SUFFIX}"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
command -v gnokey >/dev/null || { echo "gnokey not found on PATH"; exit 1; }

echo "→ network : $NET ($CHAIN)"
echo "→ rpc     : $RPC"

ADDR="$(gnokey list | grep -- "$KEY" | head -1 | sed -nE 's/.*addr: (g1[a-z0-9]+).*/\1/p')"
[ -n "$ADDR" ] || { echo "could not find key '$KEY' in gnokey list"; exit 1; }
echo "→ key     : $KEY ($ADDR)"

PKG_PATH="gno.land/p/$ADDR/engine$SUFFIX"
REALM_PATH="gno.land/r/$ADDR/ninesquares$SUFFIX"
MISERE_PATH="gno.land/r/$ADDR/misere$SUFFIX"
echo "→ package : $PKG_PATH"
echo "→ realm   : $REALM_PATH"
echo "→ misere  : $MISERE_PATH"
echo

# Warn loudly if the balance looks too thin for the deposits.
BAL="$(gnokey query "bank/balances/$ADDR" -remote "$RPC" 2>/dev/null | grep -oE '[0-9]+ugnot' | head -1 || true)"
if [ -n "$BAL" ]; then
  N="${BAL%ugnot}"
  echo "→ balance : $BAL"
  if [ "$N" -lt 7000000 ]; then
    echo "  ⚠  under 7 GNOT. Three package publishes lock ~6.0 GNOT of deposit"
    echo "     on top of gas. If this fails, it will fail on the deposit."
  fi
else
  echo "→ balance : (could not read — continuing)"
fi
echo

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
mkdir -p "$STAGE/engine" "$STAGE/realm" "$STAGE/misere"

# Copy the source, then rewrite the module paths to the publisher's address.
# Test files are deliberately excluded: they are not part of the deployment
# and would only inflate the storage deposit.
cp "$ROOT"/engine/engine.gno "$ROOT"/engine/reference.gno "$STAGE/engine/"
cp "$ROOT"/realm/ninesquares.gno "$STAGE/realm/"
cp "$ROOT"/realm/misere/misere.gno "$STAGE/misere/"

cat > "$STAGE/engine/gnomod.toml" <<EOF
module = "$PKG_PATH"

gno = "0.9"
EOF

cat > "$STAGE/realm/gnomod.toml" <<EOF
module = "$REALM_PATH"

gno = "0.9"

[dependencies]
"$PKG_PATH" = "0.0.0"
EOF

cat > "$STAGE/misere/gnomod.toml" <<EOF
module = "$MISERE_PATH"

gno = "0.9"

[dependencies]
"$PKG_PATH" = "0.0.0"
EOF

sed -i.bak "s|gno.land/p/gnome/engine|$PKG_PATH|g" \
  "$STAGE/engine"/*.gno "$STAGE/realm"/*.gno "$STAGE/misere"/*.gno
rm -f "$STAGE"/*/*.bak

# Fail early with a clear message instead of a confusing deposit error.
if grep -q 'gno.land/p/gnome/engine' "$STAGE/realm/ninesquares.gno" "$STAGE/misere/misere.gno"; then
  echo "✗ rewrite failed: a realm still imports gno.land/p/gnome/engine"; exit 1
fi

echo "→ publishing the engine package (expect ~52.5M gas, budgeted 400M)"
gnokey maketx addpkg "$KEY" \
  -pkgpath "$PKG_PATH" \
  -pkgdir "$STAGE/engine" \
  -gas-wanted 400000000 -gas-fee 4000000ugnot \
  -broadcast -chainid "$CHAIN" -remote "$RPC"

echo
echo "→ publishing the realm (expect ~66.4M gas, budgeted 900M)"
gnokey maketx addpkg "$KEY" \
  -pkgpath "$REALM_PATH" \
  -pkgdir "$STAGE/realm" \
  -gas-wanted 900000000 -gas-fee 9000000ugnot \
  -broadcast -chainid "$CHAIN" -remote "$RPC"

echo
echo "→ publishing the misere realm (same engine, inverted rules)"
gnokey maketx addpkg "$KEY" \
  -pkgpath "$MISERE_PATH" \
  -pkgdir "$STAGE/misere" \
  -gas-wanted 900000000 -gas-fee 9000000ugnot \
  -broadcast -chainid "$CHAIN" -remote "$RPC"

echo
echo "Published on $NET ($CHAIN):"
echo "  package: $PKG_PATH"
echo "  realm  : $REALM_PATH"
echo "  misere : $MISERE_PATH"
echo
echo "Check it renders:"
echo "  $GNOWEB/r/$ADDR/ninesquares$SUFFIX"
echo "  $GNOWEB/r/$ADDR/misere$SUFFIX"
echo
echo "If the path differs from what web/index.html points at, either:"
echo "  a) redeploy with the suffix the client expects, or"
echo "  b) update PKG / RPC / CHAIN_ID at the top of web/index.html and re-publish the site."
echo
echo "Then record the result in SUBMISSION.md — the hackathon requires both:"
echo "  Mainnet deployment link: $GNOWEB/r/$ADDR/ninesquares$SUFFIX"
echo "  Mainnet realm or package path: $REALM_PATH"
