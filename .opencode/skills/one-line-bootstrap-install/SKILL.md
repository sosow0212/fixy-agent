---
name: one-line-bootstrap-install
description: "오픈소스/CLI 도구를 \"curl ... | bash\" 한 줄로 설치·업데이트하는 부트스트랩 셸 스크립트를 설계할 때. GitHub raw URL 로 배포하고, 동일 명령이 설치/업데이트를 모두 처리하도록 만든다."
metadata:
  level: "2"
  evidence: "0"
  scope: "personal"
  tags: "install-ux, bootstrap, one-line, distribution, shell, github-raw"
  uses: "0"
  source: "fixy-promote"
  created: "2026-06-17"
  updated: "2026-06-17"
---

# 원라인 부트스트랩 설치 (`curl ... | bash`)

## 언제 쓰는가
CLI 도구/에이전트/플러그인을 사용자가 **단 한 줄로 설치·업데이트**하게 만들고 싶을 때. git clone → cd → bash 의 3단계를 oh-my-zsh·nvm·rustup 처럼 한 줄로 줄이고, **업데이트도 같은 명령**으로 처리한다.

## 핵심 결정

| 결정 | 선택 | 이유 |
|---|---|---|
| 진입점 | 셸 스크립트 **하나** (`install.sh`) | install/update 가 같은 파일이면 사용자 인지부담 0 |
| 부트스트랩 패턴 | **듀얼 모드** — 파이프 시 clone/pull 후 자기 자신 재실행 | raw URL 단일 파일만 노출, 나머지는 clone 으로 받음 |
| 레포 URL | 환경변수 `REPO_URL` + 기본값은 **명확한 플레이스홀더** | 본인 GitHub 으로 배포할 때 가드 역할 |
| 설치 경로 | 기본 `~/.fixy-agent` 처럼 `$HOME` 밑 고정 | 사용자가 어디서 실행해도 일관 |
| 업데이트 | `git pull` (있으면) → 재실행 | 별도 update 명령 불필요, 동일 명령 = 멱등 |
| 제거 | 별도 `uninstall.sh` + 동일 듀얼 모드 | manifest 를 `$HOME` 또는 `$FIXY_HOME` 에서 찾음 |

## install.sh 템플릿

```bash
#!/usr/bin/env bash
# 듀얼 모드: 파이프 시 clone/pull 후 재실행, 레포 안에서는 진짜 설치 실행
set -euo pipefail

SELF="${BASH_SOURCE[0]:-}"
SELF_DIR=""
[ -n "$SELF" ] && SELF_DIR="$(cd "$(dirname "$SELF")" 2>/dev/null && pwd || true)"

# 모드 감지: scripts/ 옆에 install.ts 가 있으면 in-repo, 아니면 bootstrap
if [ -z "$SELF_DIR" ] || [ ! -f "$SELF_DIR/scripts/install.ts" ]; then
  MODE=bootstrap
else
  MODE=in-repo
fi

if [ "$MODE" = "bootstrap" ]; then
  DEFAULT_REPO="https://github.com/<OWNER>/<REPO>.git"
  : "${REPO_URL:=$DEFAULT_REPO}"
  : "${INSTALL_DIR:=$HOME/<TOOL>}"
  : "${BRANCH:=main}"

  # 플레이스홀더 가드 — 사용자에게 명확한 에러
  case "$REPO_URL" in
    *"<"*)  echo "❌ REPO_URL 플레이스홀더 — 본인 GitHub URL 로 지정하세요."; exit 1 ;;
  esac

  command -v git >/dev/null || { echo "❌ git 필요"; exit 1; }
  command -v bun >/dev/null || { echo "❌ bun 필요"; exit 1; }

  if [ -d "$INSTALL_DIR/.git" ]; then
    echo "▶ 기존 설치 발견 — 업데이트"
    git -C "$INSTALL_DIR" pull --ff-only origin "$BRANCH" \
      || echo "⚠ pull 실패 — 수동 확인 필요"
  elif [ -d "$INSTALL_DIR" ]; then
    mv "$INSTALL_DIR" "${INSTALL_DIR}.bak.$(date +%s)"
    git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$INSTALL_DIR"
  else
    git clone --depth 1 --branch "$BRANCH" "$REPO_URL" "$INSTALL_DIR"
  fi

  cd "$INSTALL_DIR"
  exec bash "$INSTALL_DIR/install.sh"   # 재실행 → in-repo 모드로 진입
fi

# ── in-repo 모드: 실제 설치 로직 ─────────────────
cd "$SELF_DIR"
exec bun scripts/install.ts
```

## uninstall.sh 템플릿

```bash
#!/usr/bin/env bash
set -euo pipefail
SELF="${BASH_SOURCE[0]:-}"
SELF_DIR=""
[ -n "$SELF" ] && SELF_DIR="$(cd "$(dirname "$SELF")" 2>/dev/null && pwd || true)"

# 파이프/외부 → $FIXY_HOME 에서 manifest 찾기, 아니면 명확한 에러
if [ -z "$SELF_DIR" ] || [ ! -f "$SELF_DIR/.install-manifest.json" ]; then
  : "${FIXY_HOME:=$HOME/<TOOL>}"
  [ -f "$FIXY_HOME/.install-manifest.json" ] || {
    echo "❌ manifest 없음. FIXY_HOME=/path bash uninstall.sh"; exit 1; }
  cd "$FIXY_HOME"
fi
exec bun scripts/uninstall.ts
```

## 문서에 반드시 포함할 것

- **TL;DR** 한 줄 명령 (URL, OWNER, BRANCH 명시)
- **`<OWNER>` 플레이스홀더** — 본인 GitHub ID 로 교체하라는 안내
- **환경변수 표** — REPO_URL / INSTALL_DIR / BRANCH / SKIP_DEPS / GLOBAL_DIR
- **대안: git clone 후 실행** — 오프라인/검토용
- **업데이트 = 같은 명령 재실행**
- **제거 = 1줄 uninstall.sh**

## 안티패턴 — 하지 말 것

| ❌ | 이유 |
|---|---|
| README 에 `<당신의-GitHub-ID>` 를 그냥 `OWNER` 로 두기 | 사용자가 그대로 복붙하면 깨짐. 명확한 플레이스홀더 + env 가드 필수 |
| `update.sh` 를 별개 파일로 진짜 로직 구현 | 같은 동작을 두 파일에 두면 한쪽만 업데이트되는 위험. `install.sh` 에 위임하는 shim 으로만 |
| 부트스트랩 모드에서 `git clone` URL 을 하드코딩 | env 로 오버라이드 못 하면 사설 포크/테스트가 어려움 |
| `bash install.sh` 가 cwd 의 `scripts/install.ts` 를 못 찾으면 조용히 종료 | 모드 감지를 **명시적으로** — 두 경로 모두 같은 메시지 + 정상 종료 |
| 파이프 모드에서 deps 설치 안 함 / in-repo 모드에서 함 | **항상 같은 deps 설치 로직** — 환경만 다르고 동작은 동일해야 |

## 검증 절차

1. **셸 신택스**: `bash -n install.sh uninstall.sh update.sh` 모두 OK
2. **typecheck**: 스킬/플러그인 코드 `bun run typecheck` 통과
3. **in-repo 모드**: `cd <repo> && bash install.sh` 가 링크 재생성 + manifest 갱신, 기존 설정 안 깨짐
4. **부트스트랩 모드** (가능하면 실 GitHub):
   - `FIXY_REPO_URL=<placeholder> curl ... | bash` → 명확한 에러 메시지
   - `FIXY_REPO_URL=<real> curl ... | bash` → clone → 재실행 → in-repo 동작
   - **재실행** → `git pull` → 재링크 (idempotent)
5. **제거**: `uninstall.sh` 가 manifest 만 보고 우리 링크만 제거

## 흔한 함정

- **`bash -c '...' <file>` 로 테스트하면 `BASH_SOURCE[0]` 가 비어** 부트스트랩으로 오분류됨. 실제 `bash <file>` 또는 `curl <file> | bash` 로 검증할 것.
- **clone depth=1** 이라 첫 pull 이 아닌 이후 pull 에서 `--depth` 충돌 날 수 있음. `--ff-only` 만 쓰면 안전.
- **`memory/` 같은 런타임 디렉토리** 가 `.gitignore` 에 있는지 확인 — pull 시 충돌 방지.
- **macOS 기본 `bash` 3.x** 에서는 `case "$X" in *"abc"*)` 가 동작. 4+ 의 `${var,,}` 같은 신기능만 피하면 됨.
