################################################################################
#
# icewm
#
################################################################################

ICEWM_VERSION = 4.2.0
ICEWM_SOURCE = icewm-$(ICEWM_VERSION).tar.lz
ICEWM_SITE = https://github.com/ice-wm/icewm/releases/download/$(ICEWM_VERSION)
ICEWM_LICENSE = LGPL-2.0
ICEWM_LICENSE_FILES = COPYING
ICEWM_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXext xlib_libXft \
	xlib_libXrender xlib_libXcomposite xlib_libXcursor xlib_libXdamage \
	xlib_libXfixes xlib_libXrandr xlib_libXinerama xlib_libXpm \
	xlib_libXres fontconfig imlib2
ICEWM_CONF_OPTS = \
	-DCONFIG_IMLIB2=ON -DCONFIG_LIBPNG=OFF -DCONFIG_LIBJPEG=OFF \
	-DCONFIG_XPM=ON -DCONFIG_GDK_PIXBUF_XLIB=OFF -DCONFIG_LIBRSVG=OFF \
	-DCONFIG_FRIBIDI=OFF -DENABLE_NLS=OFF -DCONFIG_I18N=ON \
	-DCONFIG_FDO_MENUS=OFF -DENABLE_LTO=OFF -DSKIP_TRANSLATIONS=ON \
	-DMARKDOWN=/bin/true -DCFGDIR=/etc/icewm \
	-DXTERMCMD=xterm



# Imlib2's PNG loader reads PNG chunk headers in place, from unaligned
# addresses. Without --enable-packing its structs are not packed, and on
# the ARMv5 core those reads return garbage: icewm crashed on its first PNG.
IMLIB2_CONF_OPTS += --enable-packing

$(eval $(cmake-package))
