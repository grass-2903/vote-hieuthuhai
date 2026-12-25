#!/usr/bin/env bash
# Lấy bảng xếp hạng công khai và tạo thư mục web để đăng.
# Dùng: tao-du-lieu.sh <thư mục ra> [địa chỉ trang đang chạy, để so hạng với lần trước]
set -euo pipefail
goc="$(cd "$(dirname "$0")" && pwd)"
ra="$1"
trang="${2:-}"
api='https://eventista-platform-api.1vote.vn/v2/tenants/RvVu2F/events'
# mã hạng mục : mã đề cử của HIEUTHUHAI
muc='EVENT_4A60G:64e8 EVENT_bGiw3:jTCf EVENT_Mhs1E:7sZM EVENT_quilX:brzD'

mkdir -p "$ra"
cp "$goc/index.html" "$ra/index.html"

noi=''
for m in $muc; do
  ev="${m%%:*}"; id="${m##*:}"
  j="$(curl -fsS --retry 3 --retry-delay 5 -m 30 "$api/$ev/vote-trends")"
  # Dữ liệu lạ thì dừng, trang cũ vẫn giữ nguyên
  [[ "$j" == '{"errorCode":0,'* && "$j" == *"\"candidateId\":\"$id\""* ]] || { echo "Dữ liệu $ev không hợp lệ" >&2; exit 1; }
  noi="$noi${noi:+,}\"$ev\":$j"
done
printf 'window.DATA={"luc":%s,"muc":{%s}};\n' "$(date +%s)" "$noi" > "$ra/data.js"

# Bản đang đăng trở thành "lần trước"
echo 'window.PREV=null;' > "$ra/prev.js"
if [[ -n "$trang" ]]; then
  cu="$(curl -fsS -m 30 "${trang%/}/data.js?t=$(date +%s)" 2>/dev/null || true)"
  if [[ "$cu" == 'window.DATA={'*'};' ]]; then
    printf 'window.PREV=%s\n' "${cu#window.DATA=}" > "$ra/prev.js"
  fi
fi
echo "Đã tạo trang trong $ra"
