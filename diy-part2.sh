#!/bin/bash
#==============================================================
# diy-part2.sh
# OpenWrt 22.03 / WR710N 8M+64M
# 执行环境：GitHub Actions，进入openwrt目录后运行 ../diy-part2.sh
# 仅固件构建阶段配置，不修改bootloader，完全不触碰Breed
#==============================================================
set -euo pipefail

BASE_FILES="package/base-files/files"

# ========== ① 将仓库根目录files文件夹复制进OpenWrt源码files目录 ==========
# OpenWrt编译只会读取 openwrt/files，不是仓库根目录files
if [ -d "../files" ]; then
    mkdir -p files
    cp -a ../files/. files/
    # 补全脚本执行权限，解决Windows上传丢失执行位问题
    for f in \
        files/etc/init.d/autoroute \
        files/etc/uci-defaults/98-firewall-broadcast \
        files/etc/uci-defaults/99-setup-autoroute
    do
        if [ -f "$f" ]; then
            chmod 0755 "$f"
        fi
    done
fi

# ========== ② 写入内核网络参数（sysctl.d，22.03推荐方式） ==========
SYSCTL_DIR="${BASE_FILES}/etc/sysctl.d"
mkdir -p "${SYSCTL_DIR}"
cat > "${SYSCTL_DIR}/99-camera-network.conf" <<'EOF'
net.ipv4.ip_forward = 1
net.ipv4.igmp_max_memberships = 50
net.netfilter.nf_conntrack_max = 2048
EOF

# ========== ③ 网卡硬件卸载关闭服务，解决AR71xx组播丢包 ==========
# 修复ethtool参数错误，做成独立开机服务，替代rc.local（rc.local有exit 0陷阱）
INIT_DIR="${BASE_FILES}/etc/init.d"
mkdir -p "${INIT_DIR}"
cat > "${INIT_DIR}/network-tuning" <<'EOF'
#!/bin/sh /etc/rc.common
START=99
USE_PROCD=0

start() {
    command -v ethtool >/dev/null 2>&1 || return 0
    for iface in eth0 eth1 br-lan; do
        [ -d "/sys/class/net/${iface}" ] || continue
        ethtool -K "${iface}" tx off rx off >/dev/null 2>&1 || true
    done
}
EOF
chmod 0755 "${INIT_DIR}/network-tuning"

# ========== ④ igmpproxy 开机启用（uci-defaults首次开机执行） ==========
# 重点：不在编译服务器执行路由器命令，在路由器第一次开机执行
UCI_DEFAULTS_DIR="${BASE_FILES}/etc/uci-defaults"
mkdir -p "${UCI_DEFAULTS_DIR}"
cat > "${UCI_DEFAULTS_DIR}/99-enable-igmpproxy" <<'EOF'
#!/bin/sh
if [ -x /etc/init.d/igmpproxy ]; then
    /etc/init.d/igmpproxy enable
fi
exit 0
EOF
chmod 0755 "${UCI_DEFAULTS_DIR}/99-enable-igmpproxy"

# ========== ⑤ 写入igmpproxy的WAN/LAN跨网段组播配置 ==========
# 条件判断：只有.config选中igmpproxy，才生成配置文件，避免缺包报错
if grep -q '^CONFIG_PACKAGE_igmpproxy=y' .config; then
    IGMP_CONFIG_DIR="${BASE_FILES}/etc/config"
    mkdir -p "${IGMP_CONFIG_DIR}"
    cat > "${IGMP_CONFIG_DIR}/igmpproxy" <<'EOF'
config igmpproxy
	option quickleave 1

config phyint
	option network wan
	option zone wan
	option direction upstream

config phyint
	option network lan
	option zone lan
	option direction downstream
EOF
fi

exit 0
