#!/usr/bin/env bash
# Build data/ from the forecasts in gribs/ (see `scripts/fetch.sh`), plus fresh buoy observations.
set -euo pipefail
shopt -s nullglob  # an empty gribs/ glob expands to nothing, not a literal path

# `uv run` syncs the environment before each command, which would reinstall the dev group into an
# environment deliberately built without it (`uv sync --no-dev`). Runtime deps are still installed.
export UV_NO_DEV=1

ROOT=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )/.." &> /dev/null && pwd )
cd "$ROOT"

DATA="data"
GRIBS="gribs"

# Everything in data/ is derived, so it is rebuilt from scratch
rm -rf "$DATA"
mkdir -p "$DATA"

# Convert GRIB2 files to our custom binary format
for f in "$GRIBS"/*.grib2; do
    uv run -m wavey2.apps.grib2bin "$f" --out-dir "$DATA"
done

# Download buoy data
# NOTE: buoy 46239 offline as of 2026/12/10
for id in 46236; do
    uv run -m wavey2.apps.download_buoy "$id" --out-dir "$DATA"
done

# Build index of forecast + buoy data
uv run -m wavey2.apps.build_index --data-dir "$DATA"
