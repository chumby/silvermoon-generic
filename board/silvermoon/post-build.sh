#!/bin/sh
# Silvermoon post-build: kernel and device tree into /boot (U-Boot loads
# them from the root partition), the U-Boot environment, a console login on
# the display (tty1) as well as the serial port.
set -e
BOARD_DIR="$(dirname "$0")"

install -d "${TARGET_DIR}/boot"
install -m 0644 "${BINARIES_DIR}/uImage" "${TARGET_DIR}/boot/uImage"
install -m 0644 "${BINARIES_DIR}/pxa168-chumby8.dtb" "${TARGET_DIR}/boot/pxa168-chumby8.dtb"

# CONFIG_ENV_SIZE=0x20000 in Doug Brown's chumby8_defconfig
grep -v '^#' "${BOARD_DIR}/uboot-env.txt" | grep -v '^$' > "${BUILD_DIR}/uboot-env.txt"
"${HOST_DIR}/bin/mkenvimage" -s 0x20000 -o "${TARGET_DIR}/boot/uboot.env" "${BUILD_DIR}/uboot-env.txt"

# Login on the display console as well as on the serial console
if ! grep -q '^tty1::' "${TARGET_DIR}/etc/inittab"; then
	sed -i '/^ttyS0::/a tty1::respawn:/sbin/getty -L tty1 0 linux' "${TARGET_DIR}/etc/inittab"
fi

# Version file
cat > "${TARGET_DIR}/etc/silvermoon-release" <<EOT
NAME="Silvermoon"
ID=silvermoon
BUILD_DATE="$(date -u +%Y-%m-%d)"
EOT
