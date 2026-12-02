#!/usr/bin/env bash
# Run on YOUR machine: downloads the encrypted artifacts of a run and decrypts them.
# Usage: bash scripts/collect.sh <run_id> [--all] [private_key.pem] [out_dir]
#   default: results-* (reports, screenshots, logs) and build-log-* only
#   --all:   every artifact, also app-android / app-ios (the encrypted apps, hundreds of MB)
# Default key: the one setup.sh created in ~/.mobile-agent-testers/
set -euo pipefail
ALL=false; ARGS=()
for a in "$@"; do if [ "$a" = --all ]; then ALL=true; else ARGS+=("$a"); fi; done
set -- "${ARGS[@]}"
RUN=$1
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
PRIV=${2:-$HOME/.mobile-agent-testers/${REPO//\//_}.pem}; OUT=${3:-runs/$1}
mkdir -p "$OUT/enc"
if [ "$ALL" = true ]; then
  gh run download "$RUN" -D "$OUT/enc"
else
  gh run download "$RUN" -D "$OUT/enc" -p 'results-*' -p 'build-log-*'
fi
for key in "$OUT"/enc/*/*.key.bin; do
  name=$(basename "$key" .key.bin); dir=$(dirname "$key")
  pass=$(openssl pkeyutl -decrypt -inkey "$PRIV" -pkeyopt rsa_padding_mode:oaep -in "$key")
  mkdir -p "$OUT/$name"
  openssl enc -d -aes-256-cbc -pbkdf2 -in "$dir/$name.tgz.enc" -pass "pass:$pass" | tar xz -C "$OUT/$name"
  python3 "$(dirname "$0")/agent_status.py" "$OUT/$name/results/agent-output.json" "$OUT/$name/results/agent-errors.txt" "$name" || true
done
python3 "$(dirname "$0")/summarize.py" "$OUT" > "$OUT/SUMMARY.md" && echo "Summary: $OUT/SUMMARY.md"
echo "How did it go? Tell us what it found, or where it got in the way: https://github.com/pierridotite/mobile-agent-testers/issues/new?template=usage-feedback.yml"
