
#!/bin/bash
# diy-part1.sh
# 拦截video feed，阻止QT5加载，其余全部保留原有逻辑
# 1. 直接注释掉feeds.conf.default里的video行
sed -i 's/^src-git video/#src-git video/g' feeds.conf.default
# 2. 删除残留video目录
rm -rf feeds/video

# 原版feeds更新，不动
echo "===== Update feeds ====="
./scripts/feeds update -a
./scripts/feeds install -a
