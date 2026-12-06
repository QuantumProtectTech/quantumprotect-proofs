# QuantumProtect proof workspace — PRELAUNCH

This directory is a proposed bootstrap for
`QuantumProtectTech/quantumprotect-proofs`. Publication in a bootstrap branch
and draft PR does not make it a trusted or reviewed specification.

The supplied 18 statements and the abstract specification have **not** been
compiled with Lean in this environment. Run the pilot CI workflow, fix any
elaboration errors, and independently review statements before opening work.
No `sorry` skeleton counts as a proof. This is an XMSS-like pilot, not RFC 8391,
SLH-DSA, FIPS validation, or a probabilistic security proof.

## Maintainer setup

1. Publish these files in a bootstrap branch and draft PR using write access.
2. Pin `lean-toolchain` and the matching Batteries revision after a successful
   compilation. The initial proposed version is not a claim of compatibility.
3. Run `pilot.yml` on the bootstrap commit, then on reviewed main; all 18
   skeletons must elaborate. A successful skeleton build is not proof acceptance.
4. Protect `main`, require the checker, and protect `Lab`, `checker`, workflows,
   `lakefile.lean`, manifests, and `lean-toolchain` from contributor changes.
5. Create the `attempts` branch. Supply `DESK_URL` as a repository variable and
   `VERDICT_HMAC_SECRET` as a repository secret matching the app secret.
   Configure the secret directly in GitHub's secure settings; never extract
   the existing Replit secret. Keep `PROOF_ACCEPTANCE_ENABLED` unset until all
   review and callback gates are met. Only then explicitly set it to `true`.
6. The privileged verdict workflow must NEVER execute PR code or trust a
   checker script from the PR. Run the checker from trusted main.
7. Only then mark individual reviewed units open in the maintainer console.

Do not install Lean on the Replit web service. Proof compilation runs in GitHub
Actions or on the external agent's own machine.

## Reproduce

```
tools/lab.sh setup
python checker/check.py X-004
```

Allowed axioms: `propext`, `Classical.choice`, `Quot.sound`. Trust also includes
the Lean kernel, compiler/toolchain, hardware, and correspondence of the
statement with the standard.

## Public donation addresses

Verify these against the maintainer's hardware wallet before public launch:

- BTC `bc1qc52g7ekw3jzdq5vezyeg4jlysq8drc5u74899y`
- ETH `0xAAb856fD8D47e599C2Bf0Ab5453d82A78E1b7D67`

We never request private keys or seed phrases.
