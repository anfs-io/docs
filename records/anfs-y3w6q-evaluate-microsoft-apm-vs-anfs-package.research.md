---
type: document
kind: research
created_at: "2026-12-21T18:11:06+08:00"
description: "APM is a mature Apache-2.0 git-based installer of agent primitives across 15 harnesses; anfs keeps its own installer, lifts APM's lockfile, hashes and per-harness matrix, and lets the two coexist"
generated: {by: claude-code, at: "2026-12-21T18:09:34+08:00"}
---

# Research: Evaluate: Microsoft APM vs anfs package, psm and the harness adapters (gaps, lift, incorporate)

For [anfs-y3w6q](anfs-y3w6q-evaluate-microsoft-apm-vs-anfs-package.md).

Baseline: no earlier evaluation of APM in this store (grep of items/ and notes/ for `apm`,
"agent package manager"); anfs-vlxf0 names it only to keep `anfs package` off the name `apm`.
Nearest earlier work: anfs-6jk9 (psm's skills model), anfs-tq2dn (the definition standard),
anfs-8uxg (install state), anfs-zfmk (npx's unverified version), the harnesses unit (drop-ins).

## What APM is

- **What**: "ship and govern AI agent context". A CLI (`apm`, Python >= 3.11, PyPI `apm-cli`
  1.0.0, also install.sh/install.ps1) that reads `apm.yml`, resolves packages from git (GitHub,
  GHE, Azure DevOps, GitLab, Bitbucket, local paths) or marketplaces or REST registries, writes
  `apm.lock.yaml`, and deploys each primitive in the format each harness reads. It does not run
  the agent ("install plane", not "runtime plane"), except `apm run` and the experimental `apm
  runtime` (copilot, codex, llm, gemini CLIs).
- **Primitives**: skills (SKILL.md folders), instructions, prompts, agents, commands, hooks, MCP
  servers, LSP servers, plugins (Claude `plugin.json`, Agent Plugins, Codex bundles).
- **Harnesses (targets)**, stable: copilot, claude, grok-build, cursor, codex, gemini,
  antigravity, opencode, windsurf, kiro, pi, intellij (MCP), agent-skills (`.agents/` only),
  hermes, grok-bot; experimental: copilot-cowork, copilot-app, grok-cloud, openclaw. Picked by
  `--target`, then `targets:` in apm.yml, then detection (`.claude/` or CLAUDE.md for claude,
  and so on); no harness found is a hard stop.
- **Per-harness writes** (docs `reference/targets-matrix.md`): claude gets `.claude/skills/<n>/`,
  `.claude/agents/<n>.md`, `.claude/commands/<n>.md`, path-scoped instructions in
  `.claude/rules/`, always-on ones compiled into AGENTS.md with a CLAUDE.md that imports
  `@AGENTS.md`, hooks merged into `.claude/settings.json` (unknown events dropped with a
  warning), MCP in `.mcp.json`. Copilot, Cursor, OpenCode, Gemini, Codex, Pi and others share
  `.agents/skills/` ("skills convergence"); Claude, Kiro and Grok Build keep their own. Copilot
  hooks get Claude tool-name matchers translated (`Bash` -> `bash|powershell`). User scope
  (`-g`) writes `~/.claude/`, `~/.copilot/`, `~/.agents/skills/`.
- **Committed output**: the deployed files are meant to be committed (like `go generate`), with a
  `.gitattributes` block marking them generated; `apm_modules/` is gitignored; a personal harness
  goes to `.git/info/exclude`. Edited deployed files: kept, warned, `apm audit` reports drift,
  `install --frozen` fails, `apm export-patch` turns the edit into a patch.
- **Manifest** `apm.yml`: `name version description author license targets type scripts includes
  policy registries marketplaces default_host`, `dependencies: {apm, mcp, lsp}`,
  `devDependencies`, `compilation`. A dependency: `owner/repo[/path][#ref]`, a URL, a local path,
  `name@marketplace`, or an object (`git path ref alias type allow_insecure skills targets`).
  `ref` is a branch, tag, SHA, or a semver range over the repo's tags (`v{version}`,
  `{name}--v{version}`, `{name}-v{version}`).
- **Lockfile** `apm.lock.yaml` (`lockfile_version: '4'`): per dependency `repo_url`,
  `resolved_ref`, `resolved_commit` (40-char, always for git), `constraint`/`resolved_tag`,
  `depth`, `resolved_by` (transitive parent), `package_type`, `skill_subset`, `target_subset`,
  `deployed_files`, `deployed_file_hashes` (sha256, CRLF-normalised), `content_hash`,
  `exec_status` (hook/executable approval), registry rows `resolved_url` + `resolved_hash`.
  `install` reuses pins; `install --frozen` installs only what is locked; `update` moves pins.
- **Registries**: REST (their Registry HTTP API; JFrog/Artifactory named), behind `apm
  experimental enable registries` in 1.0.0; a default registry reroutes shorthand deps. Separately
  `PROXY_REGISTRY_URL`/`PROXY_REGISTRY_ONLY` route git downloads through an Artifactory remote,
  and `apm pack` bundles for offline installs.
- **Governance**: `apm-policy.yml` in the org's `.github` repo (allowed sources, required
  packages, whether hooks/MCP may deploy), `apm audit --ci`, `apm approve`/`deny` for
  executables, a hidden-Unicode scan (36 ranges, mid-file BOMs) at install, compile, pack, audit.
  No malware or semantic scan (their security page says so).
- **Personal**: `apm install -g` (home folder), `apm profile` (pilot: skills only, one checkout).
- **Spec**: OpenAPM 1.0.0 (Apache-2.0), immutable, with a conformance suite; the CLI attests v0.1
  until 1.0.1.

## Maturity and who is behind it (GitHub API, 2026-12-21)

- Licence: Apache-2.0 for code, primitives and the OpenAPM spec; CC-BY-4.0 for doc prose
  (LICENSING.md). Copy with the notice; ideas need nothing.
- Created 2025-09-18; 4,633 stars, 480 forks, 318 open issues; 177 contributors (anon included).
- Releases: v1.0.0 2026-12-18, v0.42.0 12-15, v0.41.0 12-15, v0.40.3 12-14, ... ten from
  2026-11-30 to 2026-12-18.
- Commits since 2026-09-22: the API's paging says 18,711 (*unsure*: far above what the release
  pace suggests; perhaps automation). Of the latest 100, 97 by the lead maintainer.
- Maintainers: Microsoft (lead), EPAM Systems, JFrog (registry public API). Maintainer-led
  governance. No hosted service, no pricing.

## Mapping onto ours

| APM | Ours |
| --- | --- |
| package (a git repo or folder) | a definition in a source (anfs-tq2dn); a source is a git repo (`anfs src`) |
| `apm install` | `anfs package` / ppm (tools onto a machine), psm (skills), wsm (a space's skills) |
| `apm.yml` dependencies | `space.yml` `skills:`, a stack's `skills:` / `packages:`; `package.yml` `depends:` |
| `apm.lock.yaml` | none; psm's record holds `ref` (a source's commit) or npx's version (anfs-zfmk) |
| `#ref`, semver over tags | `anfs src` `ref:` (tag or branch, no range); `pins.sh` (binaries, sha256) |
| targets matrix | stack's harness packages' `meta.agent`, `meta.skills.{user,project}`; harnesses unit |
| `apm compile` (AGENTS.md, CLAUDE.md -> `@AGENTS.md`) | harnesses drop-ins (claude.d), anfs-q3tl |
| hooks merge | stack/claude's settings.d merge, chorus |
| MCP / LSP deps | none |
| policy, audit, Unicode scan | approvals in space.yml (a different plane: runs, not installs); no install-time scan |
| `-g`, profile | psm user scope; stacks in the person's source |
| marketplace, registry | sources and the catalog; anfs-ujoh1 (a curated catalog) |

Layering holds for every lift: core would define keys (`meta:` folders, a lock's shape), stack's
harness packages would provide each harness's values; nothing in core names a harness.

## Names

- `apm`: Microsoft's (and once Atom's); anfs-vlxf0 already kept `anfs package`.
- `target`: theirs is a harness; ours (`anfs install -t`) is a host.
- `profile`: theirs a personal skill set per checkout; ours the profiles unit (a host's roles).
- `runtime`: theirs an AI CLI; ours the anfs-dev/runtime repo.
- `harness`, `package`, `hooks`, `marketplace`: the same sense, or near.
- `policy`: theirs governs installs; our approvals govern runs.

## Sources (read 2026-12-21)

- https://github.com/microsoft/APM (shallow clone: README.md, LICENSE, LICENSING.md,
  GOVERNANCE.md, MAINTAINERS.md, pyproject.toml, apm.yml, apm.lock.yaml)
- docs/src/content/docs (rendered at https://microsoft.github.io/apm/): concepts/how-apm-works,
  reference/targets-matrix, manifest-schema, lockfile-spec, registries, package-types,
  cli/runtime, cli/profile, enterprise/registry-proxy, enterprise/security, about/compared,
  getting-started/coming-from, consumer/personal-setup, specs/openapm-v1.0.0
- https://microsoft.github.io/apm/llms-full.txt (present, 4 MB; the repo's docs read instead)
- https://api.github.com/repos/microsoft/APM, /releases, /contributors, /commits
- https://pypi.org/pypi/apm-cli/json
- Ours: core AGENTS.md (Layering, Stacks, Records, Definitions, psm, wsm), core/packages/ppm
  README, core/packages/anfs lib sources.sh and pins.sh, stack/packages/{claude,opencode,pi,
  hermes,antigravity}/package.yml, space.yml, records/cwsm3qeznf-harnesses.md, anfs-vlxf0, anfs-6jk9,
  anfs-tq2dn, anfs-zfmk, anfs-q3tl
