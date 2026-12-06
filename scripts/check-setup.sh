#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
mapfile -t package_specs < "$repo_dir/packages/official.txt"
package_names=("${package_specs[@]#*/}")
status=0

printf 'Kernel: %s\n' "$(uname -r)"
printf 'Filesystem root: %s\n' "$(findmnt --noheadings --output FSTYPE --target /)"
printf 'Desktop: %s\n' "${XDG_CURRENT_DESKTOP:-tidak terdeteksi}"

printf '\nPemeriksaan paket resmi\n'
if pacman -T "${package_names[@]}"; then
  printf 'Semua %d paket tercantum sudah terpasang.\n' "${#package_names[@]}"
else
  printf 'Pacman melaporkan paket di atas belum tersedia.\n' >&2
  status=1
fi

printf '\nStatus layanan\n'
for unit in NetworkManager.service docker.service vboxservice.service bluetooth.service; do
  unit_state=$(systemctl is-active "$unit" || true)
  printf '%s: %s\n' "$unit" "${unit_state:-tidak terdeteksi}"
done

exit "$status"
