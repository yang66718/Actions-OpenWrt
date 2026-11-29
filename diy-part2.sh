#!/bin/bash
# WR710N 跨网段ONVIF组播优化
# OpenWrt 22.03 适用
# 功能：开启IP转发、IGMP组播，关闭网卡offload防AR71xx丢包，保障Luci正常
# 新增：igmp-proxy开机自启

# 开启IP转发（跨网段必备）
echo "net.ipv4.ip_forward = 1" >> package/base-files/files/etc/sysctl.conf
# 增大IGMP组播成员上限，适配多摄像头
echo "net.ipv4.igmp_max_memberships = 50" >> package/base-files/files/etc/sysctl.conf
# 增大连接跟踪表，多路视频流
echo "net.netfilter.nf_conntrack_max=2048" >> package/base-files/files/etc/sysctl.conf

# AR71xx老芯片：关闭网卡硬件卸载，解决组播丢包、ONVIF搜不到设备
echo "ethtool -K eth0 txoff off rxoff off" >> package/base-files/files/etc/rc.local

# ==========新增：igmp-proxy 设置开机自启动==========
# 启用igmp-proxy服务，22.03标准写法
sed -i '/enabled/d' package/base-files/files/etc/config/igmp-proxy
cat >> package/base-files/files/etc/config/igmp-proxy <<EOF
config igmp-proxy
        option enabled '1'
EOF
# 加入开机自启
/etc/init.d/igmp-proxy enable

# 不删除Luci、不修改bootloader，Breed完全不受影响
