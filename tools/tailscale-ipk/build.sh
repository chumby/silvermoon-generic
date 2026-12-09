#!/bin/sh
# build.sh <version> [outdir]: build a Tailscale ipk for Entware on Silvermoon
# (ARMv5 soft-float, Entware arch armv5-3.2), e.g.  build.sh 1.106.4
#
# Fetches the tailscale source at tag v<version> into $WORKDIR (default
# ~/.cache/silvermoon-tailscale), builds one static binary (tailscaled with
# the CLI built in) with the Go that release pins (tool/go) and only the
# features in ./features, and writes tailscale_<version>-<release>_armv5-3.2.ipk
# to outdir (default ./out). Then run index.sh on that directory.
#
# Environment: RELEASE (package release, default 1), WORKDIR.
set -eu

V=${1:-}
[ -n "$V" ] || { echo "usage: build.sh <version> [outdir]" >&2; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=$(mkdir -p "${2:-$HERE/out}" && cd "${2:-$HERE/out}" && pwd)
REL=${RELEASE:-1}
WORKDIR=${WORKDIR:-$HOME/.cache/silvermoon-tailscale}
ARCH=armv5-3.2
SRC=$WORKDIR/tailscale-$V

mkdir -p "$WORKDIR"
if [ ! -d "$SRC" ]; then
	git clone -q --depth 1 --branch "v$V" \
		https://github.com/tailscale/tailscale.git "$SRC"
fi
cd "$SRC"

# The features to keep, comma-separated, and the ts_omit_ tags for the rest.
FEATURES=$(sed 's/#.*//' "$HERE/features" | tr -s ' \t\n' '\n' | grep . | paste -sd, -)
TAGS=$(./tool/go run ./cmd/featuretags --min --add "$FEATURES")
case "$TAGS" in ts_include_cli,*|*,ts_include_cli,*|*,ts_include_cli) ;;
	*) echo "featuretags gave no ts_include_cli: $TAGS" >&2; exit 1 ;;
esac

STAGE=$WORKDIR/stage-$V
rm -rf "$STAGE"
mkdir -p "$STAGE/data/opt/bin" "$STAGE/data/opt/etc/init.d" "$STAGE/control"

GOOS=linux GOARCH=arm GOARM=5 CGO_ENABLED=0 ./tool/go build -trimpath \
	-tags "$TAGS" \
	-ldflags "-s -w -X tailscale.com/version.longStamp=$V -X tailscale.com/version.shortStamp=$V" \
	-o "$STAGE/data/opt/bin/tailscaled" ./cmd/tailscaled
ln -s tailscaled "$STAGE/data/opt/bin/tailscale"
install -m 0755 "$HERE/S06tailscaled" "$STAGE/data/opt/etc/init.d/S06tailscaled"

SIZE=$(du -sb "$STAGE/data" | cut -f1)
cat > "$STAGE/control/control" <<EOF
Package: tailscale
Version: $V-$REL
Source: https://github.com/tailscale/tailscale
SourceName: tailscale
Section: net
Maintainer: Silvermoon
Architecture: $ARCH
Installed-Size: $SIZE
Description:  Tailscale VPN (tailscaled with the tailscale CLI built in), a
 small static build for Silvermoon (Chumby 8). Needs a kernel with TUN,
 nftables and conntrack marks, as the Silvermoon images have.
EOF
echo /opt/etc/init.d/S06tailscaled > "$STAGE/control/conffiles"

cat > "$STAGE/control/postinst" <<'EOF'
#!/bin/sh
# Start tailscaled now (restart it after an upgrade) unless ENABLED=no.
[ -n "$IPKG_INSTROOT" ] && exit 0
# An edited S06tailscaled is kept on upgrade and the new one is put beside
# it as S06tailscaled-opkg; rc.unslung would run both. Keep the user's.
if [ -e /opt/etc/init.d/S06tailscaled-opkg ]; then
	rm -f /opt/etc/init.d/S06tailscaled-opkg
	echo "Kept your /opt/etc/init.d/S06tailscaled"
fi
/opt/etc/init.d/S06tailscaled restart >/dev/null 2>&1
if [ ! -s /opt/var/tailscaled.state ]; then
	echo "Tailscale installed. Log in with: tailscale up"
fi
exit 0
EOF
cat > "$STAGE/control/prerm" <<'EOF'
#!/bin/sh
# Stop tailscaled and take down its interface, routes and firewall rules.
[ -n "$IPKG_INSTROOT" ] && exit 0
/opt/etc/init.d/S06tailscaled stop >/dev/null 2>&1
/opt/bin/tailscaled --cleanup >/dev/null 2>&1
exit 0
EOF
chmod 0755 "$STAGE/control/postinst" "$STAGE/control/prerm"
echo 2.0 > "$STAGE/debian-binary"

# Reproducible archives: fixed owner, times from the release commit.
T=$(git log -1 --format=%ct)
TAR="tar --format=gnu --owner=0 --group=0 --numeric-owner --mode=go-w --sort=name --mtime=@$T"
( cd "$STAGE/data" && $TAR -cf - . | gzip -n9 > "$STAGE/data.tar.gz" )
( cd "$STAGE/control" && $TAR -cf - . | gzip -n9 > "$STAGE/control.tar.gz" )
IPK=tailscale_$V-${REL}_$ARCH.ipk
( cd "$STAGE" && $TAR -cf - ./debian-binary ./data.tar.gz ./control.tar.gz \
	| gzip -n9 > "$OUT/$IPK" )

echo "$OUT/$IPK"
ls -l "$OUT/$IPK"
