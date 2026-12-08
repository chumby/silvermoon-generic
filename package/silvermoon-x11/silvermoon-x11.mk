################################################################################
#
# silvermoon-x11: X session files for the Chumby 8
#
################################################################################

SILVERMOON_X11_VERSION = 1.0
SILVERMOON_X11_SITE = $(BR2_EXTERNAL_SILVERMOON_PATH)/package/silvermoon-x11/files
SILVERMOON_X11_SITE_METHOD = local
SILVERMOON_X11_LICENSE = GPL-2.0
SILVERMOON_X11_DEPENDENCIES = xserver_xorg-server xapp_xinit

define SILVERMOON_X11_INSTALL_TARGET_CMDS
	# Buildroot's Xorg package starts a bare server at boot (S40xorg): the
	# console stays the default here, X comes from startx or S95xsession
	rm -f $(TARGET_DIR)/etc/init.d/S40xorg
	$(INSTALL) -D -m 0644 $(@D)/10-modesetting.conf \
		$(TARGET_DIR)/etc/X11/xorg.conf.d/10-modesetting.conf
	$(INSTALL) -D -m 0644 $(@D)/40-touchscreen.conf \
		$(TARGET_DIR)/etc/X11/xorg.conf.d/40-touchscreen.conf
	$(INSTALL) -D -m 0755 $(@D)/xinitrc $(TARGET_DIR)/etc/X11/xinit/xinitrc
	$(INSTALL) -D -m 0755 $(@D)/ts-calibrate-x $(TARGET_DIR)/usr/bin/ts-calibrate-x
	$(INSTALL) -D -m 0755 $(@D)/osk $(TARGET_DIR)/usr/bin/osk
	$(INSTALL) -D -m 0644 $(@D)/ts.sh $(TARGET_DIR)/etc/profile.d/tslib.sh
	$(INSTALL) -D -m 0755 $(@D)/S95xsession $(TARGET_DIR)/etc/init.d/S95xsession
	$(INSTALL) -d $(TARGET_DIR)/etc/default
	echo "XSESSION_AUTOSTART=$(if $(BR2_PACKAGE_SILVERMOON_X11_AUTOSTART),yes,no)" \
		> $(TARGET_DIR)/etc/default/xsession
	$(INSTALL) -D -m 0644 $(@D)/system.jwmrc $(TARGET_DIR)/etc/system.jwmrc
	$(INSTALL) -d $(TARGET_DIR)/etc/icewm
	$(INSTALL) -m 0644 $(@D)/icewm/* $(TARGET_DIR)/etc/icewm/
	$(if $(BR2_PACKAGE_NETSURF),$(INSTALL) -D -m 0755 $(@D)/netsurf $(TARGET_DIR)/usr/bin/netsurf)
endef

# Install after the window managers so that our system.jwmrc wins
SILVERMOON_X11_DEPENDENCIES += $(if $(BR2_PACKAGE_JWM),jwm) $(if $(BR2_PACKAGE_ICEWM),icewm) $(if $(BR2_PACKAGE_NETSURF),netsurf)

$(eval $(generic-package))
