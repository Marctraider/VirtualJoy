#!/usr/bin/env bash
set -euo pipefail

CONFIG="/usr/share/inputplumber/devices/50-legion_go_2.yaml"
BACKUP_DIR="/var/lib/inputplumber/virtualjoy"
BACKUP="${BACKUP_DIR}/50-legion_go_2.yaml.original"

if [[ "${EUID}" -ne 0 ]]; then
    echo "Run this script with sudo."
    exit 1
fi

if [[ ! -f "${CONFIG}" ]]; then
    echo "InputPlumber Legion Go 2 profile not found: ${CONFIG}"
    exit 1
fi

if [[ "${1:-}" == "--restore" ]]; then
    if [[ ! -f "${BACKUP}" ]]; then
        echo "No VirtualJoy backup found at ${BACKUP}"
        exit 1
    fi
    cp -a "${BACKUP}" "${CONFIG}"
    systemctl restart inputplumber.service
    echo "Restored the original Legion Go 2 InputPlumber profile."
    exit 0
fi

mkdir -p "${BACKUP_DIR}"
if [[ ! -f "${BACKUP}" ]]; then
    cp -a "${CONFIG}" "${BACKUP}"
fi

python3 - "${CONFIG}" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
text = path.read_text()

if "name: Lenovo Legion Go 2" not in text:
    raise SystemExit("Unexpected InputPlumber profile; refusing to modify it.")

marker = "# VirtualJoy source: forward its special buttons through deck-uhid."
if marker not in text:
    anchor = "  # HIDRAWs"
    if anchor not in text:
        raise SystemExit("Could not find the HIDRAW source section; no changes made.")
    source = """  # VirtualJoy source: forward its special buttons through deck-uhid.
  - group: gamepad
    blocked: true
    unique: false
    evdev:
      name: "Virtual Gamepad"
      vendor_id: "1234"
      product_id: "5678"
      handler: event*

"""
    text = text.replace(anchor, source + anchor, 1)

if "target_devices:" not in text:
    raise SystemExit("Could not find target_devices; no changes made.")

if "  - xbox-elite" in text:
    text = text.replace("  - xbox-elite", "  - deck-uhid", 1)
elif "  - deck-uhid" not in text:
    raise SystemExit("Could not find the expected xbox-elite target; no changes made.")

path.write_text(text)
PY

systemctl restart inputplumber.service
echo "InputPlumber now includes VirtualJoy and uses the Steam Deck UHID target."
echo "Original profile backup: ${BACKUP}"
echo "To restore: sudo bash scripts/configure-inputplumber.sh --restore"
