# Faulty Contract Variants

Regenerate all faulty variants from `src/IjazahSBT.sol`:

```bash
.venv/bin/python -I varian/buat_varian.py
```

## Variant Groups

- `terencana/C1..C9`: nine planned variants reproducing fault patterns from the smart contract security and credential verification literature, each targeting one invariant (`I1`–`I7`). Metadata is listed in `terencana/daftar.csv`.
- `sistematis/S01H..S24B`: 48 systematic mutation variants generated automatically from the 24 check lines (`if (...) revert ...;` or `if (...) return Hasil...;`) across the nine checked functions of `src/IjazahSBT.sol`. Each check line produces two variants: `H` (*hapus*, check deleted) and `B` (*balik*, condition negated).
- `sistematis/usulan_golongan.csv`: pre-execution relevance and minimum-transaction classification copied into `sistematis/daftar.csv` by `buat_varian.py`.

## Classification Definitions

- **Relevant (`relevan = ya`)**: alters a rule covered by invariants `I1`–`I7` (admin/issuer authorization, transfer locking, revocation, reissuance, at most one active token per diploma record, or verification outcome). Basic input checks (zero address, empty hash, and revoking an unregistered ID) are marked `tidak` (non-relevant).
- **Transaction class (`1` vs `>1`)**: minimum number of transactions required to trigger the fault starting from the invariant `setUp` state (initialized contract with an admin and an issuer, zero issued tokens).
- **No-trigger (`tanpa_pemicu`)**: variants that do not change contract accept/reject behavior or post-state with respect to `I1`–`I7` from `setUp` (`S02H`, `S09H`, `S16H`, `S17H`, `S19H`, e.g., when a downstream check or OpenZeppelin `_mint` still rejects the call with a different error selector).
- **Setup-failure (`gagal_disiapkan`)**: variants that cause `setUp` itself to revert (`S01B`, `S02B`, `S05B`, `S06B`).
