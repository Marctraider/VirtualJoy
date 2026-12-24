#!/usr/bin/env bash
set -euo pipefail
echo "VirtualJoy uinput setup (CachyOS)"
sudo modprobe uinput
if [[ ! -e /dev/uinput ]]; then
  echo "ERROR: /dev/uinput was not created." >&2
  exit 1
fi
ls -l /dev/uinput
echo
echo "Temporary per-user ACL for testing:"
printf 'sudo setfacl -m u:%s:rw /dev/uinput\n' "$USER"
echo "Launch VirtualJoy as your regular user after applying the ACL."
