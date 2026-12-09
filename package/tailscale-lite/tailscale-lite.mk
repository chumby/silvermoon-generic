################################################################################
#
# tailscale-lite: Tailscale cut down for a 128 MB device
#
################################################################################

# 1.96.5 is the newest release that builds with Buildroot 2026.02's Go
# (1.26.3); later ones need Go 1.26.4 or newer.
TAILSCALE_LITE_VERSION = 1.96.5
TAILSCALE_LITE_SITE = $(call github,tailscale,tailscale,v$(TAILSCALE_LITE_VERSION))
TAILSCALE_LITE_LICENSE = BSD-3-Clause
TAILSCALE_LITE_LICENSE_FILES = LICENSE
TAILSCALE_LITE_GOMOD = tailscale.com
TAILSCALE_LITE_CPE_ID_VENDOR = tailscale
TAILSCALE_LITE_CPE_ID_PRODUCT = tailscale
TAILSCALE_LITE_DEPENDENCIES = ca-certificates

# Vendor through the Go module proxy: some modules in tailscale's go.mod
# (github.com/kenshaw/evdev) are gone from GitHub. go.sum still checks them.
# (GO_ENV comes after the infrastructure's GOPROXY=direct; the build itself
# uses the vendor directory and fetches nothing.)
TAILSCALE_LITE_GO_ENV = GOPROXY=https://proxy.golang.org,direct

# One binary, tailscaled with the CLI built in (tailscale is a symlink).
TAILSCALE_LITE_BUILD_TARGETS = cmd/tailscaled
TAILSCALE_LITE_LDFLAGS = -s -w \
	-X tailscale.com/version.longStamp=$(TAILSCALE_LITE_VERSION) \
	-X tailscale.com/version.shortStamp=$(TAILSCALE_LITE_VERSION)

# Features kept: cli osrouter dns useroutes useexitnode portmapper health
# lazywg unixsocketidentity netstack clientmetrics. Everything else is left
# out. The list is the output of, in the tailscale source:
#   go run ./cmd/featuretags --min --add <the features above, comma-separated>
# Dependencies featuretags does not know about (1.96.5):
#   dns needs netstack: 100.100.100.100 (MagicDNS, and all DNS once tailscale
#     owns resolv.conf) is answered inside netstack, even with a TUN device
#   netstack needs clientmetrics (it does not compile without it)
#   unixsocketidentity: without it the CLI is refused everything
TAILSCALE_LITE_TAGS = \
	ts_include_cli \
	ts_omit_ace \
	ts_omit_acme \
	ts_omit_advertiseexitnode \
	ts_omit_advertiseroutes \
	ts_omit_appconnectors \
	ts_omit_aws \
	ts_omit_bakedroots \
	ts_omit_bird \
	ts_omit_c2n \
	ts_omit_cachenetmap \
	ts_omit_captiveportal \
	ts_omit_capture \
	ts_omit_cliconndiag \
	ts_omit_clientupdate \
	ts_omit_cloud \
	ts_omit_colorable \
	ts_omit_completion \
	ts_omit_completion_scripts \
	ts_omit_conn25 \
	ts_omit_dbus \
	ts_omit_debug \
	ts_omit_debugeventbus \
	ts_omit_debugportmapper \
	ts_omit_desktop_sessions \
	ts_omit_doctor \
	ts_omit_drive \
	ts_omit_gro \
	ts_omit_hujsonconf \
	ts_omit_identityfederation \
	ts_omit_iptables \
	ts_omit_kube \
	ts_omit_linkspeed \
	ts_omit_linuxdnsfight \
	ts_omit_listenrawdisco \
	ts_omit_logtail \
	ts_omit_netlog \
	ts_omit_networkmanager \
	ts_omit_oauthkey \
	ts_omit_outboundproxy \
	ts_omit_peerapiserver \
	ts_omit_portlist \
	ts_omit_posture \
	ts_omit_qrcodes \
	ts_omit_relayserver \
	ts_omit_resolved \
	ts_omit_sdnotify \
	ts_omit_serve \
	ts_omit_ssh \
	ts_omit_synology \
	ts_omit_syspolicy \
	ts_omit_systray \
	ts_omit_taildrop \
	ts_omit_tailnetlock \
	ts_omit_tap \
	ts_omit_tpm \
	ts_omit_useproxy \
	ts_omit_usermetrics \
	ts_omit_wakeonlan \
	ts_omit_webbrowser \
	ts_omit_webclient

define TAILSCALE_LITE_INSTALL_FILES
	ln -sf tailscaled $(TARGET_DIR)/usr/bin/tailscale
	$(INSTALL) -D -m 0755 $(TAILSCALE_LITE_PKGDIR)/S50tailscaled \
		$(TARGET_DIR)/etc/init.d/S50tailscaled
	$(INSTALL) -d $(TARGET_DIR)/etc/default
	echo "TAILSCALED_AUTOSTART=$(if $(BR2_PACKAGE_TAILSCALE_LITE_AUTOSTART),yes,no)" \
		> $(TARGET_DIR)/etc/default/tailscaled
endef
TAILSCALE_LITE_POST_INSTALL_TARGET_HOOKS += TAILSCALE_LITE_INSTALL_FILES

define TAILSCALE_LITE_LINUX_CONFIG_FIXUPS
	$(call KCONFIG_ENABLE_OPT,CONFIG_TUN)
	$(call KCONFIG_ENABLE_OPT,CONFIG_IPV6)
	$(call KCONFIG_ENABLE_OPT,CONFIG_IP_MULTIPLE_TABLES)
	$(call KCONFIG_ENABLE_OPT,CONFIG_IPV6_MULTIPLE_TABLES)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NETFILTER)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NETFILTER_NETLINK)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_CONNTRACK)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_CONNTRACK_MARK)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_NAT)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_TABLES)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_TABLES_INET)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_TABLES_IPV4)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NF_TABLES_IPV6)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NFT_CT)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NFT_MASQ)
	$(call KCONFIG_ENABLE_OPT,CONFIG_NFT_NAT)
endef

$(eval $(golang-package))
