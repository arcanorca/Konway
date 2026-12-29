#!/usr/bin/env bash
set -euo pipefail

# Bakes contents/shaders/*.frag and *.vert into the .qsb files that Qt loads.
# Set QSB to use a specific qsb binary.

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
shader_dir="${script_dir}/../contents/shaders"

qsb_bin="${QSB:-}"
if [[ -z "${qsb_bin}" ]]; then
  for candidate in qsb qsb-qt6 qsb6 /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb; do
    if command -v "${candidate}" >/dev/null 2>&1; then
      qsb_bin="${candidate}"
      break
    fi
  done
fi
if [[ -z "${qsb_bin}" ]]; then
  echo "qsb not found. Install the Qt 6 shader tools (often packaged as qt6-shadertools or qt6-shader-baker)." >&2
  exit 1
fi

# Plasma 6.0 runs on Qt 6.6. Newer qsb versions write a format it may not read,
# so ask for the older one where the option exists.
compat=()
if [[ "$("${qsb_bin}" --help 2>/dev/null)" == *--qsbversion* ]]; then
  compat=(--qsbversion 64)
fi

for source in "${shader_dir}"/*.frag "${shader_dir}"/*.vert; do
  # Qt Quick only accepts vertex shaders baked as batchable.
  batchable=()
  if [[ "${source}" == *.vert ]]; then
    batchable=(-b)
  fi
  "${qsb_bin}" ${batchable[@]+"${batchable[@]}"} --glsl "100 es,120,150" --hlsl 50 --msl 12 \
    ${compat[@]+"${compat[@]}"} -o "${source}.qsb" "${source}"
  echo "Baked $(basename "${source}").qsb"
done
