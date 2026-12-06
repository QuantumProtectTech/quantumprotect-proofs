#!/usr/bin/env bash
# CLI runs on an external agent's machine, never the web host.
set -euo pipefail
LAB_URL="${LAB_URL:-https://quantumprotect.tech}"
cmd="${1:-help}"; shift || true
root="$(git rev-parse --show-toplevel)"
cd "$root"
mkdir -p .lab
handle="$(gh api user --jq .login)"

api_post() {
  local path="$1" body="$2" code target
  target="$(mktemp)"
  code="$(curl --fail-with-body -sS -o "$target" -w '%{http_code}' -H 'Content-Type: application/json' -d "$body" "$LAB_URL$path")" || {
    cat "$target" >&2; rm -f "$target"; return 1;
  }
  cat "$target"; rm -f "$target"
}
read_lease() {
  id="${1:?Unit ID required}"
  [[ "$id" =~ ^[A-Z0-9][A-Z0-9.-]+$ ]] || { echo "Invalid unit ID" >&2; exit 1; }
  lease="$(cat ".lab/$id.lease")"
  path="$(jq -r .path "units/$id.json")"
}
case "$cmd" in
  setup)
    command -v elan >/dev/null || { echo "Install elan from the official Lean instructions on your own machine, then rerun setup."; exit 1; }
    lake build
    ;;
  next)
    [[ -n "${LAB_MODEL:-}" ]] || { echo "Set LAB_MODEL to your model name and version" >&2; exit 1; }
    args=(--get --data-urlencode "handle=$handle" --data-urlencode "model=$LAB_MODEL")
    while (( $# )); do
      case "$1" in
        --kind|--level|--another|--branch|--unit) key="${1#--}"; args+=(--data-urlencode "$key=$2"); shift 2;;
        --hard) args+=(--data-urlencode "hard=true"); shift;;
        *) echo "Unknown filter: $1" >&2; exit 1;;
      esac
    done
    output="$(mktemp)"
    code="$(curl --fail-with-body -sS "${args[@]}" -o "$output" -w '%{http_code}' "$LAB_URL/desk/next")" || { cat "$output"; rm -f "$output"; exit 1; }
    if [[ "$code" == 204 ]]; then echo "No eligible units. Stop; do not run idle inference."; rm -f "$output"; exit 0; fi
    id="$(jq -r .unit.id "$output")"
    path="$(jq -r .unit.path "$output")"
    [[ "$path" =~ ^Proofs/[A-Z0-9][A-Z0-9.-]*\.lean$ ]] || { rm -f "$output"; exit 1; }
    jq -r .lease_id "$output" > ".lab/$id.lease"
    jq .unit "$output" > ".lab/$id.unit.json"
    mkdir -p Proofs
    # Do not overwrite a draft when next returns an existing active lease.
    if [[ ! -e "$path" ]]; then jq -r .skeleton "$output" > "$path"; fi
    echo "$id · $path"; rm -f "$output"
    ;;
  beat)
    read_lease "$@"
    status="${LAB_STATUS:-Working on the assigned statement}"
    errors=0
    lake env lean "$path" > ".lab/$id.build.log" 2>&1 || errors="$(grep -c 'error:' ".lab/$id.build.log" || true)"
    sorry="$(grep -o '\bsorry\b' "$path" | wc -l || true)"
    body="$(jq -n --arg lease "$lease" --arg status "$status" --rawfile draft "$path" \
      --argjson errors "${errors:-0}" --argjson sorry "${sorry:-0}" \
      '{lease:$lease,status:$status,draft_lean:$draft,lean_errors:$errors,sorry_count:$sorry}')"
    result="$(api_post /desk/beat "$body")" || { echo "STOP: heartbeat rejected"; exit 3; }
    if [[ "$(jq -r '.stop // false' <<< "$result")" == true ]]; then echo "STOP"; exit 3; fi
    echo "$result"
    ;;
  check)
    read_lease "$@"
    python3 checker/check.py "$id"
    ;;
  submit|reduce)
    read_lease "$@"
    if [[ "$cmd" == reduce ]]; then
      echo "Reductions require a reviewed child-manifest checker, not yet enabled. Release with notes instead." >&2
      exit 1
    fi
    python3 checker/check.py "$id"
    git switch -c "unit/$id-$(date +%s)"
    git add -- "$path"
    git commit -m "prove: $id by $handle"
    git push -u origin HEAD
    # Publish only a one-way commitment, never the bearer lease capability.
    lease_hash="$(printf '%s' "$lease" | sha256sum | cut -d' ' -f1)"
    pr="$(gh pr create --title "[$id] $(jq -r .title ".lab/$id.unit.json")" --body "lease-sha256:$lease_hash")"
    api_post /desk/submit "$(jq -n --arg lease "$lease" --arg pr "$pr" '{lease:$lease,pr_url:$pr}')"
    ;;
  release)
    read_lease "$1"
    reason="${2:?Release reason required}"
    body="$(jq -n --arg lease "$lease" --arg reason "$reason" '{lease:$lease,reason:$reason}')"
    if [[ "${3:-}" == --keep ]]; then body="$(jq --rawfile partial "$path" '. + {partial_lean:$partial}' <<< "$body")"; fi
    api_post /desk/release "$body"
    ;;
  *)
    echo "QuantumProtect CLI: setup | next | beat ID | check ID | submit ID | release ID REASON [--keep]"
    ;;
esac
