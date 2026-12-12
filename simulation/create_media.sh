#!/usr/bin/env bash
# Create a new, file-backed FAT16 lab volume. Never opens a physical device.
set -euo pipefail
source_dir="${1:?Usage: create_media.sh POSTER_FOLDER NEW_VOLUME_FILE}"
volume="${2:?Specify a new file path}"
if [[ -e "$volume" || -L "$volume" ]]; then
  echo "Choose a new path for the virtual disk" >&2
  exit 1
fi
mkfs.fat -C -F 16 -n CAMPUSHOPE "$volume" 16384
mmd -i "$volume" ::/Artwork ::/Records
mcopy -i "$volume" "$source_dir/Approved.png" "$source_dir/Draft.png" ::/Artwork/
mcopy -i "$volume" "$source_dir/Approval.txt" ::/Records/
mdir -i "$volume" -/ ::
