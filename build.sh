#!/usr/bin/env bash
# Builds the trainer menu in src/ (Trainer.bin, TRlinker).
# Arguments are passed to make, for example:
#   ./build.sh disc GINEXIT=path/to/GINEXIT.BIN
set -e
cd "$(dirname "$0")/src"
make "$@"
