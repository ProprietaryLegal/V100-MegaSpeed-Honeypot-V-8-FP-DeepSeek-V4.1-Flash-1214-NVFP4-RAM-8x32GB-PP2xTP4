#!/usr/bin/env bash
# run.sh CARD CARD CARD CARD CARD CARD CARD CARD   Eight 32 GB V100s, four per NVLink board, as nvidia-smi numbers them.
# Fetches the V100 Megaspeed Honeypot engine in the version this page was measured with, then builds, packs and starts it.
# The settings are the engine's: ENGRAM, CHATS, LONGEST, PORT, CUDA, HONEYPOT_HOME (engine/scripts/deepseek.sh).
set -euo pipefail
cd "$(dirname "$0")"
[[ $# == 8 ]] || { echo "Give eight cards, four per NVLink board, for example: ./run.sh 0 1 2 3 4 5 6 7" >&2; exit 1; }
version=$(cat ENGINE)
if [[ ! -d engine ]]; then
  git clone --branch "$version" --depth 1 https://github.com/ProprietaryLegal/V100-MegaSpeed-Honeypot-Engine.git engine
elif [[ $(git -C engine describe --tags --exact-match 2> /dev/null) != "$version" ]]; then # after a git pull of this repository
  git -C engine fetch --depth 1 origin "refs/tags/$version:refs/tags/$version"
  git -C engine checkout -q "$version"
fi
exec engine/scripts/deepseek.sh "$@"
