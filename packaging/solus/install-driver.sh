#!/usr/bin/env bash
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo excalibur-control-center-install-driver" >&2
  exit 1
fi

DRIVER_SOURCE="/usr/src/casper-wmi-__DRIVER_VERSION__"
DKMS_CONF="$DRIVER_SOURCE/dkms.conf"
KERNEL_VERSION="$(uname -r)"

if ! command -v dkms >/dev/null 2>&1; then
  echo "DKMS is not installed. Install it and the matching kernel headers first." >&2
  exit 1
fi

if [ ! -d "/lib/modules/$KERNEL_VERSION/build" ]; then
  echo "Matching build headers are missing for kernel $KERNEL_VERSION." >&2
  exit 1
fi

# shellcheck disable=SC1090
source "$DKMS_CONF"

groupadd -f excalibur

if ! dkms status -m "$PACKAGE_NAME" -v "$PACKAGE_VERSION" 2>/dev/null | grep -q .; then
  dkms add -m "$PACKAGE_NAME" -v "$PACKAGE_VERSION"
fi

dkms install -m "$PACKAGE_NAME" -v "$PACKAGE_VERSION" -k "$KERNEL_VERSION"
modprobe "$PACKAGE_NAME"
udevadm control --reload-rules
udevadm trigger --subsystem-match=leds --action=change
/usr/local/libexec/excalibur-control-center/apply-sysfs-permissions all

echo "Installed $PACKAGE_NAME/$PACKAGE_VERSION for kernel $KERNEL_VERSION."
echo "Add your user to the excalibur group, then log out and back in."
