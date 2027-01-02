---
type: document
kind: findings
created_at: "2026-12-17T17:44:42+08:00"
---

# anfs-vkaq: inventory of the vocabulary (2026-12-17)

Counts of the words the decision changes, before the code's rename. Docs: counted after this
item's docs commits (what is left is history or quotes code). Code: read only, `git grep`, lines.

## Docs repo (`~/spaces/anfs-dev/docs`): matches (files)

| Term | top-level docs | units | items (open) | items (done/dropped: history) | notes | reviews | adr | dev-process | reports | MIGRATION.md (history) |
|---|---|---|---|---|---|---|---|---|---|---|
| resource(s) | 7 (1) | 34 (10) | 51 (25) | 154 (55) | 15 (6) | 0 (0) | 0 (0) | 0 (0) | 1 (1) | 20 (1) |
| catalog(ue) | 7 (5) | 37 (9) | 75 (29) | 208 (42) | 10 (3) | 0 (0) | 0 (0) | 0 (0) | 1 (1) | 0 (0) |
| definition(s) | 24 (5) | 67 (16) | 56 (24) | 200 (56) | 20 (5) | 0 (0) | 1 (1) | 1 (1) | 0 (0) | 7 (1) |
| kind(s) (prose; `kind:` front matter excluded) | 22 (7) | 73 (17) | 114 (46) | 303 (85) | 45 (11) | 0 (0) | 0 (0) | 2 (2) | 3 (2) | 3 (1) |
| source(s) | 105 (9) | 367 (37) | 674 (124) | 2132 (246) | 122 (20) | 7 (1) | 4 (1) | 23 (4) | 19 (4) | 37 (1) |
| records/shqle1y94k-catalog.md / plan resources/NN | 0 (0) | 4 (3) | 7 (6) | 16 (9) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 17 (1) |
| machines/images | 1 (1) | 25 (6) | 13 (10) | 45 (13) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) | 0 (0) |

**Renamed** (commit 818760b): 30 lines rewritten in 10 files, 13 files touched with the notes: `records/g3hz3eprph-stacks.md` (11: objective, intro,
"Keys are the kinds", the stack as anfs's own kind, the record), `records/88snwjneq8-cli.md` (2: `anfs <kind>`),
`records/n4ok7gfm9t-dev-source.md` (2), `records/ovmz8pig8d-linker.md` (2), `records/c9i1rv24or-profiles.md` (1), `records/shqle1y94k-catalog.md`
(objective, intro, D1), `COMMANDS.md` (3, the ISO line now "entries"), `ROADMAP-apps.md` (2),
`records/bfnmcr3byf-machine-images.readme.md` (1, ISO entries). **Notes added** where the old word or an old
decision matters: `records/g3hz3eprph-stacks.md`, `records/ebotqd2g6g-ovm.md`, `records/bfnmcr3byf-machine-images.md` (images under
`machines/` reversed), `records/bun5cbg3a6-container-images.md` (same), `records/mgjj62c0y0-deploy.md` (`resources/` vs its
`targets/`/`deployments/`).

**Left as history or quotes** (not changed):

- Done and dropped items, their logs, `MIGRATION.md`, `reports/`, `notes/` (ppm's meaning (2) in
  `records/xw2cq1oji8-dev-debug.md`; anfs-dev's hooks' "resource" in `records/roi3zadogj-dev-speed/*`).
- Dated decisions and plan tables: `records/shqle1y94k-catalog.md`'s "Decided (2026-12-13/14/15)" and its
  recommendations, `records/g3hz3eprph-stacks.md`'s plan 03 row, `records/ebotqd2g6g-ovm.md` ("vault-as-resource"),
  `records/5lzols7sd3-wsm-spaces.md:19`, ROADMAP.md's done lines (130, 204, 339-341).
- Quotes of core AGENTS.md: ROADMAP.md:300 ("first column the resource"), changed with slice (a).
- "the resources review", "a resources plan", `records/shqle1y94k-catalog.md`: the unit's name (12 files
  link it), until the unit is renamed (Needs the person 4).
- Open items (25 files, 51 matches): specs in flight, left to their owners; ppm's meaning (2) in
  anfs-8uxg, anfs-8f6o (slice (b) renames them); umbrella in anfs-6iad, anfs-xkgt, anfs-ys52,
  anfs-sj57, anfs-604g; hardware "Resources:" in anfs-whxu, anfs-i7wc (another meaning, stays).
- `machines/images` (25 in units, 13 in open items): paths of today's code; they change with
  slice (c), not before.
- `catalog`: CHORUS.md and AGENT-NATIVE.md use "the event catalog" (the bus's, stays qualified);
  chorus's "feature catalog" and the website's "catalog" layer stay; `records/v2w88ouq21-config.md`'s
  "catalogue" (pcm's merged containers) already means the catalog.
- CHORUS.md, AGENT-NATIVE.md and the docs' README.md had no umbrella "resource" to rename.

## Code (read only): core, stack, anfs-dev, the UI

"resource(s)", by meaning, lines:

| Repo / area | (1) umbrella | (2) ppm declared | (3) tofu / cloud | `resources/NN` plan refs | other | total |
|---|---|---|---|---|---|---|
| core AGENTS.md | 40 | 23 | 0 | 5 | 0 | 68 |
| core packages/psm/AGENTS.md | 0 | 0 | 0 | 3 | 0 | 3 |
| core code (sh, bats) | ~135 | ~67 | 0 | 13 | 2 (podman `.Resources.Memory`) | ~217 |
| core README.md, skills, stacks | 3 | 0 | 0 | 2 | 1 | 6 |
| core UI (`containers/ui`) | 12 | 0 | 0 | 0 | 0 | 12 |
| stack AGENTS.md | 0 | 0 | 0 | 0 | 0 | 0 |
| stack code | 0 | 0 | 11 tofu + 4 OTel | 1 | 4 | 20 |
| stack docs, READMEs | 1 | 0 | 0 | 0 | 2 | 3 |
| stack UI (chorus/ui) | 0 | 0 | 0 | 0 | 2 | 2 |
| anfs-dev AGENTS.md | 7 | 0 | 0 | 0 | 0 | 7 |
| anfs-dev code (hooks, bats) | 39 | 0 | 0 | 0 | 0 | 39 |
| anfs-dev READMEs | 3 | 0 | 0 | 0 | 0 | 3 |

**(1) the umbrella, identifiers** (slice (f) unless noted): `stack_resources()`,
`stack_record_resources()` (`core/packages/anfs/home/.local/lib/anfs/stacks.sh:182,246`); the
stack record's `resources: [{kind, resource, from, before}]` (`stacks.sh:286-290`, read at 247,
348; `rename.sh:334-335`); `anfs show`'s `RESOURCE` column and `--json` key `resource`
(`bin/anfs:194`); `src show`'s `counts{}:Resources` (`sources.sh:406`); "Installed N of M
resources" (`stacks.sh:582,600,603`); `anfs <resource>` (core AGENTS.md 2221); "Moving a
resource between sources" (AGENTS.md 3675, `move.sh`); the UI's `kinds.rb` comments (10-20, 82,
105-106: "lists that are not of a source's resources", `sourced: false`); anfs-dev's hooks
`meta_resource()`, `meta_resources()` (`packages/dev/home/.config/git/ppm-hooks/lib/package-meta.sh:23,41`),
`META_KINDS`, "every resource needs its manifest", `versions: <resource> <version>`.
core AGENTS.md lines: 17, 22, 32, 45-48, 61, 75 (`KIND RESOURCE DECLARED ACTUAL FROM`), 79, 85,
103-104, 148-151, 162, 293, 563, 1258, 1966, 1979-1982, 2006-2007, 2124, 2221, 2304, 3434, 3440,
3675-3744, 3911-3933. anfs-dev AGENTS.md: 28, 38-41, 80-81, 118.

**(2) ppm's declared resources, identifiers** (slice (b)): `ppm_resource_<key>`,
`ppm_resource_<key>_remove` (`core/packages/ppm/home/.local/lib/ppm/installer.sh:590,615`),
`_install_declared_resources`, `_remove_declared_resources` (`installer.sh:584,609`),
`meta_add_resource`, `meta_resources`, `meta_resource_keys` (`packages.sh:421,431,440`),
`PPM_CORE_KEYS` (`packages.sh:272`), the tracker's `resources:` (`packages.sh:337,340`, `by.sh:41`;
a tracker without `version` is a seed), `ppm show --json`'s `resources` and "Resources (<key>)"
(`packages.sh:680,796`), `anfs` `rename.sh` 19, 238-253 and `detail.sh` 20, 26; tests
`records.bats` 143-152, `extensions.bats` 36, 44, `check.bats:182`, `callbacks.bats:146`,
`categories.bats:131`, `backup.bats:266`, `list.bats:198`, `detail.bats` 43, 74. core AGENTS.md:
185, 214, 228, 1619, 1736-1766 ("Declared Resources"), 2061, 2067, 2118, 2258, 3221, 3438,
3751, 3947-3948. **No package.yml in the three repos uses a declared key**; the one handler is a
test stub (`ppm_resource_greeting`); `implode.sh:14`'s "wsm resource handler" is stale.
`meta_resources` exists twice with two meanings: core ppm's (2) and anfs-dev's hooks' (1).

**(3) Terraform's**: stack cim only (`kinds/{modules/cloud-vm,telemetry,vyos}/*.tf`,
`sh/tofu.sh:200` `resource_changes`, `tests/cim.bats`); OpenTelemetry's "resource attributes"
(`kinds/telemetry`, `containers/telemetry/README.md`) is a fourth, foreign meaning: stays.

**"catalog"**: core ~461 lines, stack ~160, anfs-dev 0.
- `anfs_catalog` (`resolve.sh:30,95-96`; called by pcm `sources.sh:13`, pmm `sources.sh:21`,
  `image-sources.sh:16`; `resolve.bats` 212-247; AGENTS.md 571, 2375, 3928): already the catalog.
- pcm's and pmm's "the catalog" (a source's definitions vs a project's file: pcm `project.sh`,
  `sources.sh`, `commands.sh:14-15` "-a: the catalog too"; pmm `project.sh`, `sources.sh`,
  `image-sources.sh`, `settings.sh`, `registry.sh:367-369`; AGENTS.md 316-323, 669-701): fits.
- **The ISO catalog collides**: `iso catalog ls|show|add|rm|update`, `anfs_iso_catalogs`,
  `_anfs_iso_catalog_*`, `cmd_catalog_*` (core `packages/anfs/home/.local/lib/anfs/iso.sh` 177
  lines, `bin/iso`, `iso.bats` 108); pmm's image validation, stack AGENTS.md 14, 63-67, ventoy,
  cim's `media`. Needs the person 5.
- chorus's feature catalogs (stack `packages/chorus`: FORMAT.md 2.7, `catalog_*` functions, the
  ui's `Views::Items::Catalog`): another word's qualified use; stays.

**"definition"**: core 483 lines, nearly all the umbrella sense already (`resolve.sh` "a
definition's directory", `sources.sh:400` "definitions of each kind a source holds", AGENTS.md
64, the pcm and pmm skills); stack 62 (pcm's container definitions); anfs-dev 6. No rename.

**"kind"**: the umbrella in `STACK_KINDS`, `STACK_BUILD_KINDS`, `STACK_CLAIM_KINDS`
(`stacks.sh:35-38`, packages skills containers machines), `ANFS_SRC_KIND`, `ANFS_SRC_KDIRS`
(`resolve.sh:56,75`), the UI's `Anfs::Kind`/`KINDS` (`kinds.rb:31,91`: list pages, `sources` and
`repos` among them, so not exactly kinds of definition), anfs-dev's `META_KINDS`. Other kinds,
foreign and staying: `PMM_NET_KINDS`, `ANFS_INTERACTION_KINDS`, `PPM_UP_KIND`, `PPM_SW_KIND`,
`CLI_KIND`, chorus's item and report kinds, cim's `kinds/` (tofu modules) and `CIM_DEVICE_KINDS`,
`VSM_KINDS`. cim's `kinds/` will read oddly beside a `resources/` kind: slice (e).

**"source"**: core ~3897 lines (~188 the shell's `source`), stack ~1141 (~108), anfs-dev ~247
(~10). Other meanings: the shell builtin, chorus's "source" (a project's docs root, FORMAT.md),
`iso src`. No change.

**The UI** is `core/containers/ui/` (Ruby, Phlex): pages Sources, Stacks, Packages, Containers,
Images, Machines, Spaces, Repositories, Skills (`kinds.rb:91`); no Resources or Catalog page;
`views/overview.rb:166` "Sources and what they provide". stack's `packages/chorus/ui/` is a plugin.

## `machines/images` (slice (c))

| Repo | Images on disk | References |
|---|---|---|
| core | `debian-13`, `debian-13-netinst`, `fedora-44`, `fedora-44-netinst` | 83: AGENTS.md 10 (12, 26, 476, 718, 722, 784-785, 1386, 1450, 2376), `skills/pmm-images` 4, code 13, tests 56 |
| stack | `app-host`, `rails-dev`, `solana-dev` (and `machines/sizes.yml`) | 1 (`docs/pdt.md:20`) |
| anfs-dev | `anfs-dev`, `anfs-test-macos` (and machine `anfs-test-macos/`), fixture `packages/dev/tests/fixtures/acme/machines/images/hello` | 19: AGENTS.md 4, hooks 5, `hooks.bats` 9, fixture README 1 |

Code that reads it: pmm `image-sources.sh:9,16,73` (`anfs_catalog machines/images image.yml`,
`image new --source`), `completion.sh:63,69`, `commands.sh:117`, `topics.sh:216`,
`.config/sh/20-tools/pmm.sh:16` (`pmm image cd`), `PMM_IMAGES_HOME` =
`~/.config/pmm/machines/images` (tests `helper.bash:63`, `e2e:33`, `e2e-cloud-init:30`), `anfs
src show`'s `counts.images` (`sources.sh:494`), comments in `resolve.sh` 6, 32, 48 and
`paths.sh:78`; anfs-dev's `META_KINDS` (`"machines/images:image.yml"`). A source's provides is
computed from `GITSRC_DIRS` (`sources.sh:242,1402-1405`, `anfs_tool_dir` in `paths.sh:79`: one dir
per tool), so images report as `machines` today; no manifest file. Tests: pmm
`image-sources.bats` 27, `image-build.bats` 10, `sources.bats` 5, `image-transfer.bats` 4, and
others; anfs `cd.bats` 2, `sources.bats` 1; anfs-dev `hooks.bats` 9.

## cim's Ansible and tofu (slices (d), (e))

`stack/packages/cloud-infrastructure-manager/home/.local/lib/cim/ansible/`: `ansible.cfg`,
`requirements.txt`, `requirements.yml`; roles `address`, `backplane`, `bootstrap`, `media`,
`update`; playbooks `cluster.yml`, `enroll.yml`, `host-verify.yml`, `media.yml`, `site.yml`,
`update.yml`, `verify.yml`, `group_vars/pikvm.yml`; runner `sh/ansible.sh`. tofu (OpenTofu,
`mise x opentofu@$CIM_PIN_TOFU`): `sh/tofu.sh`, `sh/cmd/layered.sh`, `sh/cmd/site.sh:258`,
`sh/entries.sh`, `sh/setup.sh`, `bin/cim`, `skel/site/site.yml`, modules in `kinds/`.

pmm provisioners: dispatch by the step's extension in `core/packages/pmm/home/.local/lib/pmm/provision.sh`
(`prov_ext` 37, `prov_bin` 44-50: `~/.config/pmm/provisioners/<ext>` then the shipped dir;
verbs `check`, `fingerprint`, `run`). Shipped: `sh`, `anfs` only; steps on disk: 7 `.sh`, 3
`.anfs`, no `.yml`. core AGENTS.md 886-895 and `skills/pmm-images/SKILL.md` 205-217 describe a
yml one as a stack package; `stack/packages/ansible` installs Ansible (mise) but no provisioner.
