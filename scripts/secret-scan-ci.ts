/**
 * CI 시크릿 스캐너 — PR/Push 에서 학습물·문서·스크립트에 시크릿이 섞여 들어가는지 검사한다.
 * fixy 의 핵심 안전 원칙(skills/rules 공유 전 시크릿 스캔 강제)을 CI 단계에서도 강제한다.
 *
 *   bun run secret:scan          # 로컬에서도 동일하게 사용 가능
 *   bun scripts/secret-scan-ci.ts
 *
 * 종료 코드: 0 = clean, 1 = 매칭 발견. 발견 시 파일:줄/종류/미리보기를 stderr 로 출력한다.
 */
import { scanPaths } from "../.opencode/lib/secret-scan.ts";

/**
 * 검사 대상. PR 에서 자주 만져지는 경로를 모두 포함한다.
 * - skills/rules: 학습물(L2/L3) — 공유 안전 게이트의 핵심
 * - docs: 사용자용 문서
 * - scripts: 셸/TS 설치 로직
 * - README/AGENTS: 루트 markdown
 *
 * 의존성(node_modules), 개인 메모리(memory), 빌드 산출물(dist)은 secret-scan.ts 의
 * SKIP_DIRS 에서 이미 제외된다.
 */
const TARGETS = [
  ".opencode/skills",
  ".opencode/rules",
  ".opencode/plugins",
  ".opencode/agents",
  ".opencode/commands",
  "docs",
  "scripts",
  "README.md",
  "AGENTS.md",
];

const findings = scanPaths(TARGETS);

if (findings.length === 0) {
  console.log(`✓ 시크릿 스캔 통과 (대상 ${TARGETS.length}개 경로)`);
  process.exit(0);
}

console.error(`❌ 시크릿 의심 매칭 ${findings.length}건 발견:\n`);
for (const f of findings) {
  console.error(`  ${f.file ?? "?"}:${f.line}  [${f.kind}]`);
  console.error(`    ${f.preview}`);
}
console.error(`
해결:
  · 해당 줄에서 토큰/키/사내 식별자를 제거
  · 예시 값이면 'example'/'placeholder' 같은 단어를 토큰에 포함시키면 우회됨
`);
process.exit(1);
