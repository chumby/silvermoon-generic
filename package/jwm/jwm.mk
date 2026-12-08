################################################################################
#
# jwm
#
################################################################################

JWM_VERSION = 2.4.6
JWM_SOURCE = jwm-$(JWM_VERSION).tar.xz
JWM_SITE = https://github.com/joewing/jwm/releases/download/v$(JWM_VERSION)
JWM_LICENSE = MIT
JWM_LICENSE_FILES = LICENSE
JWM_DEPENDENCIES = host-pkgconf xlib_libX11 xlib_libXext xlib_libXft \
	xlib_libXrender xlib_libXpm xlib_libXmu xlib_libXinerama libpng jpeg \
	$(TARGET_NLS_DEPENDENCIES)
JWM_CONF_ENV = PKGCONFIG=$(PKG_CONFIG_HOST_BINARY)
JWM_CONF_OPTS = --x-includes=$(STAGING_DIR)/usr/include \
	--x-libraries=$(STAGING_DIR)/usr/lib \
	--disable-cairo --disable-rsvg --disable-pango --disable-nls \
	--enable-xft --enable-xrender --enable-png --enable-jpeg \
	--enable-xpm --enable-shape --enable-xmu --enable-xinerama

$(eval $(autotools-package))
