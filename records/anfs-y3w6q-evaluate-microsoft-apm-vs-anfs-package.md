---
type: item
id: anfs-y3w6q
title: "Evaluate: Microsoft APM vs anfs package, psm and the harness adapters (gaps, lift, incorporate)"
kind: plan
state: draft
unit_id: shqle1y94k
needs: person
name: thermos
created_at: "2026-12-21T18:11:06+08:00"
generated: {by: claude-code, at: "2026-12-21T18:09:30+08:00"}
---

# Evaluate: Microsoft APM vs anfs package, psm and the harness adapters (gaps, lift, incorporate)

## Spec

The person, 2026-12-21: "Evaluate Microsoft's APM, the Agent Package Manager
(https://github.com/microsoft/APM, docs https://microsoft.github.io/apm/ ...) against anfs ...
Compare it with: the anfs package format and `anfs package` ...; psm (skills ...); stack's agent
harness packages ... and the layering rule that core names no harness ...; sources (`anfs src`),
versions and lockfiles if any. Questions to answer: what APM installs ... and for which runtimes;
its manifest and lockfile; how it resolves and pins ...; how it writes into each harness's
folders; what we can lift ...; whether to adopt, integrate ... or ignore; any clash with our names
or concepts."

Focus: gaps, lift, incorporate (adopt or integrate). Detail, numbers and sources:
[the research](anfs-y3w6q-evaluate-microsoft-apm-vs-anfs-package.research.md).

## Plan

**Verdict.** Nothing to adopt: APM is a project-scoped, team-and-CI installer of agent context
(skills, instructions, prompts, agents, commands, hooks, MCP and LSP servers, plugins) into 15
harnesses, and anfs's installer is a machine and space installer of every kind of resource,
with live links from sources; APM replaces neither `anfs package`/ppm nor psm. It is serious and
moving fast (Apache-2.0, 1.0.0 on 2026-12-18, an open spec, OpenAPM 1.0.0, JFrog and EPAM on the
maintainer roster), and it is the best public reference for three things we lack: a lockfile with
a pinned commit and per-file hashes, a per-harness deployment matrix kept as data, and a drift
check. Lift those three, let the two coexist in a space (wsm steps around APM's files as it does
around `skills-lock.json`), and our sources' `skills/<name>/SKILL.md` already reads as an APM
skill collection, so publishing needs no `apm.yml`. The name: `anfs package` was already kept
off `apm` (anfs-vlxf0); `target`, `profile`, `runtime` and `policy` mean other things there.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
| --- | --- | --- | --- | --- | --- |
| Whole tool vs `anfs package`/ppm | agent primitives into a repo; Python CLI | every kind, onto a machine (ppm, anfs-vlxf0) | not a goal (theirs) | ignore as a replacement | different job: they install context, not tools |
| Skills install | git, marketplaces, registries; copies into each harness folder | psm: source skills linked live, npx copies (catalog, anfs-6jk9) | small | lift (hashes, scan) | our live-link model is better for our own sources |
| Lockfile | `apm.lock.yaml`: commit, per-file sha256, deployed files, `--frozen` | psm record (ref, npx `version` unverified, anfs-zfmk); sources follow a branch or `ref:` | medium | lift | a space's outside skills are unpinned and unverified |
| Resolve and pin | `owner/repo#ref`, semver ranges over tags; registries (experimental), Artifactory proxy | `anfs src` `ref:` (tag or branch); `pins.sh` for binaries | small | lift the semver-over-tags rule; watch registries | registries are behind a flag in 1.0.0 |
| Per-harness writes | targets matrix: folders and conventions per primitive per harness | `meta.skills.{user,project}` in stack's harness packages (harnesses, agm) | medium | lift the shape, not the code | it is what stack's adapters need to declare |
| Instructions compile | `apm compile`: AGENTS.md, CLAUDE.md importing `@AGENTS.md` | harnesses drop-ins (claude.d), anfs-q3tl | small | lift | the same answer anfs-q3tl reached |
| MCP servers | `dependencies.mcp`, written per harness | none | medium | watch | no anfs item asks for it yet |
| Hooks | merged into each harness's settings, matchers translated | stack/claude merges settings.d (harnesses) | small | ignore | agm owns it; ours is per harness by design |
| Drift and audit | `apm audit`, hidden-Unicode scan, org policy file | none for skills | medium | lift scan and drift; watch policy | a copy edited or poisoned goes unseen |
| Personal scope | `install -g`, `profile` (pilot, skills only) | psm user scope, stacks' `skills:` | none | ignore | ours is broader |
| Publishing | git repo, `apm pack`, marketplace.json, `apm publish` | sources are git repos | none | integrate (document) | `apm install anfs-io/stack --skill x` should work as is |

**Ideas to lift**

1. **A skills lock for a space**: for each outside skill `space.yml` `skills:` names, the
   resolved commit and a sha256 per file, with a `--frozen` install that fails on a mismatch
   (catalog, beside anfs-8uxg's record; supersedes anfs-zfmk's guess at npx's key).
2. **A content hash in psm's record** for every copy (npx), and a `moved`-like `edited` state
   in `psm ls` when the copy no longer matches (catalog).
3. **A hidden-Unicode scan** of every outside skill before it is linked or copied: their 36
   ranges, a block on critical ones (catalog, psm and wsm).
4. **The per-harness matrix as `meta:` data** in stack's harness packages: folders for
   instructions, commands, agents, hooks, MCP beside `meta.skills` (harnesses/agm; core
   defines the keys, stack fills them, the layering rule holds).
5. **Semver ranges over a source's tags** for `anfs src` `ref:` (`^0.50`), resolved once and
   recorded (catalog; anfs-lje1i's stable channel).
6. **Generated files marked**: their `.gitattributes` block for deployed files is a cheap way to
   keep links and copies out of reviews (wsm-spaces).

**Our distinct ground**: one toolkit for every kind of resource (packages, containers,
machines, skills, spaces, stacks); sources with priority, layering and `from:`; live links, so an
edit in a source is everywhere at once; `by:` claims and removal from the record; stacks with a
record; local-first, no hosted registry. **Behind**: reproducibility of outside content (no lock,
no hashes), MCP server config, a written matrix of each harness's folders, an install-time scan.

**Risks**: maturity is high but the cadence is heavy (10 releases in three weeks, a lockfile at
version 4): anything we read from their files can move. Bus factor: the lead maintainer wrote 97
of the last 100 commits (API). Python 3.11 and an `llm` dependency, if ever installed. Registries
are experimental. Their deployed-files model (committed copies) clashes with our live links and
`.git/info/exclude`: one folder written by both would fight. Unsure: whether `apm install` of an
anfs source's skill works unchanged (from their docs, not tried).

**Needs the person:**

1. **Adopt APM as anfs's installer or as psm's engine?** Options: adopt; a psm backend beside
   npx; neither. Recommendation: neither; APM installs context into a repo, ours installs a
   machine and spaces, and psm's live links are the better model for our own sources.
2. **Let a space use APM beside wsm?** wsm steps around `apm.yml`, `apm.lock.yaml`,
   `apm_modules/` and the files its lockfile lists, as it does around `skills-lock.json`.
   Recommendation: yes, a plan in wsm-spaces when a space first wants it, not before.
3. **Lift a skills lock (ideas 1-2)?** Recommendation: yes; one plan in catalog with anfs-8uxg:
   commit plus per-file sha256 for outside skills, `--frozen`, an `edited` state; anfs-zfmk folds
   into it.
4. **Lift the hidden-Unicode scan (idea 3)?** Recommendation: yes, a task in catalog for psm and
   wsm, blocking on critical findings.
5. **Declare each harness's folders as `meta:` data (idea 4)?** Recommendation: yes, through
   the drop-in plan (harnesses); use APM's targets matrix as the reference for the facts,
   ideas only, no code (their docs are CC-BY-4.0, the code Apache-2.0: either would allow it).
6. **MCP servers**: anfs installs none today. Options: a drop-in kind in the harness contract;
   leave it to APM or the harnesses; not now. Recommendation: not now; watch.
7. **Semver ranges for `anfs src` `ref:` (idea 5)?** Recommendation: yes, with anfs-lje1i's
   releases, not on its own.
8. **Say APM-compatible?** Document that a source's `skills/` installs with `apm install
   <repo> --skill <name>` once tried by hand; no `apm.yml` in our sources. Recommendation: yes,
   after one manual check.
9. **Follow APM in the news item?** Recommendation: yes (line below).

**Follow-ups proposed** (not filed):

- plan, catalog: a skills lock for spaces and psm (commit, file hashes, `--frozen`, `edited`).
- task, catalog: hidden-Unicode scan of outside skills in psm and wsm.
- plan, harnesses: per-harness folders as `meta:` keys, APM's matrix as reference.
- plan, wsm-spaces: coexist with APM in a space (when asked for).
- task, catalog: try `apm install anfs-io/stack --skill ux-design` in a scratch repo and document.

**Follow** (for anfs-pu32): "follow microsoft/apm: the cross-harness installer of agent context;
watch its registries (experimental), OpenAPM's lockfile versions and the targets matrix."

**Sources** (read 2026-12-21): https://github.com/microsoft/APM (a shallow clone: README,
LICENSE, LICENSING.md, GOVERNANCE.md, MAINTAINERS.md, apm.yml, apm.lock.yaml, docs/), the GitHub
API (repo, releases, contributors, commits), https://microsoft.github.io/apm/ and its
llms-full.txt (checked present; read from the repo's docs/ instead), https://pypi.org/project/apm-cli/.
The full list, per page: the research.
