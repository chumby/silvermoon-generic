# Silvermoon: generic Linux for the Chumby 8

A small, ordinary Linux distribution for the **Chumby 8** (codename
Silvermoon, Marvell PXA168), built with [Buildroot](https://buildroot.org).
It runs a Linux 6.18 LTS kernel and a plain userland (glibc, BusyBox, udev),
not the Chumby software. Everything shows up under the usual `/dev` names
and works with the usual tools.

> **Status: early.** Built and tested on one unit. Reports and fixes are welcome.

## What works

| Hardware | Linux interface | Tools |
|---|---|---|
| 800×600 LCD (AUO A080SN01) | DRM `/dev/dri/card0`, fbdev `/dev/fb0`, text console on `tty1` | `modetest`, `fbset`, Xorg `modesetting` |
| Backlight | `/sys/class/backlight/backlight` | `echo 0..10 > brightness` |
| Resistive touchscreen | evdev, "Chumby 8 touchscreen" | `evtest`, tslib, libinput |
| Top button (GPIO 89) | evdev "gpio-keys", key `KEY_PROG1` | `evtest`; `XF86Launch1` in X |
| Speaker, headphones, microphone (WM8961) | ALSA card "Chumby Speaker" | `aplay`, `amixer`, `alsamixer` |
| Wi-Fi (Marvell SD8686) | `wlan0` (libertas_sdio, nl80211) | `wpa_supplicant`, `iw`, `wifi-setup` |
| 2 × USB-A host ports | USB 2.0 EHCI | `lsusb` |
| USB keyboards, mice | evdev / HID | |
| USB drives | `/dev/sdX`, mounted at `/media/<label>` | |
| USB Ethernet adapters | `eth0`… (AX88179, RTL8152/8153, ASIX, SMSC, CDC…) | `ip`, `ethtool` |
| SD/MMC, xD, Memory Stick, CF slots | internal USB card reader, `/dev/sdX`, mounted at `/media/<label>` | `cardslotd` |
| Serial console | `ttyS0`, 115200 8N1 | |
| Reboot | `reboot` (power cycle through the board's cryptoprocessor) | |

## Images

| defconfig | What you get |
|---|---|
| `silvermoon_defconfig` | Text console on the display and the serial port. Wi-Fi, ssh, USB, audio. |
| `silvermoon_x11_jwm_defconfig` | The same, plus X11 with **JWM**, xterm, the NetSurf web browser and an on-screen keyboard. Start it with `startx`. |
| `silvermoon_x11_icewm_defconfig` | The same with **IceWM** instead of JWM. |

You can pick packages yourself with `make menuconfig`. The Chumby-specific
options are under *External options → Silvermoon (Chumby 8)*.

Ready-built images of all three are on the
[Releases page](https://github.com/chumby/silvermoon-generic/releases/latest):
`silvermoon-console.img.gz`, `silvermoon-x11-jwm.img.gz` and
`silvermoon-x11-icewm.img.gz`, with their SHA-256 sums in `SHA256SUMS`.
To use one, skip [Building](#building) and go to
[Installing](#installing-on-your-chumby-8).

## Building

You need a Linux PC with
[Buildroot's usual requirements](https://buildroot.org/downloads/manual/manual.html#requirement)
(gcc, make, perl, python3, rsync, bc, cpio, unzip, file, wget…) and about
15 GB of free disk space. A first build takes from 30 minutes to a few hours.

```sh
git clone https://github.com/chumby/silvermoon-generic.git
git clone -b 2026.02.3 https://gitlab.com/buildroot.org/buildroot.git
cd buildroot
make BR2_EXTERNAL=../silvermoon-generic O=../output silvermoon_x11_jwm_defconfig
make -C ../output
```

This is tested with Buildroot **2026.02.3**. Use `silvermoon_defconfig`
for the console-only image.

The result is `output/images/sdcard.img` (and `sdcard.img.gz`): a complete
card image with the boot loaders, the kernel and the root filesystem.

### Optional: Tailscale

To build Tailscale into the image (see [VPNs and Tailscale](#vpns-and-tailscale)),
add it to the configuration before `make`:

```sh
printf 'BR2_PACKAGE_TAILSCALE_LITE=y\nBR2_PACKAGE_HOST_GO_BIN=y\n' >> ../output/.config
make -C ../output olddefconfig
```

or pick *tailscale-lite* in `make -C ../output menuconfig` (under
*External options → Silvermoon (Chumby 8)*). `BR2_PACKAGE_HOST_GO_BIN`
uses Go's pre-built compiler for the PC; without it Buildroot compiles Go
from source first, which takes much longer. On an output directory that
has been built already, `make -C ../output tailscale-lite` and then
`make -C ../output` add it.

## Installing on your Chumby 8

The Chumby 8 boots from the microSD card inside it. There is no flash memory
on the board: everything, including the first-stage boot loader, comes from
that card.

**Use a new card (1 GB or larger), and keep your original Chumby card.**
Writing the image replaces the whole card. To go back to the Chumby
software, put the original card back in.

1. Write the image to the card. On Linux (replace `/dev/sdX` with your card
   reader; check it with `lsblk` first, because `dd` overwrites whatever
   you point it at):

   ```sh
   sudo dd if=output/images/sdcard.img of=/dev/sdX bs=4M conv=fsync status=progress
   ```

   For a downloaded image, unpack it on the way:

   ```sh
   gunzip -c silvermoon-console.img.gz | sudo dd of=/dev/sdX bs=4M conv=fsync status=progress
   ```

   On Windows or macOS, use a card-writing tool such as balenaEtcher or
   Raspberry Pi Imager ("use custom image") with the `.img` or `.img.gz`
   file.

2. Put the card in the Chumby 8 and power it on. The splash screen shows,
   then the boot messages, then a login prompt on the display. Log in as
   **root**, which has no password.

3. On the first boot the root partition grows to fill the card.

### Serial console (optional)

The board has a 3.3 V serial console (`ttyS0`, 115200 8N1). You see the
boot loader and kernel messages there and can log in. Wi-Fi and a USB
keyboard are enough for everything else.

## First steps

```sh
passwd                                  # set a root password (needed for ssh)
wifi-setup "MyNetwork" "my password"    # join a Wi-Fi network
ip addr                                 # see your IP address
```

Wi-Fi networks are kept in `/etc/wpa_supplicant.conf`. A USB Ethernet adapter
gets an address by DHCP as soon as it is plugged in. You can then log in
over the network with `ssh root@<address>` (Dropbear).

The clock is UTC and is set by `ntpd` once the network is up. Change the
time zone by linking `/etc/localtime` to a file in `/usr/share/zoneinfo`.

### X11 (the x11 images)

```sh
startx
```

This starts JWM or IceWM. The taskbar is at the bottom; **Kbd** (JWM) or the
keyboard icon (IceWM) shows and hides the on-screen keyboard
(`matchbox-keyboard`). A USB mouse and keyboard work at the same time as the
touchscreen. The top button sends `XF86Launch1`: in JWM it opens the menu,
in IceWM it toggles the keyboard.

`netsurf` starts the web browser. It runs in a window under X, or full
screen when you start it from the text console. Take a screenshot with
`xwd -root -out shot.xwd`.

To start X at boot instead of the console, set `XSESSION_AUTOSTART=yes` in
`/etc/default/xsession`.

**Touchscreen calibration.** The image comes with a calibration that fits
most units. To make your own, leave X, then on the console run:

```sh
ts-calibrate-x
```

Touch the five crosshairs. The new calibration is written to
`/etc/X11/xorg.conf.d/40-touchscreen.conf` and takes effect the next time
you start X.

### Media cards and USB drives

Drives and cards are mounted at `/media/<label>` (`/media/sda1` when there is
no label). FAT, exFAT and NTFS can be read and written by every user. To turn
automounting off, delete `/etc/udev/rules.d/90-silvermoon-automount.rules`.
Run `umount /media/<name>` (or `sync`) before you pull a drive or card out,
or recent writes may be lost.

The four card slots sit on one internal USB card reader. The reader only
notices a card while it powers up, so `cardslotd` watches the slots'
card-detect lines and power-cycles the reader when a card goes in. The
slots in use are listed in `/run/cardslots`.

### Memory

The Chumby 8 has 128 MB of RAM. The images enable a compressed swap in RAM
(zram, 32 MB). For more room, add a swap file: `mkswapfile 256` makes a
256 MB `/swapfile`, which is enabled at every boot. Settings are in
`/etc/default/swap` (`ZRAM=no` turns zram off).

### Top button

The button is an ordinary input key, `KEY_PROG1` on the `gpio-keys` device.
Watch it with `evtest`, or use it in your own programs through
`/dev/input/by-path/platform-gpio-keys-event`.

### Audio

```sh
speaker-test -c 2 -t wav
alsamixer
```

Plugging in headphones switches from the speaker to the headphones.

### More software: Entware and opkg

[Entware](https://entware.net) has a few thousand ready-built packages for
ARMv5 (`armv5sf-k3.2`), installed with `opkg`. Entware lives in `/opt` with
its own C library, so it does not change the system in `/usr`. With the
network up:

```sh
entware-setup                # installs opkg and the base packages in /opt
. /etc/profile               # or log in again: puts /opt/bin in PATH
opkg update
opkg install <package>       # opkg list | less to see what there is
```

Entware services (scripts in `/opt/etc/init.d`) start at boot.
`entware-setup` also installs Entware's `wget-ssl`: the system's BusyBox
`wget` has no https, and `opkg` downloads with `wget`. `opkg` also takes
other feeds (add `src/gz` lines to `/opt/etc/opkg.conf`), but their
packages must be built for ARMv5 soft-float with glibc. OpenWrt packages do
not fit (other C library, other CPUs).

### Compiling programs on the device

Entware has a native compiler (gcc 8.4, binutils 2.40), so you can build
small programs on the Chumby itself. It is slow: a few hundred lines of C
take seconds, a larger project with `./configure` can take an hour. For
anything big, cross-compile on a PC instead (below).

This is what Debian's `build-essential` gives you, in Entware packages:

| Debian | Entware | Notes |
|---|---|---|
| `gcc`, `g++` | `gcc` | One package, C and C++ (gcc 8.4) |
| `libc6-dev` | none | Headers come as an archive, see below |
| `binutils` | `binutils` | Installed with `gcc` |
| `make` | `make` | GNU make 4.3 |
| `dpkg-dev` | none | Entware has no dpkg. Its tools: |
| ↳ `patch` | `patch` | |
| ↳ `perl` | `perl` | Core only; modules are `perlbase-*` packages |
| ↳ `bzip2`, `xz-utils` | `bzip2`, `xz` | `gzip` and `tar` too, for source archives |
| Debian's essential tools | `bash`, `sed`, `grep`, `gawk`, `findutils`, `diffutils` | The image has BusyBox versions; the GNU ones suit `./configure` better |

Set it up once, after `entware-setup`:

```sh
mkswapfile 512                  # gcc needs more than 128 MB of RAM
opkg update
opkg install gcc make binutils patch perl bzip2 xz gzip tar \
             bash sed grep gawk findutils diffutils
mkdir -p /opt/include           # C library and Entware headers (34 MB download)
wget -O - http://bin.entware.net/armv5sf-k3.2/include/include.tar.gz |
    gunzip -c | tar xf - -C /opt/include
```

For projects that use autotools or pkg-config, add
`opkg install autoconf automake libtool-bin pkg-config`. The BusyBox
versions of `install`, `sort`, `od` and other core commands usually work;
Entware has the GNU ones one by one (`coreutils-install`, `coreutils-sort`…).

Then, in each shell where you build:

```sh
. /opt/bin/gcc_env.sh           # sets CFLAGS and LDFLAGS for Entware
export TMPDIR=/opt/tmp          # /tmp is in RAM
gcc $CFLAGS -o hello hello.c $LDFLAGS
./configure --prefix=/opt && make && make install
```

`gcc_env.sh` matters: it links programs against Entware's C library in
`/opt/lib`, where the libraries they need are found. A program that needs a
library (ncurses, zlib, openssl…) needs the library's Entware package
(`opkg install libncursesw zlib libopenssl`); the headers are already in
`/opt/include`. The image's own libraries in `/usr/lib`, such as X11, ALSA
and libdrm, have no headers on the device, so build against the Entware
versions of those. Run `make` without `-j`: parallel jobs run out of memory.

**Cross-compiling on a PC** is much faster. The Buildroot output directory
has the toolchain the image was built with, and programs built with it use
the image's own libraries in `/usr/lib`:

```sh
output/host/bin/arm-linux-gcc -O2 -o hello hello.c
scp hello root@<address>:
```

To put a program into the image itself, add it as a Buildroot package
(`make menuconfig`, or a package of your own under `package/`).

**Kernel modules** cannot be built on the device: Entware's gcc 8.4 is too
old for this kernel's build options. Build them on the PC with the kernel's
own build tree and toolchain, then copy the `.ko` file over and load it with
`insmod`:

```sh
make -C output/build/linux-6.18.64 ARCH=arm \
     CROSS_COMPILE=$PWD/output/host/bin/arm-linux- M=$PWD/mymodule
```

### VPNs and Tailscale

The kernel has TUN/TAP (`/dev/net/tun`), WireGuard, IPv6, policy routing,
nftables, iptables (`iptables` is iptables-nft) and conntrack marks, which
is what Tailscale, OpenVPN and WireGuard need. The `tun` module loads at
boot (`/etc/modules-load.d/tun.conf`).

Tailscale 1.96.5 can be built into the image, off by default (see
[Optional: Tailscale](#optional-tailscale)). It is a small build
(`package/tailscale-lite`): one binary, `tailscaled` with the `tailscale`
command built in. It keeps MagicDNS, subnet routes (`--accept-routes`), exit
nodes and NAT port mapping, and leaves out Tailscale SSH, Taildrop, serve and
funnel and the web client. It uses about 10 MB of RAM, where Entware's full
1.46 build uses about 14 MB. `tailscaled` does not run until you enable it:

```
/etc/init.d/S50tailscaled enable   # start it now and at every boot
tailscale up                       # prints a login URL
tailscale set --accept-routes      # to use other nodes' subnet routes
```

`/etc/init.d/S50tailscaled disable` stops it and keeps it from starting at
boot. Its state is in `/var/lib/tailscale`.

On an image built without tailscale-lite, or for the full Tailscale with
every feature, use Entware's (`opkg install tailscale`; it starts at boot)
or the static `arm` build from Tailscale's download page. Entware's needs
about 14 MB of RAM: make a swap file first (`mkswapfile 256`). If the image
has tailscale-lite too, disable it first, and note that `/opt/bin/tailscale`
comes first in the PATH.

For a newer Tailscale than either, `tools/tailscale-ipk` builds a current
release (1.106.4 at the time of writing) as an Entware package, cut down
like tailscale-lite (about 7.5 MB of RAM). It installs over Entware's
package and keeps the login. A ready-built one is in the Silvermoon opkg
feed (it needs `wget-ssl`, which `entware-setup` installs):

```sh
echo "src/gz silvermoon https://chumby.github.io/silvermoon-generic/opkg" >> /opt/etc/opkg.conf
opkg update
opkg install tailscale       # or opkg upgrade tailscale, over Entware's
tailscale up
```

To build it yourself, see
[tools/tailscale-ipk/README.md](tools/tailscale-ipk/README.md).

## How it boots

```
PXA168 boot ROM → Marvell OBM (raw, card byte 2048) → U-Boot (+64 KiB)
  → /boot/uImage + /boot/pxa168-chumby8.dtb from partition 2 → Linux
```

- **OBM** is Chumby's first-stage boot loader. The build downloads it from
  Chumby's public [meta-chumby](https://github.com/sutajiokousagi/meta-chumby)
  repository.
- **U-Boot** is [Doug Brown's port](https://github.com/dougg3/u-boot)
  (2021.10, branch `chumby8`), built from source. It sets up the clocks the
  kernel needs and shows `/boot/logo_silvermoon_chumby_normal.bmp`.
- U-Boot reads its settings from `/boot/uboot.env`. That file comes from
  [`board/silvermoon/uboot-env.txt`](board/silvermoon/uboot-env.txt) and
  holds the kernel command line. You can change it on the device with
  `fw_setenv`, or edit the text file and rebuild.

## Repository layout

```
configs/                       defconfigs (x11 ones generated: tools/gen-defconfigs.sh)
board/silvermoon/
  linux/                       kernel config, fragment and patches (see its README)
  rootfs-overlay/              init scripts, udev rules, network setup, tools
  genimage.cfg                 SD card layout
  uboot-env.txt                U-Boot environment
  post-build.sh, post-image.sh
package/
  chumby-obm/                  first-stage boot loader binary
  jwm/, icewm/                 window managers
  silvermoon-x11/              X session: driver, touchscreen, keyboard, WM configs
  tailscale-lite/              Tailscale, small build
tools/
  gen-defconfigs.sh            generates the x11 defconfigs
  tailscale-ipk/               current Tailscale as an Entware package (see its README)
```

## Credits

- **Doug Brown** brought the PXA168 and the Chumby 8 to mainline Linux and
  U-Boot: display, audio, touchscreen, SPI, DMA, pin control, the reboot
  driver, his U-Boot port and the original Chumby 8 Buildroot setup. See his
  [blog series](https://www.downtowndougbrown.com/category/chumby-8-kernel/)
  and [GitHub](https://github.com/dougg3). This project builds on his work.
  The default touchscreen calibration and the card-reader approach also come
  from him.
- Chumby Industries made the hardware. The first-stage boot loader is
  Chumby's binary from meta-chumby.
- Buildroot, Linux, U-Boot, JWM, IceWM, NetSurf and the other packages
  belong to their authors.

## License

GPL-2.0 (see [LICENSE](LICENSE)), like Buildroot. Each package that is built
keeps its own license. `make legal-info` lists them all.
The kernel patches are GPL-2.0, as the kernel is.
