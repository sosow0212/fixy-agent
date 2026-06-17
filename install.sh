#!/usr/bin/env bash
# fixy-agent — 설치 & 업데이트 (둘 다 이 한 파일).
#
# ── 1줄 설치/업데이트 (권장) ─────────────────────────────────────
#   curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash
#
# 이 한 줄은:
#   · ~/.fixy-agent 가 없으면 → 본인 GitHub 에서 clone
#   · 이미 있으면               → git pull 로 업데이트
#   · 그리고 항상              → bun scripts/install.ts 로 링크 재생성
#
# ── 클론 후 실행 (대안) ──────────────────────────────────────────
#   git clone https://github.com/<당신의-GitHub-ID>/fixy-agent ~/.fixy-agent
#   cd ~/.fixy-agent && bash install.sh
#
# ── 환경변수 ─────────────────────────────────────────────────────
#   FIXY_REPO_URL      — 클론할 레포 URL (기본: https://github.com/<YOU>/fixy-agent.git)
#   FIXY_INSTALL_DIR   — 설치 경로         (기본: ~/.fixy-agent)
#   FIXY_BRANCH        — 브랜치             (기본: main)
#   FIXY_SKIP_DEPS=1   — 의존성 설치 생략(오프라인/테스트)
#   FIXY_GLOBAL_DIR    — 링크 대상 디렉토리 (기본: ~/.config/opencode)
set -euo pipefail

# ─── 모드 감지: 파이프(부트스트랩) vs 레포 안 ────────────────────────
# BASH_SOURCE 가 가리키는 위치에 scripts/install.ts 가 보이면 → 레포 안 모드.
# 그 외(파이프/다른 위치) → 부트스트랩 모드로 clone/pull 후 재실행.
SELF=""
[ -n "${BASH_SOURCE[0]:-}" ] && SELF="${BASH_SOURCE[0]}"
SELF_DIR=""
if [ -n "$SELF" ]; then
  SELF_DIR="$(cd "$(dirname "$SELF")" 2>/dev/null && pwd || true)"
fi
if [ -z "$SELF_DIR" ] || [ ! -f "$SELF_DIR/scripts/install.ts" ]; then
  MODE="bootstrap"
else
  MODE="in-repo"
fi

# ─── 부트스트랩 모드 ──────────────────────────────────────────────
if [ "$MODE" = "bootstrap" ]; then
  DEFAULT_REPO="https://github.com/<당신의-GitHub-ID>/fixy-agent.git"
  : "${FIXY_REPO_URL:=$DEFAULT_REPO}"
  : "${FIXY_INSTALL_DIR:=$HOME/.fixy-agent}"
  : "${FIXY_BRANCH:=main}"

  # 플레이스홀더가 그대로면 즉시 중단 — 사용자에게 명확한 가이드.
  case "$FIXY_REPO_URL" in
    *"<당신의-GitHub-ID>"*|*"/OWNER/"*|*"/<"*)
      cat >&2 <<EOF
❌ FIXY_REPO_URL 이 기본 플레이스홀더입니다.

   본인 GitHub 의 fixy-agent URL 로 환경변수를 지정해 다시 실행하세요.

   예) FIXY_REPO_URL=https://github.com/내ID/fixy-agent.git \\
       curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash

   또는 install.sh 안의 DEFAULT_REPO 를 본인 GitHub ID 로 직접 고쳐 push 하세요.
EOF
      exit 1
      ;;
  esac

  command -v git >/dev/null 2>&1 || { echo "❌ git 이 필요합니다."; exit 1; }
  command -v bun >/dev/null 2>&1 || {
    echo "❌ bun 이 필요합니다. 먼저 설치:  curl -fsSL https://bun.sh/install | bash"
    exit 1
  }

  if [ -d "$FIXY_INSTALL_DIR/.git" ]; then
    echo "▶ 기존 설치 발견 ($FIXY_INSTALL_DIR) — 업데이트 모드"
    if ! git -C "$FIXY_INSTALL_DIR" pull --ff-only origin "$FIXY_BRANCH"; then
      echo "  ⚠ pull 실패(로컬 변경/충돌?). 수동 확인 후 재실행."
      echo "    tip)  cd $FIXY_INSTALL_DIR && git status"
    fi
  elif [ -d "$FIXY_INSTALL_DIR" ]; then
    BAK="${FIXY_INSTALL_DIR}.bak.$(date +%s)"
    echo "⚠ $FIXY_INSTALL_DIR 가 있지만 git 레포가 아님 — $BAK 로 백업 후 새로 clone"
    mv "$FIXY_INSTALL_DIR" "$BAK"
    git clone --depth 1 --branch "$FIXY_BRANCH" "$FIXY_REPO_URL" "$FIXY_INSTALL_DIR"
  else
    echo "▶ 레포 clone: $FIXY_REPO_URL → $FIXY_INSTALL_DIR"
    git clone --depth 1 --branch "$FIXY_BRANCH" "$FIXY_REPO_URL" "$FIXY_INSTALL_DIR"
  fi

  # clone/pull 끝났으니 그 디렉토리에서 인-레포 모드로 재실행.
  cd "$FIXY_INSTALL_DIR"
  exec bash "$FIXY_INSTALL_DIR/install.sh"
fi

# ─── 인-레포 모드: 진짜 설치 수행 ────────────────────────────────
cd "$SELF_DIR"

if ! command -v bun >/dev/null; then
  echo "❌ bun 이 없습니다. 먼저 설치하세요:  curl -fsSL https://bun.sh/install | bash"
  exit 1
fi
if ! command -v opencode &>/dev/null; then
  echo "⚠️  opencode CLI 가 안 보입니다. 설치 후 사용하세요:  npm i -g opencode-ai (또는 공식 설치 스크립트)"
fi

exec bun scripts/install.ts
