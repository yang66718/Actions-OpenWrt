#!/bin/bash
# P3TERX Actions-OpenWrt diy-part1.sh
# 移除video源，彻底消除QT5循环依赖报错

# 删除feeds.conf.default中video的源配置
sed -i '/src-git video/d' feeds.conf.default
# 删除本地已经下载的video目录
rm -rf feeds/video

# 下面是原版标准feeds更新，请勿修改
echo "===== Update feeds ====="
./scripts/feeds update -a
./scripts/feeds install -a

# 如果你之前有添加其他自定义插件、自定义feeds的代码，写在这一行下面
#git clone 你的插件地址
