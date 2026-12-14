#!/usr/bin/env bash
# Kiểm HÌNH THỨC của User Story (docs/stories/) và TDD (docs/tdd/). Nội dung do người duyệt kiểm.
#   bash scripts/check-docs.sh [thư mục docs]    mặc định: be_rallyhubv2/be_rallyhubv2.api/docs
# Có lỗi thì in ra và thoát 1. Quy ước: be_rallyhubv2/be_rallyhubv2.api/docs/templates/README.md
# awk chỉ dùng cú pháp POSIX (CI Ubuntu có thể là mawk): không dùng {n,m}, gensub, match(,,arr).
set -uo pipefail
shopt -s nullglob

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DOCS="${1:-$ROOT/be_rallyhubv2/be_rallyhubv2.api/docs}"
CLUSTERS='IDENTITY|FACILITY|BOOKING|CAMPAIGN|PAYMENT|FEEDBACK|REPORT|FAVORITE|PLATFORM'
STATUSES='draft|in-review|approved|superseded'
US_RE="^US-($CLUSTERS)-[0-9]{3}\$"
TDD_RE="^TDD-($CLUSTERS)-[0-9]{3}\$"
STATUS_RE="^($STATUSES)\$"

[ -d "$DOCS" ] || { echo "Không thấy thư mục $DOCS"; exit 1; }

errors=0
fail() { echo "LỖI  $1: $2"; errors=$((errors + 1)); }

# Nội dung file đã bỏ \r và chú thích <!-- --> (chú thích trong template có chữ mẫu như [Cần xác nhận]).
body() {
  awk '{ sub(/\r$/, ""); line = $0; out = ""
         while (1) {
           if (inc) { j = index(line, "-->"); if (!j) break; line = substr(line, j + 3); inc = 0 }
           else     { j = index(line, "<!--"); if (!j) { out = out line; break }
                      out = out substr(line, 1, j - 1); line = substr(line, j + 4); inc = 1 }
         }
         print out }' "$1"
}

has_front_matter() {
  [ "$(head -n 1 "$1" | tr -d '\r')" = "---" ] && awk 'NR > 1 && /^---\r?$/ { found = 1; exit } END { exit !found }' "$1"
}

# meta <file> <khóa>: giá trị trong front matter, bỏ phần "  # chú thích".
meta() {
  awk -v k="$2" 'NR == 1 { next } /^---\r?$/ { exit }
    { i = index($0, ":")
      if (i && substr($0, 1, i - 1) == k) {
        v = substr($0, i + 1); sub(/\r$/, "", v); sub(/[ \t]#.*/, "", v); gsub(/^[ \t]+|[ \t]+$/, "", v)
        print v; exit } }' "$1"
}

# Đọc stdin, in các dòng của mục "## ..." khớp mẫu $1, tới heading "## " kế tiếp. Heading trong code fence không tính.
section() { awk -v re="$1" '/^```/ { f = !f } !f && /^## / { on = ($0 ~ re) } on'; }

# Đọc stdin, đếm dòng dữ liệu của bảng: bỏ dòng tiêu đề, dòng | --- |, dòng toàn ô rỗng.
data_rows() {
  awk '/^\|/ { if ($0 ~ /^[|: -]+$/) next
               t = $0; gsub(/[| \t]/, "", t); if (t == "") next
               if (!h) { h = 1; next }
               n++ }
       END { print n + 0 }'
}

us_files=("$DOCS"/stories/*.md)
tdd_files=("$DOCS"/tdd/*.md)

# ---------- User Story ----------
for f in "${us_files[@]}"; do
  name=$(basename "$f" .md)
  if ! has_front_matter "$f"; then fail "$name" "thiếu front matter (khối --- ở đầu file)"; continue; fi
  id=$(meta "$f" id); status=$(meta "$f" status); cluster=$(meta "$f" cluster)

  [[ $id =~ $US_RE ]] || fail "$name" "id '$id' sai dạng US-<CỤM>-<NNN> (CỤM thuộc: $CLUSTERS)"
  [[ $name == "$id"-* ]] || fail "$name" "tên file phải bắt đầu bằng '$id-'"
  [ "$cluster" = "$(echo "$id" | cut -d- -f2)" ] || fail "$name" "cluster '$cluster' không khớp id '$id'"
  [[ $status =~ $STATUS_RE ]] || fail "$name" "status '$status' không thuộc: $STATUSES"

  if [ "$status" = approved ]; then
    open=$(body "$f" | section '^## .*Cần chốt' | data_rows)
    [ "$open" -eq 0 ] || fail "$name" "approved nhưng mục Cần chốt còn $open câu hỏi"
  fi
done

# ---------- TDD ----------
for f in "${tdd_files[@]}"; do
  name=$(basename "$f" .md)
  if ! has_front_matter "$f"; then fail "$name" "thiếu front matter (khối --- ở đầu file)"; continue; fi
  id=$(meta "$f" id); status=$(meta "$f" status); story=$(meta "$f" story)

  [[ $id =~ $TDD_RE ]] || fail "$name" "id '$id' sai dạng TDD-<CỤM>-<NNN> (CỤM thuộc: $CLUSTERS)"
  [[ $name == "$id"-* ]] || fail "$name" "tên file phải bắt đầu bằng '$id-'"
  [[ $status =~ $STATUS_RE ]] || fail "$name" "status '$status' không thuộc: $STATUSES"
  [ "${id#TDD-}" = "${story#US-}" ] || fail "$name" "story '$story' phải cùng <CỤM>-<NNN> với '$id'"

  tdd=$(body "$f")

  # Đủ 13 mục "## 1." ... "## 13."
  nums=$(printf '%s\n' "$tdd" | awk '/^```/ { f = !f } !f && /^## [0-9]+\. / { split($2, a, "."); print a[1] }')
  for i in $(seq 1 13); do
    printf '%s\n' "$nums" | grep -qx "$i" || fail "$name" "thiếu mục '## $i.'"
  done

  # Mỗi "#### <METHOD> /api..." có sequenceDiagram trước heading kế tiếp
  apis=0
  while IFS='|' read -r kind api; do
    [ "$kind" = API ] && apis=$((apis + 1))
    [ "$kind" = MISSING ] && fail "$name" "API '$api' thiếu sequence diagram"
  done < <(printf '%s\n' "$tdd" | awk '
    function end_api() { if (api != "") { print "API|" api; if (!seq) print "MISSING|" api }; api = ""; seq = 0 }
    /^```/ { f = !f; next }
    f { if (api != "" && $0 ~ /^[ \t]*sequenceDiagram/) seq = 1; next }
    /^#### (GET|POST|PUT|PATCH|DELETE) \/api/ { end_api(); api = substr($0, 6); next }
    /^##?#?#? / { end_api() }
    END { end_api() }')
  [ "$apis" -gt 0 ] || fail "$name" "không có API nào dạng '#### <GET|POST|PUT|PATCH|DELETE> /api/...'"

  if [ "$status" = approved ] && printf '%s\n' "$tdd" | grep -qF '[Cần xác nhận]'; then
    fail "$name" "approved nhưng còn [Cần xác nhận]"
  fi

  # US của TDD: phải có, approved khi TDD approved, mọi AC có trong Test Plan
  us=("$DOCS"/stories/"$story"-*.md)
  if [ "${#us[@]}" -ne 1 ]; then fail "$name" "cần đúng 1 file US cho '$story' trong stories/, thấy ${#us[@]}"; continue; fi
  us_status=$(meta "${us[0]}" status)
  if [ "$status" = approved ] && [ "$us_status" != approved ]; then
    fail "$name" "TDD approved nhưng $story đang '$us_status'"
  fi
  plan_acs=$(printf '%s\n' "$tdd" | section '^## .*Test Plan' | grep -o 'AC-[0-9][0-9]*' | sort -u)
  for ac in $(body "${us[0]}" | grep -o 'AC-[0-9][0-9]*' | sort -u); do
    printf '%s\n' "$plan_acs" | grep -qx "$ac" || fail "$name" "$ac của $story không có trong Test Plan (mục 10)"
  done
done

if [ "$errors" -gt 0 ]; then echo "check-docs: $errors lỗi."; exit 1; fi
echo "check-docs: OK (${#us_files[@]} US, ${#tdd_files[@]} TDD)."
