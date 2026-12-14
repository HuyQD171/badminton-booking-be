#!/usr/bin/env bash
# Chép skill dùng chung (member dùng trên cả Codex) từ .claude/skills/ (bản gốc) sang .agents/skills/ (bản Codex đọc).
#   bash scripts/sync-skills.sh          chép lại
#   bash scripts/sync-skills.sh --check  chỉ so; lệch thì thoát 1 (CI chạy lệnh này)
# Sửa skill thì sửa bản gốc trong .claude/skills/, rồi chạy script. Không sửa tay bản trong .agents/skills/.
set -euo pipefail
cd "$(dirname "$0")/.."

# Thêm tên vào đây khi có skill dùng chung mới. Skill chỉ dành cho leader (menu, subagent của Claude Code) không chép.
SHARED=(rh-tdd rh-implement rh-self-check)

status=0
for name in "${SHARED[@]}"; do
  src=".claude/skills/$name"
  dst=".agents/skills/$name"
  if [ ! -d "$src" ]; then echo "Thiếu bản gốc: $src"; exit 1; fi

  if [ "${1:-}" = "--check" ]; then
    if ! diff -r "$src" "$dst" >/dev/null 2>&1; then
      echo "Lệch: $dst khác $src. Sửa: bash scripts/sync-skills.sh"
      status=1
    fi
  else
    rm -rf "$dst"
    mkdir -p .agents/skills
    cp -r "$src" "$dst"
    echo "Đã chép $src -> $dst"
  fi
done

if [ "${1:-}" = "--check" ] && [ "$status" -eq 0 ]; then echo "Skill dùng chung khớp (${#SHARED[@]} skill)."; fi
exit "$status"
