# 圆桌会议（advisor-debate）安装脚本 - macOS / Linux
# 用法：chmod +x install.sh && ./install.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ZCODE="${HOME}/.zcode"
STAMP="$(date +%Y%m%d-%H%M%S)"

echo "安装到 ${ZCODE}"

install_item() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -f "$dst" ]; then
    cp "$dst" "${dst}.bak-${STAMP}"
    echo "  已备份: ${dst}.bak-${STAMP}"
  fi
  cp "$src" "$dst"
  echo "  已安装: ${dst}"
}

install_item "${ROOT}/skills/advisor-debate/SKILL.md" "${ZCODE}/skills/advisor-debate/SKILL.md"

for f in "${ROOT}"/agents/*.md; do
  install_item "$f" "${ZCODE}/agents/$(basename "$f")"
done

install_item "${ROOT}/commands/debate.md" "${ZCODE}/commands/debate.md"

echo
echo "完成。重启 CLI 后可用 /debate 触发。"
