#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo excalibur-control-center-remove-driver" >&2
  exit 1
fi

DRIVER_SOURCE="/usr/src/casper-wmi-__DRIVER_VERSION__"
DKMS_CONF="$DRIVER_SOURCE/dkms.conf"

if [ ! -f "$DKMS_CONF" ]; then
  echo "DKMS source $DRIVER_SOURCE is missing; nothing to remove." >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$DKMS_CONF"

if ! command -v dkms >/dev/null 2>&1; then
  echo "DKMS is not installed; cannot remove the registered driver." >&2
  exit 1
fi

modprobe -r "$PACKAGE_NAME" 2>/dev/null || true
if dkms status -m "$PACKAGE_NAME" -v "$PACKAGE_VERSION" 2>/dev/null | grep -q .; then
  dkms remove -m "$PACKAGE_NAME" -v "$PACKAGE_VERSION" --all
fi

echo "Removed DKMS registrations for $PACKAGE_NAME/$PACKAGE_VERSION."
echo "You can now remove the excalibur-control-center package."
