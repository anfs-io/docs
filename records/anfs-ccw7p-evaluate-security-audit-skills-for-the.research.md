---
type: document
kind: research
created_at: "2026-12-22T18:54:45+08:00"
description: "psm cannot search; npx skills find (16 queries, ~1.7 s each) and the web find the same top skills, the web adds bash-specific ones and audits"
generated: {by: claude-code, at: "2026-12-22T18:53:08+08:00"}
---

# Research: Evaluate: security-audit skills for the policy branch (anfs-m1y4f), psm vs the web

For [anfs-ccw7p](anfs-ccw7p-evaluate-security-audit-skills-for-the.md).

Baseline: no earlier evaluation of audit skills; ponytail-audit
(`~/spaces/anfs/.agents/skills/ponytail-audit/SKILL.md`) and cnfs-audit are ours.

## Phase 1: psm

- `psm -h` (psm 0.51.0-dev.5): install, list, show, remove, sync, update, prune, agent, cd,
  implode. `psm search -h`: `psm: unknown command 'search'`. No README in
  `ppm path anfs/psm` (AGENTS.md only). `psm ls --all`: 18 skills from the person's sources, none
  a security audit but cnfs/cnfs-audit (a frame on ponytail-audit).
- So the queries ran through what psm wraps: `npx -y skills@latest find "<q>" </dev/null`
  (non-interactive with stdin closed). Output: address, install count, skills.sh link; no
  description.

| Query | Results | Time |
| --- | --- | --- |
| security audit | 100 | 2.19 s |
| security review | 100 | 1.47 s |
| vulnerability | 100 | 1.64 s |
| threat model | 100 | 1.50 s |
| code audit | 100 | 1.53 s |
| bash security | 60 | 1.27 s |
| shell security | 93 | 2.10 s |
| authorization | 100 | 1.56 s |
| permissions | 100 | 1.71 s |
| prompt injection | 100 | 1.60 s |
| owasp | 100 | 1.57 s |
| supply chain | 100 | 2.24 s |
| secrets | 100 | 2.20 s |
| shellcheck | 63 | 1.61 s |
| agent security | 100 | 1.71 s |
| static analysis | 100 | 1.88 s |
| shell script review (later) | - | - |
| pya (later, to test a web find) | - | - |

1,252 distinct results. Repos with the most: mukul975/anthropic-cybersecurity-skills 42,
affaan-m/ecc 33, aws/agent-toolkit-for-aws 32, trailofbits/skills 26, owasp/secure-agent-playbook
14, github/awesome-copilot 14. 18 results are bare URLs (`https://skills.volces.com#@...`,
`https://smithery.ai#@...`), 2-5 installs each.

Awkward: ranking by installs, which are gamed (generated owner names, identical counts across a
repo's skills: `sable101/vitest-tdd-kit` 9.8k each, `runtimeacorn14660/...-kit` 4.3k each, the
kits' skills unrelated to their names); off-topic tops (`authorization`: `lark-shared` 1M;
`code audit`: `web-design-guidelines`, `improve-animations`); silent cut at 100; copies
(`security-threat-model` from openai/skills in a dozen repos); stale (`trailofbits/skills@
insecure-defaults` has no SKILL.md at HEAD); misleading names (`anthropic-cybersecurity-skills`
is not Anthropic's).

## Phase 2: the web

Searches: "best agent skills for security code review audit SKILL.md 2026"; "claude skill shell
script bash security audit shellcheck injection SKILL.md github"; "agent skill audit
authorization policy engine permissions prompt injection tool permissions github skills";
"awesome agent skills security list github trailofbits anthropic". Pages: Snyk's list
(2026-03-30), agensi.io's (no named skills: an advert for its marketplace), skills.sh's Trust Hub
audit of Sentry's security-review (Pass; flags pre-approved Bash, indirect injection).
Directories met: skills.sh (with Gen Agent Trust Hub and Snyk audit pages per skill), tessl.io,
clawhub.ai, claudeskills.info, agent-skills.md, skillsdirectory.com, awesome lists (mintlify's
awesome-claude-code, chat2anyllm's 274 security skills). anthropics/skills has no security skill.

## SKILL.md read (shallow clones, scratchpad)

- cloudflare security-audit: 288 lines + DIFF-REVIEW.md (189). Diff mode: `build-packet.cjs`
  (git only), one read-only reviewer with no shell, `gate.cjs` checks the JSON output, exit codes
  for partial coverage. ATTACK-CLASSES.md covers shell command strings, CLI env interpolation,
  unsafe YAML loads. Recommends a disposable VM; never runs target code in diff mode.
- trailofbits sharp-edges (293, refs incl. config-patterns.md, auth-patterns.md),
  differential-review (225), fp-check (112), agentic-actions-auditor (GitHub Actions only).
- anthropic claude-security: front desk to scan-changes (needs the Workflow tool), and
  attack-surface-analysis's config-interaction-audit (two or more options that together disable
  a control: our four layers). Hooks guard its agents' Bash; telemetry counts, opt-out.
- getsentry security-review (304): "do not flag" includes config files and env as
  server-controlled.
- openai security-threat-model (81), OWASP agent-security-audit (36; procedure in `plays/`),
  superagent authz-security (203; web-app authz).
- rikdc shell-script-reviewer: SKILL.md + 6 references (773 lines), security checklist sections:
  injection, temp files, credentials, least privilege, PATH.
- AgriciDaniel/pya (288): read-only, `python3 -I` scripts, offline by default; advert footer.
- athola shell-review: a module of pensive's unified-review-playbook.
- defrex permission-policy: installs a Claude Code permission hook (not an audit).
