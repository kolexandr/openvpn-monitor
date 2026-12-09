include $(TOPDIR)/rules.mk

PKG_NAME := openvpn-monitor
PKG_VERSION := 1.0.0
PKG_RELEASE := 1

include $(INCLUDE_DIR)/package.mk

define Package/openvpn-monitor
	SECTION := net
	CATEGORY := Network
	TITLE := OpenVPN server monitoring
	DEPENDS := +lua +libubus-lua +libubox-lua
endef

define Package/openvpn-monitor/description
	Package for OpenVPN client monitoring, managing connection to the servers 
endef

define Build/Compile
endef

define Package/openvpn-monitor/compile
endef

define Package/openvpn-monitor/install
	$(INSTALL_DIR) $(1)/usr/bin
	$(INSTALL_BIN) ./src/main.lua $(1)/usr/bin/openvpn-monitor

	$(INSTALL_DIR) $(1)/usr/lib/lua/openvpn-monitor
	$(INSTALL_DATA) ./src/management.lua $(1)/usr/lib/lua/openvpn-monitor/
	$(INSTALL_DATA) ./src/server_manager.lua $(1)/usr/lib/lua/openvpn-monitor/
	$(INSTALL_DATA) ./src/parser.lua $(1)/usr/lib/lua/openvpn-monitor/
	$(INSTALL_DATA) ./src/ubus_api.lua $(1)/usr/lib/lua/openvpn-monitor/

	$(INSTALL_DIR) $(1)/etc/init.d
	$(INSTALL_BIN) ./files/openvpn-monitor.init $(1)/etc/init.d/openvpn-monitor

	$(INSTALL_DIR) $(1)/etc/config
	$(INSTALL_BIN) ./files/openvpn-monitor.config $(1)/etc/config/openvpn-monitor
endef

$(eval $(call BuildPackage,openvpn-monitor))