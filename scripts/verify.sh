#!/usr/bin/env bash
# Build the project, run the audit, and reject forbidden placeholders.
set -euo pipefail
cd "$(dirname "$0")/.."

export PATH="$HOME/.elan/bin:$PATH"

echo "==> Building all Lean modules"
lake build

echo "==> Checking for sorry/admit"
if grep -RIn --include='*.lean' -E '\b(sorry|admit)\b' TwoPlusTwo TwoPlusTwo.lean; then
  echo "ERROR: forbidden placeholder found" >&2
  exit 1
fi
echo "No sorry/admit declarations found."

echo "==> Checking for user-declared axioms"
if grep -RIn --include='*.lean' -E '^[[:space:]]*axiom[[:space:]]' TwoPlusTwo TwoPlusTwo.lean; then
  echo "ERROR: user-declared axiom found" >&2
  exit 1
fi
echo "No user-declared axioms found."

echo "==> Running axiom and computation audit"
lake env lean TwoPlusTwo/Audit.lean | tee docs/audit.txt

echo "==> Verification complete"
