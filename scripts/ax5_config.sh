#!/bin/bash
#
# Generate a .config for the Xiaomi Redmi AX5 (Qualcomm IPQ6018) on the
# LiBwrt / OpenWrt-NSS fork, including the standard package set.
#
set -e
TOPDIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$TOPDIR"

# ---------------------------------------------------------------------------
# 1. Target / subtarget / device
# ---------------------------------------------------------------------------
cat > .config <<'CFG'
CONFIG_TARGET_qualcommax=y
CONFIG_TARGET_qualcommax_ipq60xx=y
CONFIG_TARGET_qualcommax_ipq60xx_DEVICE_redmi_ax5=y
CFG

# ---------------------------------------------------------------------------
# 2. Standard package set
# ---------------------------------------------------------------------------
#   -- base system ------------------------------------------------------
cat >> .config <<'CFG'
CONFIG_PACKAGE_busybox=y
CONFIG_PACKAGE_base-files=y
CONFIG_PACKAGE_bash=y
CONFIG_PACKAGE_busybox_awk=y
CONFIG_PACKAGE_coreutils=y
CONFIG_PACKAGE_curl=y
CONFIG_PACKAGE_dnsmasq-full=y
CONFIG_PACKAGE_ethtool=y
CONFIG_PACKAGE_ip-full=y
CONFIG_PACKAGE_jq=y
CONFIG_PACKAGE_libjson-c=y
CONFIG_PACKAGE_libubox=y
CONFIG_PACKAGE_opkg=y
CONFIG_PACKAGE_owut=y
CONFIG_PACKAGE_resolveip=y
CONFIG_PACKAGE_swconfig=y
CONFIG_PACKAGE_sysupgrade=y
CONFIG_PACKAGE_tc-full=y
CONFIG_PACKAGE_unzip=y
CONFIG_PACKAGE_usbutils=y
CONFIG_PACKAGE_wget-ssl=y
CFG

#   -- storage / filesystems --------------------------------------------
cat >> .config <<'CFG'
CONFIG_PACKAGE_block-mount=y
CONFIG_PACKAGE_e2fsprogs=y
CONFIG_PACKAGE_f2fs-tools=y
CONFIG_PACKAGE_kmod-fs-ext4=y
CONFIG_PACKAGE_kmod-fs-f2fs=y
CONFIG_PACKAGE_kmod-fs-ntfs3=y
CONFIG_PACKAGE_kmod-usb-core=y
CONFIG_PACKAGE_kmod-usb-storage=y
CONFIG_PACKAGE_lsblk=y
CONFIG_PACKAGE_ntfs-3g=y
CONFIG_PACKAGE_parted=y
CFG

#   -- LuCI web interface (standard set) --------------------------------
#   NOTE: in modern LuCI (openwrt-25.12) the old luci-app-network /
#   luci-app-system / luci-app-wireless are gone, and luci-app-opkg was
#   dropped together with opkg (the fork now ships apk as package manager):
#   - network / wireless  -> luci-mod-network, luci-mod-status, luci-mod-rpc
#   - system / admin      -> luci-mod-system, luci-mod-admin-full
#   - package management  -> luci-app-package-manager (apk backend)
cat >> .config <<'CFG'
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-app-firewall=y
CONFIG_PACKAGE_luci-app-package-manager=y
CONFIG_PACKAGE_luci-mod-admin-full=y
CONFIG_PACKAGE_luci-mod-dashboard=y
CONFIG_PACKAGE_luci-mod-network=y
CONFIG_PACKAGE_luci-mod-rpc=y
CONFIG_PACKAGE_luci-mod-status=y
CONFIG_PACKAGE_luci-mod-system=y
CONFIG_PACKAGE_luci-proto-ipv6=y
CONFIG_PACKAGE_luci-app-attendedsysupgrade=y
CONFIG_PACKAGE_luci-app-cpufreq=y
CONFIG_PACKAGE_luci-app-ddns=y
CONFIG_PACKAGE_luci-app-mwan3=y
CONFIG_PACKAGE_luci-app-samba4=y
CONFIG_PACKAGE_luci-app-statistics=y
CONFIG_PACKAGE_luci-app-ttyd=y
CONFIG_PACKAGE_luci-app-upnp=y
CFG

#   -- network services --------------------------------------------------
cat >> .config <<'CFG'
CONFIG_PACKAGE_ddns-scripts=y
CONFIG_PACKAGE_dnsmasq=y
CONFIG_PACKAGE_htop=y
CONFIG_PACKAGE_iwinfo=y
CONFIG_PACKAGE_kmod-ath11k=y
CONFIG_PACKAGE_kmod-ath11k-ahb=y
CONFIG_PACKAGE_kmod-ath11k-pci=y
CONFIG_PACKAGE_kmod-qca-nss-drv=y
CONFIG_PACKAGE_kmod-qca-nss-ecm=y
CONFIG_PACKAGE_mwan3=y
CONFIG_PACKAGE_nftables-json=y
CONFIG_PACKAGE_luci-app-mwan3=y
CONFIG_PACKAGE_sqm-scripts=y
CONFIG_PACKAGE_sqm-scripts-nss=y
CONFIG_PACKAGE_wpad-openssl=y
CONFIG_PACKAGE_odhcpd-ipv6only=y
CFG

#   -- AmneziaWG VPN (feed: Slava-Shchipunov/awg-openwrt) ----------------
#   NOTE: luci-i18n-amneziawg-ru is only built when LUCI_LANG_ru is enabled
#   (the fork defaults to zh_Hans, so the Russian translation is added
#    additionally here - both languages end up in the image).
cat >> .config <<'CFG'
CONFIG_PACKAGE_amneziawg-tools=y
CONFIG_PACKAGE_kmod-amneziawg=y
CONFIG_PACKAGE_luci-proto-amneziawg=y
CONFIG_LUCI_LANG_ru=y
CONFIG_PACKAGE_luci-i18n-amneziawg-ru=y
CFG

#   -- NSS firmware for IPQ6018 -----------------------------------------
cat >> .config <<'CFG'
CONFIG_NSS_FIRMWARE_VERSION_12_5=y
CFG

echo "Configuration written to .config"
