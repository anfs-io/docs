---
type: item
id: anfs-etut4
title: "The skills CLI from Homebrew, called directly: no npx, no registry lookup per call"
kind: task
state: done
unit_id: toolkit-api
created_at: "2026-12-24T10:02:13+08:00"
closed_at: "2026-12-24T10:02:15+08:00"
generated: {by: claude-code, at: "2026-12-24T09:40:41+08:00"}
---

# The skills CLI from Homebrew, called directly: no npx, no registry lookup per call

The person's go (2026-12-25): stop running the skills CLI through npx. `lib/anfs/skill.sh` ran
`npx --yes "skills@${ANFS_SKILLS_CLI_VERSION:-latest}"`, the setting set nowhere, so every call
asked the npm registry what latest is, and the version could change under us.

## Log

### 2026-12-24

- state: draft → done (claude-code)

- Built (claude-code, 2026-12-24), merged to kernel main (ff), not pushed: kernel 7b57cd32.
  - **Declared**: `brew: [skills]` (macOS and Linux) in `packages/psm/package.yml` and
    `packages/wsm/package.yml`, Homebrew core's `skills` formula, 1.12.2 (the version npx's cache
    held), which brings node. Not mise's `npm:` backend as asked: anfs-k61py took mise out of the
    kernel (anfs needs no mise; bats itself moved to Homebrew's bats-core), and kernel packages
    can't depend on `anfs/mise` (extensions). Homebrew holds no exact pin: the version is the
    formula's, moved only by an upgrade (`ppm upgrade`, or `brew upgrade` by hand). psm no longer
    depends on `anfs/node` (it was only for npx); node's description is just "Node.js from
    Homebrew".
  - **The call**: `anfs_skill_cli` runs `"$ANFS_SKILL_BIN" <args>` (with `-g`, or in the scope's
    directory), `ANFS_SKILL_BIN` resolved once per process by `anfs_skill_require` (`type -P
    skills`; not exported). Missing: "the skills CLI is not installed: ppm install psm" (`wsm`
    under wsm), 1; psm exits 69, wsm warns once and skips a space's skills, `anfs bug check` says it
    in its skill row, the ui's `unknown` status says `ppm install psm`.
  - **No npx fallback, and `ANFS_SKILLS_CLI_VERSION` is gone**: nothing in production, so one way
    to run it; a fallback would bring back the per-call registry lookup and the moving version.
    `npx` stays the name of how such a skill is installed (the record's `how`, `psm ls`): data,
    not the call.
  - **Tests**: core `skill.bats`, `report.bats`; psm `skills.bats`, `scope.bats`; wsm
    `skills.bats`, `move.bats` stub `skills` and put an `npx` on PATH that fails and logs; the
    tests check it never ran (and that a missing `skills` gives the install command). 141 run,
    140 pass; `scope.bats` "ls: inside an organisation's folder" fails on main as well (not this
    change). `anfs tool check` psm wsm core node: no new fail (psm's description shortened to 79,
    node's quoted). `tests/layering.sh` and `tests/ownership.sh` exit 0.
  - **Timings** (this Mac, loaded by other jobs; old and new checkouts side by side): the CLI call
    alone (`skills list --json` in the anfs space) 1572 ms by npx, 315 ms direct (median of 5).
    `wsm --time show anfs` 936/924 ms before, 938/908 after (median of 5, two rounds): show
    starts the CLI's list behind its git statuses (c99a70bd), so its own step barely moves;
    wall clock 1095 to 1048 ms (median of 9, interleaved). `psm ls` 291-295 ms either way: it
    runs no CLI here (no npx-installed skills recorded). The wsm bench's fixtures declare no
    skills, so its `wsm show` rows don't change.
  - **Installed here**: `ppm install -y psm wsm` (0.51.0 to 0.52.0-dev.1): `brew install skills`
    1.12.2 at `/opt/homebrew/bin/skills` (node 26.15.1_2 was there already), recorded by ppm for
    anfs/psm and anfs/wsm (`ppm software list`: skills current brew). The npx cache
    (`~/.npm/_npx`) is left as it was.
  - Seen on the way: the skills CLI skips `extensions/skills/domain-modeling/SKILL.md` ("YAML
    parse error: Nested mappings are not allowed in compact mappings", its unquoted
    `description:`), so the CLI's list never shows that skill.
