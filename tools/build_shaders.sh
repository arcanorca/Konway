#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

QSB_BIN="${QSB_BIN:-$(command -v qsb || true)}"
if [[ -z "${QSB_BIN}" ]]; then
  QSB_BIN="/usr/lib/qt6/bin/qsb"
fi

targets=(--glsl "100 es,120,150" --hlsl 50 --msl 12)

for shader in life_step visualize population_probe tile_probe flow kilim; do
  "${QSB_BIN}" "${targets[@]}" -o "contents/shaders/${shader}.frag.qsb" "contents/shaders/${shader}.frag"
done

# Qt Quick only accepts vertex shaders compiled with -b (batchable).
"${QSB_BIN}" -b "${targets[@]}" -o contents/shaders/flow.vert.qsb contents/shaders/flow.vert
