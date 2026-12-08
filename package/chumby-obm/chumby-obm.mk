################################################################################
#
# chumby-obm (after Doug Brown's chumby-firmware package)
#
################################################################################

CHUMBY_OBM_VERSION = 53d469865b3fd638be7b11aef9b631a3b677e9da
CHUMBY_OBM_SITE = $(call github,sutajiokousagi,meta-chumby,$(CHUMBY_OBM_VERSION))
CHUMBY_OBM_LICENSE = PROPRIETARY
CHUMBY_OBM_REDISTRIBUTE = YES
CHUMBY_OBM_INSTALL_TARGET = NO
CHUMBY_OBM_INSTALL_IMAGES = YES

define CHUMBY_OBM_INSTALL_IMAGES_CMDS
	$(INSTALL) -D -m 0644 $(@D)/recipes/chumby-blobs/chumby-blobs-silvermoon/obm.bin \
		$(BINARIES_DIR)/chumby-firmware/obm.bin
endef

$(eval $(generic-package))
