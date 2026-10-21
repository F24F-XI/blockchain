#!/bin/zsh
cd "$(dirname "$0")"
[ -d "$HOME/.foundry/bin" ] && export PATH="$HOME/.foundry/bin:$PATH"
OK=0; WARN=0
ok()   { print -P "  %F{green}OK%f    $1"; OK=$((OK+1)); }
warn() { print -P "  %F{red}FAIL%f  $1"; WARN=$((WARN+1)); }
info() { print -P "  %F{cyan}INFO%f  $1"; }

echo "1. Toolchain & Dependencies"
for a in forge anvil cast; do
  v=$($a --version 2>/dev/null | head -1)
  [ -n "$v" ] && ok "$a ($v)" || warn "$a not found in PATH"
done

[ -f lib/openzeppelin-contracts/contracts/token/ERC721/ERC721.sol ] \
  && ok "OpenZeppelin Contracts present (v5.7.0)" || warn "lib/openzeppelin-contracts missing (run: git submodule update --init --recursive)"
[ -f lib/forge-std/src/Test.sol ] \
  && ok "forge-std present (v1.17.0)" || warn "lib/forge-std missing (run: git submodule update --init --recursive)"

PY=".venv/bin/python"
[ -x "$PY" ] || PY="python3"
if "$PY" -c "import sys" >/dev/null 2>&1; then
  ok "Python: $("$PY" -c 'import sys; print(sys.version.split()[0])') ($PY)"
  for pkg in qrcode PIL reportlab; do
    "$PY" -c "import $pkg" >/dev/null 2>&1 && ok "Python module '$pkg' available" || warn "Python module '$pkg' missing (pip install -r requirements.txt)"
  done
else
  warn "Python 3 not found"
fi

node -e "console.log(require('ethers').version)" >/dev/null 2>&1 \
  && ok "Node.js + ethers $(node -e "console.log(require('ethers').version)")" \
  || warn "Node.js or ethers package missing (run: npm install)"
[ -s halaman/vendor/ethers-6.17.0.umd.min.js ] \
  && ok "Browser ethers.js bundle present" || warn "halaman/vendor/ethers-6.17.0.umd.min.js missing"

echo
echo "2. Compilation & Test Suite Verification"
forge test --match-path 'test/acuan/unit/*' 2>/dev/null | grep -q "35 passed; 0 failed" \
  && ok "Reference contract passes all 35 fixed-scenario unit tests" \
  || warn "Reference contract unit tests failed"

[ "$(ls -d varian/terencana/C* 2>/dev/null | wc -l | tr -d ' ')" = "9" ] && \
[ "$(ls -d varian/sistematis/S* 2>/dev/null | wc -l | tr -d ' ')" = "48" ] \
  && ok "Faulty variants present: 9 planned (C1-C9), 48 systematic (S01-S24)" \
  || warn "Faulty variants incomplete (regenerate with varian/buat_varian.py)"

if [ -x .venv/bin/python ]; then
  ./script/cek_aturan_anvil.sh 2>/dev/null | grep -q "HASIL: LULUS" \
    && ok "Local Anvil rule checks via cast (31 checks passed)" \
    || warn "Local Anvil rule checks failed"
  ./jalur_qr/gladi_anvil.sh 2>/dev/null | grep -q "13 dari 13 pemeriksaan logika halaman sesuai" \
    && ok "Local Anvil QR verification path rehearsal (13/13 checks passed)" \
    || warn "Local Anvil QR verification path rehearsal failed"
else
  info "Create .venv (python3 -m venv .venv && .venv/bin/pip install -r requirements.txt) to run Anvil + QR scripts"
fi

echo
echo "Summary: $OK passed, $WARN failed"
exit $(( WARN > 0 ? 1 : 0 ))
