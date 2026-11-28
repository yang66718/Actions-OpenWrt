#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.100.1/g' package/base-files/files/bin/config_generate

# 设置自定义脚本执行权限（使用仓库根目录变量，修复找不到文件问题）
chmod +x $GITHUB_WORKSPACE/files/etc/rc.local
chmod +x $GITHUB_WORKSPACE/files/etc/firewall.user
chmod +x $GITHUB_WORKSPACE/files/etc/init.d/cam_autort
