# Tailscale ipk for Entware on Silvermoon

Builds a current Tailscale release as an Entware package (`tailscale`,
architecture `armv5-3.2`), as a newer alternative to Entware's own
tailscale 1.46.1 and to the image's optional `tailscale-lite` (which is held
at 1.96.5 by Buildroot 2026.02's Go).

The package is one static binary, `/opt/bin/tailscaled`, with the CLI built
in (`/opt/bin/tailscale` is a symlink), cut down to the features in
[`features`](features): about 18 MB instead of 38 MB. It uses the same files
as Entware's package (`/opt/etc/init.d/S06tailscaled`, state in
`/opt/var/tailscaled.state`), so it upgrades Entware's in place and keeps
the login. It needs a kernel with TUN, nftables and conntrack marks, as the
Silvermoon images have.

## Build

    ./build.sh 1.106.4 feed/     # fetch v1.106.4, build, write the .ipk
    ./index.sh feed/             # write Packages and Packages.gz

`build.sh` uses the Go that the release pins (`tool/go`, downloaded on first
use) and needs git, curl and GNU tar. The source and build files go in
`~/.cache/silvermoon-tailscale` (set `WORKDIR` to change that). Builds are
reproducible: the same version gives the same .ipk. `RELEASE=2 ./build.sh ...`
makes `-2` of the same version.

Before publishing a new Tailscale version, check `features` against it (the
list of undeclared dependencies there was found by testing) and try it on a
unit: `tailscale up`, MagicDNS, subnet routes, ping both ways.

## Use on the device

The ready-built package is in the Silvermoon feed,
`https://chumby.github.io/silvermoon-generic/opkg` (GitHub Pages, from the
`gh-pages` branch). For your own build, put the feed directory on a web
server instead. On the device, with Entware installed (`entware-setup`; an
https feed needs its `wget-ssl`, which `entware-setup` installs):

    echo "src/gz silvermoon https://chumby.github.io/silvermoon-generic/opkg" >> /opt/etc/opkg.conf
    opkg update
    opkg install tailscale      # or: opkg upgrade tailscale
    tailscale up

Installing starts tailscaled, and it starts at boot. To keep it from
starting, set `ENABLED=no` in `/opt/etc/init.d/S06tailscaled` (upgrades keep
that edit). `opkg remove tailscale` stops it and takes down its interface,
routes and DNS settings.
