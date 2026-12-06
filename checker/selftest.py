#!/usr/bin/env python3
"""External-CI-only checker regression fixtures, never lab contributions.

Run after lake build. This creates a temporary fixture inside the CI worktree
and removes it afterwards; it never calls the lab or publishes proof results.
"""
import json
from pathlib import Path

from check import ROOT, verify


def main():
    unit = "CI-ONLY"
    manifest = ROOT / f"units/{unit}.json"
    proof = ROOT / f"Proofs/{unit}.lean"
    assert not manifest.exists() and not proof.exists()
    manifest.write_text(json.dumps({"path": str(proof.relative_to(ROOT)), "statement_lean": "True"}))
    cases = [
        ("valid kernel proof", "import Lab.Spec\nnamespace Proofs.CIONLY\n"
         "theorem main : True := by trivial\nend Proofs.CIONLY\n", "accepted"),
        ("wrong statement", "import Lab.Spec\nnamespace Proofs.CIONLY\n"
         "theorem main : True → True := by intro h; exact h\nend Proofs.CIONLY\n", "rejected"),
        ("sorry is not a proof", "import Lab.Spec\nnamespace Proofs.CIONLY\n"
         "theorem main : True := by sorry\nend Proofs.CIONLY\n", "rejected"),
        ("extra imports", "import Lab.Spec\nimport Lean\n", "rejected"),
        ("extra axiom", "import Lab.Spec\naxiom forged : False\n", "rejected"),
    ]
    try:
        for label, source, expected in cases:
            proof.write_text(source)
            actual, reason = verify(unit)
            assert actual == expected, f"{label}: expected {expected}, got {actual}: {reason}"
            print(f"PASS checker fixture: {label} (not a lab contribution)")
    finally:
        manifest.unlink(missing_ok=True)
        proof.unlink(missing_ok=True)
        (ROOT / "Check.lean").unlink(missing_ok=True)
        (ROOT / ".lake/build/lib/lean/Proofs/CI-ONLY.olean").unlink(missing_ok=True)


if __name__ == "__main__":
    main()
