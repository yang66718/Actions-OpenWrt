#!/bin/bash
echo "===== Update feeds ====="
./scripts/feeds update -a
./scripts/feeds install -a
