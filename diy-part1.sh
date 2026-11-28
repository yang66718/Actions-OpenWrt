#!/bin/bash
# diy-part1.sh
echo "===== 批量禁用QT5所有软件包，解决Kconfig循环依赖 ====="
# 在.config里面把所有qt5base开头的包全部设为不编译
sed -i 's/CONFIG_PACKAGE_qt5base.*/CONFIG_PACKAGE_qt5base=n/' .config

echo "===== Update feeds ====="
./scripts/feeds update -a
./scripts/feeds install -a
