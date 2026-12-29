#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "${script_dir}/.." && pwd)"

package_id="$(grep -m1 '"Id"' "${repo_root}/metadata.json" | sed -E 's/.*"Id"[[:space:]]*:[[:space:]]*"([^"]+)".*/\1/')"
if [[ -z "${package_id}" ]]; then
  echo "Failed to read KPlugin.Id from metadata.json" >&2
  exit 1
fi

target_root="${HOME}/.local/share/plasma/wallpapers"
target_dir="${target_root}/${package_id}"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
  echo "kpackagetool6 not found. Konway needs KDE Plasma 6." >&2
  exit 1
fi

# Replace the whole folder, so files removed from the project do not linger.
rm -rf "${target_dir:?}"
mkdir -p "${target_dir}"
cp -R "${repo_root}/metadata.json" "${repo_root}/contents" "${repo_root}/LICENSE" "${target_dir}/"

echo "Deployed to: ${target_dir}"
echo "If Plasma still shows the old version, restart it:"
echo "  kquitapp6 plasmashell && kstart plasmashell"
