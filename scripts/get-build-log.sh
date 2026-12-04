#!/usr/bin/env bash
# Run on YOUR machine: download + decrypt a run's build log(s) (build-log-android / build-log-ios).
# collect.sh skips these on purpose; use this when a build job fails and you need the real error.
# Usage: bash scripts/get-build-log.sh <run_id> [private_key.pem] [out_dir]
set -euo pipefail
export PYTHONUTF8=1
RUN=$1
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
PRIV=${2:-$HOME/.mobile-agent-testers/${REPO//\//_}.pem}
OUT=${3:-runs/$RUN/buildlogs}
rm -rf "$OUT"; mkdir -p "$OUT/enc"
for art in $(gh api "repos/$REPO/actions/runs/$RUN/artifacts" --paginate -q '.artifacts[] | select(.expired | not) | .name | select(startswith("build-log-"))'); do
  gh run download "$RUN" -n "$art" -D "$OUT/enc/$art"
done
for key in "$OUT"/enc/*/*.key.bin; do
  [ -f "$key" ] || { echo "No build logs in run $RUN (expired after 7 days, or the build has not finished)"; exit 1; }
  name=$(basename "$key" .key.bin); dir=$(dirname "$key")
  pass=$(openssl pkeyutl -decrypt -inkey "$PRIV" -pkeyopt rsa_padding_mode:oaep -in "$key")
  mkdir -p "$OUT/$name"
  openssl enc -d -aes-256-cbc -pbkdf2 -in "$dir/$name.tgz.enc" -pass "pass:$pass" -out "$dir/$name.tgz"
  tar xzf "$dir/$name.tgz" -C "$OUT/$name"
  rm -f "$dir/$name.tgz"
done
echo "Decrypted build logs into $OUT:"
find "$OUT" -name '*.log' -print
