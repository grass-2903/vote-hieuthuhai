#!/usr/bin/env bash
# In ra số giây cần chờ trước khi lấy số vote, hoặc "bo-qua" nếu giờ này đã cập nhật.
# Dùng: cho-gio.sh <giờ hiện tại, epoch> <lần cập nhật gần nhất, epoch> <loại sự kiện>
# Giờ Việt Nam lệch chẵn giờ so với UTC nên đầu giờ trùng nhau.
set -euo pipefail
nay="$1"; cu="${2:-0}"; loai="${3:-schedule}"
if [[ "$loai" != schedule ]]; then echo 0; exit; fi         # bấm tay hoặc đăng bản mới: chạy ngay
dau_gio=$(( nay - nay % 3600 ))
con=$(( dau_gio + 3600 - nay ))
if (( cu < dau_gio )); then echo 0                          # giờ này chưa có số: lấy ngay
elif (( con <= 1800 )); then echo $(( con + 2 ))            # sắp tới giờ: chờ đúng đầu giờ
else echo bo-qua; fi
