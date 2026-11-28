#!/bin/bash
# DIY-PART1 编译前脚本
# 【改动】新增：删除video feed，修复QT5循环依赖
rm -rf feeds/video

# 下面是P3TERX原版默认内容，保留不动
echo "开始更新 feeds"
./scripts/feeds update -a
./scripts/feeds install -a

# ========== 如果你之前在这里有自定义添加软件包、自定义feeds代码，保留放在下面 ==========
# 例如：
# git clone xxx 自定义插件 这类代码保留在这里
