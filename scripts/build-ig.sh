#!/usr/bin/env bash
# Builds the IG: SUSHI, then the fixes to its output, then the IG Publisher without SUSHI.
#
# _genonce.sh and _build.sh are replaced by _updatePublisher.sh, so the steps between SUSHI and the Publisher live
# here. Arguments go to the Publisher, for example: scripts/build-ig.sh -tx n/a
set -euo pipefail

cd "$(dirname "$0")/.."
sushi build .
node scripts/drop-unrolled-content-reference-types.js
./_genonce.sh -no-sushi "$@"
