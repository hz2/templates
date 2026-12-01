#!/usr/bin/env bash
# instantiate each template like a user would, then run its flake checks
# usage: bash scripts/check.sh [template...]   (default: all)
set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [ $# -gt 0 ]; then
  templates=("$@")
else
  mapfile -t templates < <(nix eval --raw "$root#templates" \
    --apply 'ts: builtins.concatStringsSep "\n" (builtins.filter (n: n != "default") (builtins.attrNames ts))')
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
failed=()

for t in "${templates[@]}"; do
  echo "== $t"
  dest="$work/$t"
  if ! nix flake new -t "$root#$t" "$dest" >/dev/null; then
    failed+=("$t"); continue
  fi
  (
    cd "$dest" || exit 1
    # templates with a rename script get a demo name
    if [ -f init.sh ]; then sh init.sh "demo-$t" >/dev/null || exit 1; fi
    git init -q && git add -A
    nix flake check -L --keep-going
  ) || failed+=("$t")
done

if [ ${#failed[@]} -gt 0 ]; then
  echo "failed: ${failed[*]}" >&2
  exit 1
fi
echo "all passed: ${templates[*]}"
