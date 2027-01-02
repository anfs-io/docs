---
type: item
id: anfs-ccw7p
title: "Evaluate: security-audit skills for the policy branch (anfs-m1y4f), psm vs the web"
kind: plan
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [security]
name: rivet
created_at: "2026-12-22T18:54:45+08:00"
generated: {by: claude-code, at: "2026-12-22T18:53:01+08:00"}
---

# Evaluate: security-audit skills for the policy branch (anfs-m1y4f), psm vs the web

## Spec

The request, 2026-12-22, through a coordinating agent: "Find agent skills for security auditing of
a code branch, two ways, and compare the ways." (a) Pick one or two skills to run beside
ponytail-audit against the kernel side of the policy (anfs-m1y4f: a YAML policy at four layers,
bash libraries and a CLI), so authorization logic, bash, config parsing and agent safety matter
most; (b) see how psm's search fares against an ordinary web search. Nothing installed. Focus:
incorporate (which to run), and gaps (psm's).

## Plan

### Verdict

psm has no search: `psm search` is `unknown command`, so phase 1 ran the search psm
wraps, `npx skills find` (skills.sh's index), non-interactively. Both ways land on the same
reputable top tier (Cloudflare, Trail of Bits, Anthropic, Sentry, OpenAI, OWASP); npx was faster
and broader in name matches but buries them under install-farmed "kit" repos, gives no
description, licence, stars or audit verdict, and lists a skill that no longer exists. The web
found the bash-specific reviewers psm missed, and skills.sh's per-skill security audits. Run
Cloudflare's security-audit in diff review mode with a THREAT-MODEL.md for the policy, and
Trail of Bits' sharp-edges on the schema and the merge. The query log and every SKILL.md read
are in the research attachment.

### Phase 1: psm (`npx skills find`), 16 queries, 1.3-2.2 s each, 1,252 distinct results

| Skill (address) | Checks | Method | Fit: bash, YAML, authz | Maint. (stars, push) | Licence | Size, safety |
| --- | --- | --- | --- | --- | --- | --- |
| cloudflare/security-audit-skill:security-audit | trust-boundary vulns; diff, unit, full modes | evidence per finding, threat model file read from the base, gate script, optional second check | good: CLI and shell-command class, config, YAML parsers; diff mode fits a branch | 89.5k, 2026-12-17 | MIT | 85 files, node .cjs scripts (no deps, git only); diff reviewer read-only, no shell; OSV fetch only with approval |
| trailofbits/skills:sharp-edges | footgun APIs, dangerous defaults, config cliffs | rationalizations table, 4 phases, validate step | very good for a policy schema (fail-open, loosen paths) | 9.1k, 2026-12-17 | CC-BY-SA-4.0 | 19 md files, no scripts; Read/Grep/Glob only |
| trailofbits/skills:differential-review | security review of a diff, blast radius, test coverage | git blame, caller counts, adversarial phase, report file | good, general | same | CC-BY-SA-4.0 | md only; Read Write Grep Glob Bash |
| trailofbits/skills:fp-check | verifies suspected findings | data-flow trace, TP/FP verdict | a second pass after an audit | same | CC-BY-SA-4.0 | md; broad tools (Write, Edit, Task) |
| anthropics/claude-plugins-official:claude-security | scan changes, triage, patches; attack-surface config-interaction audit | verifier panel, report | config-interaction audit fits four layers well | 50.4k, 2026-12-21 | Apache-2.0 | a Claude Code plugin: Workflow tool, hooks, python scripts, telemetry counts (opt-out), push-time scan tip |
| getsentry/skills:security-review | OWASP classes, high-confidence only | trace input first, "do not flag" lists | weak: treats config files as server-controlled, the opposite of our threat (cloned org/space YAML) | 1.3k, 2026-12-22 | Apache-2.0 | md only; pre-approves Bash and Task |
| openai/skills:security-threat-model | repo-grounded threat model | evidence-anchored | useful to draft THREAT-MODEL.md | 30.7k, 2026-10-28 | per skill (LICENSE.txt) | md only |
| OWASP/secure-agent-playbook:agent-security-audit | agent permissions, injection surface, excessive agency | checklist, 36 lines | fits the agent-safety side, shallow | 275, 2026-10-15 | CC-BY-4.0 | breaks when installed alone: its procedure is in `plays/`, outside the skill |
| superagent-ai/skills:authz-security | IDOR, BOLA, BFLA | "unsure: flag it" (false-positive heavy) | poor: routes and ORMs, not a policy engine | 81, 2026-12-17 | MIT | md only; found only by the web |

### Phase 2: the web (4 searches, 3 pages, GitHub API, shallow clones)

| Skill | Checks | Method | Fit | Maint. | Licence | Size, safety |
| --- | --- | --- | --- | --- | --- | --- |
| trailofbits/skills (sharp-edges, differential-review, insecure-defaults) | as above | as above | as above | as above | CC-BY-SA-4.0 | Snyk's top pick (2026-03-30); insecure-defaults is now a command and workflow, no SKILL.md |
| rikdc/ai-skills:shell-script-reviewer | bash/zsh/fish bugs and security: injection, temp files, credentials, PATH | ShellCheck and shfmt as ground truth, a 110-line security checklist | very good for bash libraries | 2, 2026-10-22 | MPL-2.0 | 3 small shell scripts; Bash scoped to shellcheck, shfmt, git diff, find |
| AgriciDaniel/pya | full static audit, agent and MCP risks, scored A-F | parallel specialists, verifier, scripts | broad, not bash-specific | 335, 2026-10-23 | MIT | python scripts; offline unless `--online`; prints an advert footer (a paid community) after each audit: content injected into output |
| athola/claude-night-market:shell-review | shell correctness and safety | progress items, shellcheck | good for bash, part of a large plugin | 361, 2026-12-22 | MIT | a module of a playbook skill, not standalone |
| OWASP agent-security-audit play | as above, the full play | | | | CC-BY-4.0 | the web serves the play the skill omits |
| philoserf bash-audit | listed by three directories | | | | | gone: the repo no longer has it (stale directories) |

No SKILL.md read asked to be followed against the person, asked for secrets or opened the network
unasked. Two notes: pya's footer advertises in the audit's output; Anthropic's plugin sends usage
counts through Claude Code's telemetry. The directory "Anthropic-Cybersecurity-Skills"
(mukul975, 42 results in phase 1) is not Anthropic's, by its own README: a misleading name.

### Our side

ponytail-audit (`.agents/skills/ponytail-audit`) is a whole-repo quality audit: it
names security holes and "missing checks on input" but has no trust-boundary method, no
threat model and no shell or config-merge checks. The gaps for anfs-m1y4f are exactly those: a
deny list matched against command words (bypass by `env`, `command`, `git -C x push`, aliases), a
merge where only the machine may loosen, YAML from cloned repos read by bash. Claude Code's own
built-in `/security-review` exists too; neither search named it.

### Comparison

- psm only: the Cloudflare and Anthropic skills (the web's lists predate or skip them), Trail of
  Bits' fp-check, OWASP's skill addresses, Sentry; install counts.
- Web only: rikdc shell-script-reviewer, pya (`npx skills find pya` ranks it 4th under unrelated
  names), superagent authz-security; athola shell-review only on a 17th query (`shell script
  review`); skills.sh's per-skill audits (Gen Agent
  Trust Hub, Snyk); Snyk's curated list; the OWASP play.
- Overlap: the reputable tier (Trail of Bits, OWASP, OpenAI, Sentry).
- Time: npx 16 queries in about 28 s machine time, then reading; the web about the same in
  searches, more in fetching pages, but each page already summarises.
- Quality: npx's ranking is install counts, and the counts are gamed: repos with generated names
  (`sable101/vitest-tdd-kit`, `runtimeacorn14660/...-kit`) carry 4-11k installs, identical across
  their skills; `authorization` returns `lark-shared` (1M) in its top 15; `code audit` opens with
  web design and animation skills; every query stops at 100 results without saying so; OpenAI's
  threat-model skill comes back as a dozen copies; trailofbits `insecure-defaults` is listed but
  gone. The web's results are fewer, curated, with dates and audit verdicts, and as stale in
  places (bash-audit).

psm itself: no bug found. `psm -h` and `ppm path anfs/psm` work; psm has no README (AGENTS.md
only) and no search, a missing feature.

### psm improvements (each one line)

1. `psm search <words>`: `npx skills find` non-interactive, with `--json`.
2. Each result with its description (the SKILL.md front matter).
3. Each result with its repo's stars, last push and licence (GitHub API).
4. Each result with skills.sh's audit verdicts (Trust Hub, Snyk), when listed.
5. Copies collapsed: one row per SKILL.md content, its copies counted.
6. Install-count anomalies flagged (a new owner, identical counts across a repo's skills).
7. The cut at 100 results said.
8. Results checked against the repo's HEAD: a skill gone is said, not offered.
9. `psm show <address>` for a skill not installed: its SKILL.md and file list, read only.
10. The person's sources and the space's skills searched too (ponytail-audit, cnfs-audit).

### Risks

Trail of Bits' CC-BY-SA-4.0 is share-alike: running is fine, lifting text into our
skills carries the licence. The Cloudflare skill is large and its full audit costs 50-150 agents:
use diff mode only. claude-security ties the run to Claude Code (fine for a run, not for a skill
of ours). Every skill reads the branch: the branch is ours, so injection risk is low.

**Needs the person:**

1. Run Cloudflare's security-audit in diff review mode on the anfs-m1y4f branch, with a
   THREAT-MODEL.md drafted first (its threat-model mode, or OpenAI's skill), stating the four
   layers and that only the machine may loosen? Recommendation: yes.
2. Run Trail of Bits' sharp-edges on the policy schema, the merge and the CLI? Recommendation:
   yes.
3. Use rikdc's shell-script-reviewer security checklist (MPL-2.0) as a reference for the bash
   libraries, read, not installed? Options: read it; install the skill; skip. Recommendation:
   read it.
4. File the psm search item (improvements 1-3, 7, 9 first)? Recommendation: yes.
5. Install through psm only once 4 lands, or now through `psm install
   cloudflare/security-audit-skill:security-audit trailofbits/skills:sharp-edges`?
   Recommendation: now; they are reputable and the run is soon.

### Follow-ups proposed (not filed)

- plan, agents (or the skills unit): `psm search` with descriptions, repo facts and audits.
- task, agents: a THREAT-MODEL.md for the policy, beside anfs-m1y4f's Security page.

### Sources (read 2026-12-22)

github.com/cloudflare/security-audit-skill,
github.com/trailofbits/skills, github.com/anthropics/claude-plugins-official
(plugins/claude-security), github.com/getsentry/skills, github.com/openai/skills,
github.com/OWASP/secure-agent-playbook, github.com/superagent-ai/skills,
github.com/rikdc/ai-skills, github.com/AgriciDaniel/pya, github.com/athola/claude-night-market,
github.com/anthropics/skills (no security skill),
snyk.io/articles/top-claude-skills-cybersecurity-hacking-vulnerability-scanning (2026-03-30),
skills.sh/getsentry/sentry-skills/security-review/security/agent-trust-hub, the GitHub API.
