#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"

TOOLCHAIN='leanprover/lean4:v4.30.0'
if [[ -n "${LEAN_BIN:-}" ]]; then
  compiler=("$LEAN_BIN")
else
  if ! elan toolchain list | grep -Eq '^leanprover/lean4:v4\.30\.0([[:space:]]|$)'; then
    printf 'An installed %s toolchain is required.\n' "$TOOLCHAIN" >&2
    exit 1
  fi
  compiler=(lean "+$TOOLCHAIN")
fi
version=$("${compiler[@]}" --version)
if [[ "$version" != 'Lean (version 4.30.0,'* ]]; then
  printf 'Unexpected Lean version: %s\n' "$version" >&2
  exit 1
fi
if grep -En '(^|[^[:alnum:]_])(sorry|admit|axiom)([^[:alnum:]_]|$)' Allocation.lean; then
  printf 'Proof placeholder or project axiom detected.\n' >&2
  exit 1
fi
report=$("${compiler[@]}" Allocation.lean)
printf '%s\n%s\n' "$version" "$report"
if [[ $(printf '%s\n' "$report" | grep -Fc 'depends on axioms: [propext, Classical.choice, Quot.sound]') != 9 ]]; then
  printf 'Unexpected axiom or diagnostic output.\n' >&2
  exit 1
fi
if [[ $(printf '%s\n' "$report" | wc -l | tr -d '[:space:]') != 9 ]]; then
  printf 'Unexpected compiler output.\n' >&2
  exit 1
fi
