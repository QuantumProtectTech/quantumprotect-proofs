#!/usr/bin/env python3
"""Trusted checker. Never source this script from an untrusted PR checkout."""
import argparse
import json
import os
import re
import resource
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FORBIDDEN = re.compile(r"\b(sorry|sorryAx|axiom|native_decide|macro|syntax|notation|elab|unsafe|"
                       r"implemented_by|extern|run_tac|run_elab|set_option|initialize)\b|#")
ALLOW_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}


def command(args, timeout=900):
    def limit_memory():
        resource.setrlimit(resource.RLIMIT_AS, (4 * 1024 ** 3, 4 * 1024 ** 3))
    return subprocess.run(args, cwd=ROOT, capture_output=True, text=True,
                          timeout=timeout, preexec_fn=limit_memory)


def verify(unit_id, base=None):
    if not re.fullmatch(r"[A-Z0-9][A-Z0-9.-]{1,50}", unit_id):
        return "rejected", "Invalid unit identifier"
    manifest_path = ROOT / f"units/{unit_id}.json"
    if not manifest_path.exists():
        return "rejected", "Unknown manifest"
    # CI's trusted manifest is materialized from main before this script runs.
    manifest = json.loads(manifest_path.read_text())
    relative = manifest["path"]
    if not re.fullmatch(r"Proofs/[A-Z0-9][A-Z0-9.-]*\.lean", relative):
        return "rejected", "Invalid assigned path"
    proof_path = ROOT / relative
    if proof_path.is_symlink() or not proof_path.is_file() or proof_path.stat().st_size > 262144:
        return "rejected", "Missing, linked or oversized proof file"
    if base:
        changed = command(["git", "diff", "--name-only", base, "HEAD"]).stdout.splitlines()
        if changed != [relative]:
            return "rejected", "Exactly the assigned proof file may change"
    source = proof_path.read_text()
    if FORBIDDEN.search(source):
        return "rejected", "Forbidden proof token"
    imports = re.findall(r"^\s*import\s+(.+)$", source, re.M)
    if imports != ["Lab.Spec"]:
        return "rejected", "Only import Lab.Spec is allowed"
    try:
        result = command(["lake", "build"])
        if result.returncode:
            return "fault", "Trusted specification did not build"
        # Lake's import search path contains its build directory, not Proofs/.
        # Put the compiled module there so the independent statement check
        # imports exactly the module just compiled.
        compiled = ROOT / ".lake/build/lib/lean" / Path(relative).with_suffix(".olean")
        compiled.parent.mkdir(parents=True, exist_ok=True)
        result = command(["lake", "env", "lean", "-o", str(compiled), relative])
        if result.returncode:
            return "rejected", result.stdout[-4000:] + result.stderr[-4000:]
        # A module path may contain a dash when quoted as a Lean identifier.
        module = "Proofs.«" + proof_path.stem + "»"
        namespace = unit_id.replace("-", "").replace(".", "_")
        check = (f"import {module}\nopen Lab\n"
                 f"theorem qpChecked : {manifest['statement_lean']} := Proofs.{namespace}.main\n"
                 "#print axioms qpChecked\n")
        (ROOT / "Check.lean").write_text(check)
        result = command(["lake", "env", "lean", "Check.lean"])
        if result.returncode:
            return "rejected", "Proof does not establish the assigned statement"
        found = re.search(r"depends on axioms:\s*\[([^\]]*)\]", result.stdout, re.S)
        no_axioms = "does not depend on any axioms" in result.stdout
        if not found and not no_axioms:
            return "fault", "Could not parse the kernel axiom report"
        axioms = {a.strip() for a in found.group(1).split(",") if a.strip()} if found else set()
        if axioms - ALLOW_AXIOMS:
            return "rejected", "Disallowed axiom dependencies"
        return "accepted", "Statement and axiom dependencies checked by Lean"
    except subprocess.TimeoutExpired:
        return "rejected", "Build exceeded 15 minutes"
    except (OSError, ValueError):
        return "fault", "Checker runtime unavailable"


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("unit")
    parser.add_argument("--base")
    parser.add_argument("--pr", type=int, default=0)
    args = parser.parse_args()
    verdict, reason = verify(args.unit, args.base)
    Path("verdict.json").write_text(json.dumps({"verdict": verdict, "reason": reason,
                                              "unit_id": args.unit, "pr_number": args.pr}))
    print(verdict.upper() + ": " + reason)
    raise SystemExit(0 if verdict == "accepted" else 2 if verdict == "fault" else 1)
