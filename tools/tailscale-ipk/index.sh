#!/bin/sh
# index.sh <feeddir>: write Packages and Packages.gz for the .ipk files in
# feeddir, so opkg can use it as a feed:
#   echo "src/gz silvermoon <URL of feeddir>" >> /opt/etc/opkg.conf
set -eu

D=${1:-}
[ -n "$D" ] && [ -d "$D" ] || { echo "usage: index.sh <feeddir>" >&2; exit 1; }
cd "$D"

: > Packages
for ipk in *.ipk; do
	[ -e "$ipk" ] || continue
	# the control file, without a blank line at the end
	tar xzOf "$ipk" ./control.tar.gz | tar xzOf - ./control | sed '/^$/d' > Packages.tmp
	# the fields opkg needs to fetch and check the package, after Installed-Size
	awk -v f="$ipk" -v s="$(stat -c %s "$ipk")" \
		-v h="$(sha256sum "$ipk" | cut -d' ' -f1)" '
		{ print }
		/^Installed-Size:/ { print "Filename: " f; print "Size: " s; print "SHA256sum: " h }
	' Packages.tmp >> Packages
	echo >> Packages
done
rm -f Packages.tmp
gzip -n9c Packages > Packages.gz
echo "$(grep -c '^Package:' Packages) package(s) in $(pwd)/Packages"
