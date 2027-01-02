---
type: document
id: anfs-b9br6
title: Report, technical
created_at: "2026-12-15T15:04:52+08:00"
kind: report
---

# Report, technical

**Period: 15 Dec 2026, 13:05 → 15 Dec 2026, 15:02 (+08)**

## Needs you

1. **wsm → psm `--by space:<id>`** waits for you. It was found today and is ROADMAP's Now step 3. (`BACKLOG.md`)
2. **macOS 27 base image**: build it by hand before machines/09. (`units/machines/09-cloud-init/plan.md`, `units/machines/02-review/plan.md`)
3. **The workflow package's name**: still chorus open question 6. The report plan now lives under it. (`records/cqcsqv8hpd-workflow.md`, `records/mwuwe6que9-chorus.md`)
4. **apex: `ovm validate`** gives 254 findings in 257 documents. Decide whether to fix the documents or loosen `required:`. (`BACKLOG.md`)
5. **Open, for later**:
   - remote-agents/02: seven questions with recommendations, for when it resumes (`units/remote-agents/02-tailnet-ui/plan.md`).
   - The out-of-scope items: the tenant layer, kinds' output contracts, sites on… (`BACKLOG.md`, the entry is cut off in the facts).

## Done

**Chorus decision 20: the base runs nothing; the bus is the chorus stack's** (core cce5b7b 45d2316, stack af71f22, docs 7fd9b64 507e748; anfs 0.28.0, stacks/system 0.2.0 → 0.2.1, pcm 0.13.0 → 0.14.0, nats 0.2.0, anfsd 0.5.0, stacks/chorus 0.1.0)
- **The base is `core/system` 0.2.0**: the toolkit and the skills, with no container and no service. `core/ui` is out of it, and `install.sh` installs only the base. This removes the cause of setup/07's "partial" fresh install (core/ui mounting a file only core/nats makes).
- **Scaling up is `stack/stacks/chorus` 0.1.0**: `stacks: [core/system]`, core/nats and core/anfsd (the bus), core/ui running, and stack/chorus. It lives in stack because core can name nothing of the stack source.
- **Breaking: the bus is not in the base.**
  - `lib/anfs/bus.sh` moved to core/nats's `~/.local/lib/anfs.d/nats/bus.sh`.
  - `anfs bus`, `agents` and `inbox` exist only with core/anfsd. In the base, `anfs bus` is unknown.
  - `anfs events validate` exits 69 naming `anfs install chorus`.
- `stacks.sh`: when a stack's manifest no longer declares a container or machine, the next install lets go of it. It is left as it is and dropped from the record. This is how the chorus stack takes over core/system's old core/ui.
- **pcm 0.14.0: `container.yml` `depends:`** lists the host packages a service needs, under the dependency rule.
  - `pcm up`, `install` and `run` have ppm install them first (`--by container:<id>`), before validate. If that install fails, nothing starts.
  - `pcm remove` and `implode` let go of them, and `pcm show` lists them.
  - The code is in `lib/pcm/packages.sh`.
- **Reversed within the period (with you)**: pcm 0.13.0's optional `x-pcm.mounts` `source:` and ui 0.4.0's "Bus off" are gone. Only core/ui used them, and a mount that silently disappears hides a broken dependency.
- **ui 0.5.0** `depends: [nats, anfsd]`, and the reader-password mount is required again.
  - A missing reader file shows "Bus broken": `ppm install -r core/nats`, then `pcm down ui && pcm up ui`.
  - An unreachable bus points to `anfs bus status`.
  - `records/mwuwe6que9-chorus.md` replaced "The dashboard runs without the bus".
- The report plan moved from chorus/09 to workflow/01 (`records/cqcsqv8hpd-workflow.md`, a placeholder). A report is the workflow's job and needs no bus.
- Updated: DELIVERABLE M2 and M7, ROADMAP, COMMANDS.md and `records/4s0uotm6r0-setup.md` (onboarding may ask about scaling up).
- Left (BACKLOG):
  - Dispatch and the inbox still ship in core/anfsd; moving them to stack/chorus is chorus/05.
  - anfsd's first start with history; a pre-existing anfsd test failure.
  - Dropped packages' claims.
  - On Linux, the ui cannot reach NATS, and notify is open.
  - events validate; report wait.
  - ppm/anfs install of a lone container is not a route.
  - The ui is gone in the nested box.
  - pcm show's packages, as written.

**setup/07: `install.sh --sources DIR`** (core 73fe8e0, anfs-dev e16c6c6, docs d7b02ff; anfs 0.26.0, pcm 0.12.1, dev 0.1.24)
- `--sources DIR` (or `ANFS_INSTALL_SOURCES`) links each source it would clone from `DIR/<alias>`. When piped, the bootstrap libraries come from `DIR/core`. No `user.list` is written.
- A source whose directory is a link is never cloned or pulled (`gitsrc_linked`): not by `src update`, the automatic update or `src ssh`. So a local `--repo` is not pulled either. `src list` shows the link's path.
- dev 0.1.24: the round trips and `ppm container|vm install` run `install.sh --sources /src` with nothing pre-linked. The round trips add the other mounted sources with `anfs src add` + `anfs src update`.
- pcm 0.12.1 documents `PCM_FILE` in pcm.env, which fixes `settings.bats` 3 failing on main.
- The plan was reviewed against machines/06-08 and the cleanup; it is done, with `log.md`, and ROADMAP step 4 is updated.

**anfs 0.27.0: `anfs src show`; `src list` shows sync state** (core 33e3f28, docs 42d6481)
- Asked for after a lead agent ran `git fetch; git rev-list --count` per repo because `anfs src ls` could not answer.
- `src show <source>` gives:
  - URL, path and link target;
  - branch, upstream, ahead/behind and last fetch;
  - changes, last commit, provides and counts per kind.
  - Its `--json` is typed.
- `src list` is `SOURCE STATUS BRANCH AHEAD BEHIND FETCHED` in 80 columns. The other keys are in `--json`/`--columns`, and none was removed.
- `--fetch` fetches without pulling. A failed fetch is a warning and exit 1.
- `repo.sh` has state, fetch and last-commit helpers. `detail.sh` gains the `key#` number shape.
- Rule (AGENTS.md, the anfs-tool skill): inspect anfs state with its own tools; a gap goes to BACKLOG.

**nvim 0.1.10: avante built from source** (stack 405d08a)
- The v0.5.0 prebuilt macOS libraries link nix's libiconv, so off nix `require("avante_templates")` fails.
- It now uses `build = "make"` with `depends: rust`. make and a C toolchain come from the OS.

**Installed on this Mac** (events, 13:56):
- core/anfs 0.27.0 (from 0.16.3), core/ppm 0.11.2 (from 0.7.1), stack/vsm 0.8.0, stack/bitwarden 0.3.0.
- The later anfs 0.28.0, pcm 0.13.0/0.14.0, nats, anfsd and stacks have no install event in the period.

## Decided (design)

- **DELIVERABLE.md, agreed with you** (docs d2505b3 cc8e5b4): the ANFS 1.0 sentence and milestones M1-M8, all in 1.0. cim and ctm go to ANFS 1.1.

## Reviewed (notes, no code)

- `records/anfs-z1p4t-report-technical-2026-12-15.md` and `records/anfs-5cij3-summary-2026-12-15.md`: sample reports written by hand to shape `chorus report`, with the period as their first line (docs 4dcdce1 14c2849).
- workflow/01 (then chorus/09-report): plan draft covering three reports, the period, facts gathered without AI and then the narrative, a no-internals check, and delivery (docs 03fcaf0).

## Running

No unmerged branches. workflow/01 (the report) is a draft plan.

## Next

workflow/01 (the report); machines/09 after the macOS 27 image, then machines/10 with you present.
