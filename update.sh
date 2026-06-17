#!/usr/bin/env bash
# fixy-agent — 업데이트 (구 진입점 호환용).
#
# 새 흐름은 install.sh 가 설치와 업데이트를 모두 처리합니다:
#   curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash
#
# 이 스크립트는 호환을 위해 install.sh 로 위임만 합니다.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec bash "$SCRIPT_DIR/install.sh"
