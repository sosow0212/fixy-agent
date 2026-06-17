#!/usr/bin/env bash
# fixy-agent — 제거 (우리 링크만, 사용자 설정은 보존).
#
# ── 레포 안에서 ──────────────────────────────────────────────────
#   bash uninstall.sh
#
# ── 1줄 제거 (어디서든) ─────────────────────────────────────────
#   curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/uninstall.sh | bash
#
# 환경변수:
#   FIXY_HOME — manifest 가 있는 디렉토리 (기본: ~/.fixy-agent)
set -euo pipefail

SELF=""
[ -n "${BASH_SOURCE[0]:-}" ] && SELF="${BASH_SOURCE[0]}"
SELF_DIR=""
if [ -n "$SELF" ]; then
  SELF_DIR="$(cd "$(dirname "$SELF")" 2>/dev/null && pwd || true)"
fi

# 파이프/외부에서 실행 시 SELF_DIR 가 비거나 manifest 가 없으면 → $FIXY_HOME 에서 찾기.
if [ -z "$SELF_DIR" ] || [ ! -f "$SELF_DIR/.install-manifest.json" ]; then
  : "${FIXY_HOME:=$HOME/.fixy-agent}"
  if [ ! -f "$FIXY_HOME/.install-manifest.json" ]; then
    cat >&2 <<EOF
❌ 설치 내역(.install-manifest.json) 을 못 찾았습니다.

   해결) FIXY_HOME=/path/to/install bash uninstall.sh
   또는)  레포 안( cd ~/.fixy-agent )에서 실행
EOF
    exit 1
  fi
  cd "$FIXY_HOME"
fi

command -v bun >/dev/null 2>&1 || { echo "❌ bun 이 필요합니다."; exit 1; }

exec bun scripts/uninstall.ts
