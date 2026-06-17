# 설치 가이드

> **TL;DR** — 본인 GitHub 에 push(또는 fork)한 뒤, 이 한 줄이면 설치·업데이트 둘 다 됩니다:
> ```bash
> curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash
> ```

---

## 1. 사전 요구사항

| 도구 | 용도 | 설치 |
|---|---|---|
| **bun** ≥ 1.2 | 플러그인·스크립트 런타임 | `curl -fsSL https://bun.sh/install \| bash` |
| **opencode** ≥ 1.17 | 에이전트 호스트 | 공식 설치 스크립트 또는 `npm i -g opencode-ai` |
| **gh** (GitHub CLI) | 학습물 PR 공유 | `brew install gh` → `gh auth login` |
| **git** | clone/pull | (대부분 기본 설치) |
| **ripgrep** (rg) | 코드 검색(권장) | `brew install ripgrep` |

확인:
```bash
bun --version        # 1.2 이상
opencode --version   # 1.17 이상
gh auth status       # Logged in to github.com 표시
```

---

## 2. 설치 — 1줄 (권장)

```bash
curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash
```

`<당신의-GitHub-ID>` 는 본인 계정으로 교체하세요. 이 레포를 본인 GitHub 에 push(또는 fork)해 두면, 위 한 줄이:

1. `git`/`bun` 존재 확인
2. `~/.fixy-agent` 가 **없으면** → 본인 GitHub 에서 `git clone --depth 1`
3. **있으면** → `git pull --ff-only origin main` 으로 업데이트
4. `scripts/install.ts` 로 들어가서:
   - 전역 `~/.config/opencode/{agents,commands,plugins,skills}` 하위에 **심볼릭 링크** 생성
   - `.opencode` 안에서 `bun install` (플러그인 런타임 의존성)
   - `.install-manifest.json` 에 설치내역 기록 (제거 시 정확히 이것만 되돌림)

> **안전 보장**: 사용자의 기존 `opencode.jsonc` · `oh-my-openagent.json` · 직접 만든 에이전트는 건드리지 않습니다. 같은 이름의 실제 파일/외부 심볼릭 링크가 있으면 **스킵하고 경고**만 냅니다 (덮어쓰지 않음).

---

## 3. 설치 — 직접 클론 (대안)

오프라인/네트워크 이슈가 있거나 스크립트를 먼저 들여다보고 싶을 때:

```bash
git clone https://github.com/<당신의-GitHub-ID>/fixy-agent ~/.fixy-agent
cd ~/.fixy-agent
bash install.sh
```

`install.sh` 는 **같은 파일**이 위 두 경우를 모두 처리합니다 — 내부적으로 "옆에 `scripts/install.ts` 가 있는가"를 보고 모드를 자동 전환합니다.

---

## 4. 업데이트

설치 명령을 **그대로 다시 실행**하면 됩니다. `install.sh` 가 clone/pull 후 `install.ts` 를 다시 돌려 링크를 갱신합니다.

```bash
curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/install.sh | bash
```

> **로컬 변경이 있어 pull 이 거부되는 경우**: `cd ~/.fixy-agent && git status` 로 확인. `memory/`(`episodes.jsonl`)는 `.gitignore` 대상이라 충돌 없이 보존됩니다.

> 구 진입점 `bash update.sh` 는 호환을 위해 `install.sh` 로 위임만 하는 shim 으로 남아 있습니다.

---

## 5. 공유 저장소 설정 (선택 — PR 공유를 쓸 때만)

학습·기록·스킬화는 설정 없이도 동작합니다. **`/fixy-share`(PR 공유)** 만 아래 설정이 필요합니다.

`fixy.config.json` 을 연다:

```json
{
  "repo": {
    "fork": "<나>/fixy-agent",
    "upstream": "<팀>/fixy-agent",
    "defaultBranch": "main",
    "branchPrefix": "fixy"
  }
}
```

- `fork` — 내 학습물을 올릴 곳(내 포크). 개인 학습(L2)의 기본 대상
- `upstream` — 팀 공통 코어가 모이는 원본. 팀 공통(L3+)을 올릴 때

레포에 remote 가 잘 잡혀 있는지 확인:

```bash
cd ~/.fixy-agent
git remote -v                                    # origin = 본인 GitHub URL
gh auth status                                   # 인증 확인
```

> 설정 전에는 `/fixy-share` 가 **"repo.fork 가 설정되지 않았습니다"** 로 안전하게 중단합니다 — 의도치 않은 레포로 PR 이 나가지 않습니다.

---

## 6. 환경변수

| 변수 | 기본값 | 설명 |
|---|---|---|
| `FIXY_REPO_URL` | `https://github.com/<당신>/fixy-agent.git` | 다른 위치/포크에서 설치·업데이트 |
| `FIXY_INSTALL_DIR` | `~/.fixy-agent` | 설치 디렉토리 변경 |
| `FIXY_BRANCH` | `main` | 받을 브랜치 |
| `FIXY_HOME` | 레포 위치 자동 역산 | 학습물·설정 루트 강제 |
| `FIXY_RECORD=0` | — | L1 자동 기록 끔 |
| `FIXY_RECORD_ALL=1` | — | fixy 외 에이전트 세션도 L1 기록 |
| `FIXY_AUTOSHARE=1` | — | 세션 종료 시 자동 공유 켬 (기본 OFF) |
| `FIXY_SKIP_DEPS=1` | — | 설치 시 의존성 설치 생략 |
| `FIXY_GLOBAL_DIR` | `~/.config/opencode` | 링크 대상 디렉토리 변경 |

예) 사설 포크에서 설치:

```bash
FIXY_REPO_URL=https://github.com/내ID/fixy-agent.git \
  curl -fsSL https://raw.githubusercontent.com/내ID/fixy-agent/main/install.sh | bash
```

---

## 7. 확인

```bash
opencode agent list | grep fixy        # fixy (primary), fixy-reviewer (subagent)

cd ~/projects/아무-프로젝트 && opencode
# TUI 에서:
@fixy 안녕                              # 메인 에이전트 호출
/fixy-status                            # 파이프라인 확인 (기본 스킬 3종이 보이면 정상)
```

> ⚠ 이미 opencode 가 떠 있었다면 **완전히 종료 후 다시** 켜야 새 에이전트/플러그인이 로드됩니다.

---

## 8. 제거

**1줄로 (어디서든):**

```bash
curl -fsSL https://raw.githubusercontent.com/<당신의-GitHub-ID>/fixy-agent/main/uninstall.sh | bash
```

**디렉토리 안에서:**

```bash
cd ~/.fixy-agent && bash uninstall.sh
```

둘 다 **우리가 만든 링크만** 지웁니다. `.install-manifest.json` 도 함께 삭제됩니다. 레포 디렉토리와 `memory/`(개인 학습 기록)는 남아 있습니다 — 완전 삭제하려면 디렉토리를 직접 지우세요.

> `uninstall.sh` 가 manifest 를 못 찾으면 `FIXY_HOME=/path/to/install` 으로 위치를 알려주면 됩니다.

---

## 9. 문제 해결

**`@fixy` 가 안 보인다**
→ opencode 를 완전히 종료 후 재실행. `opencode agent list | grep fixy` 로 확인. 안 나오면 `bash install.sh` 재실행 후 링크 확인: `ls -l ~/.config/opencode/agents | grep fixy`.

**`fixy_*` 도구가 동작하지 않는다 / 플러그인 로드 실패**
→ `.opencode` 의존성 미설치일 수 있다: `cd ~/.fixy-agent/.opencode && bun install`. opencode 를 `--print-logs --log-level DEBUG` 로 켜 로그 확인.

**`opencode` 가 "Configuration is invalid" 라고 한다 (레포 안에서)**
→ `opencode.json` 에는 opencode 표준 키만 허용된다(주석 키 불가). fixy 의 `opencode.json` 은 이미 표준만 쓴다 — 직접 키를 추가했다면 제거.

**1줄 설치에서 `❌ FIXY_REPO_URL 이 기본 플레이스홀더입니다.` 가 난다**
→ 본인 GitHub ID 로 교체하지 않은 상태. 한 번 더 실행하되 환경변수로 지정:
```bash
FIXY_REPO_URL=https://github.com/내ID/fixy-agent.git \
  curl -fsSL https://raw.githubusercontent.com/내ID/fixy-agent/main/install.sh | bash
```
또는 `install.sh` 의 `DEFAULT_REPO` 줄을 본인 ID 로 고쳐 push.

**`git pull` 이 "diverged" / "would overwrite" 로 실패한다**
→ 로컬에서 `fixy.config.json` 등을 직접 수정한 경우. `cd ~/.fixy-agent && git status` 로 확인 — 보통 `fixy.config.json` 만 충돌하면 `git checkout --theirs fixy.config.json` 후 다시 pull.

**`/fixy-share` 가 PR 을 안 만든다**
→ ① `gh auth status` 인증 확인 ② `fixy.config.json` 의 `repo.fork` 채움 ③ `git remote -v` 로 `origin` 존재 확인. 먼저 `dryRun` 으로 점검: 커맨드가 시크릿 스캔과 대상 파일만 검사한다.

**시크릿 스캔에 막혔다**
→ 스킬/PR 본문에 토큰·키·사내 식별자가 있다는 뜻. 메시지의 `파일:줄 종류` 를 보고 제거 후 재시도. 진짜 예시 값이면 `example`/`placeholder` 같은 단어를 토큰에 포함시키면 통과한다.

**다른 플러그인(oh-my-openagent 등)과 충돌하나?**
→ 아니다. 설치는 추가 링크만 하고 기존 설정을 안 건드린다. 이름이 `fixy-*`/`fixy_*` 라 충돌도 없다.
