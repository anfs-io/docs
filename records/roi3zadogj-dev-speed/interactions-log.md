# Log: interactions (collecting candidates for multi-agent, multi-layer interactions)

2026-10-24. Job `interactions`, plan [interactions.md](interactions.md) sections 1 and 2; repos core, docs; branch `interactions`, not pushed. Section 3 (the seed) is the coordinator's, after the merge.

## What was built

- **`anfs interaction note --kind K --layers A,B --what T [--why T] [--cost T] [--rot R] [--link REF]...`** (core `lib/anfs/interaction.sh`, sourced by `anfs`): one JSON line appended to `${XDG_STATE_HOME:-~/.local/state}/anfs/interactions/<YYYY-MM>.jsonl` (UTC month), one `cat >>` (O_APPEND), at most 4096 bytes (more refused, exit 1). Members: `at` (UTC, ms), `id` (UUIDv7, `anfs_uuid7`), `space`, `spacepath`, `role`, `actor`, `session` (`CLAUDE_CODE_SESSION_ID`), `kind`, `layers` (array), `what`, `why`, `cost`, `rot`, `links` (array); empty ones left out. Prints `noted <id> in <file>`; `--json` the record.
- **Where from**: resolved as `anfs_emit` resolves an event's space (which is how `anfs report`'s events get theirs): `ANFS_SPACE`, else the nearest `space.yml` at or above the current directory, else the host scope (no space members); a space with no id gives `spacepath` only. `role` is `ANFS_AS`'s role part, `actor` events.sh's detection (`claude:<8 of session>` in Claude Code).
- **Checks** (64): `--kind` one of ask, dialogue, relay, workaround, other; `--layers` comma-separated names `[a-z0-9][a-z0-9._-]*`, at least one; `--rot` high, medium, low; text one line, UTF-8, no control character (events.sh's `_anfs_ev_text_ok`).
- **In a dispatched run** (`ANFS_RUN` set): the line is printed to stdout, a warning, nothing written, exit 0.
- **`anfs interaction list|ls [--since WHEN] [--kind K] [--layer L] [--json]`**: `AT SPACE KIND LAYERS ROT WHAT`, newest last (month files in name order, each in append order), then `N candidates` on a terminal only (as the inbox's footer). SPACE is the space path, else its id, else `host`, with ` as <role>`. `--since` as `events ls` takes it: its parse is now `anfs_events_since` in events.sh. `--json` is the records as written, an array. Lines that are not records are skipped.
- **Completion** for `--kind` and `--rot`.
- **The skill `skills/anfs-interactions`** (core, beside `anfs-bug-report`): loads on the six triggers of the plan; says to note one line, honest about cost and ROT, then carry on (changes nothing, asks nobody, no approval, no telling the person); not for bugs `anfs report` handles, not twice a session; the kinds explained; `ls` to check before noting; the seed's cases as examples.
- **Docs**: core AGENTS.md (a section "Interaction candidates: anfs interaction", STATE's table, the layout and tests lists, the skills line), core README and `packages/anfs/README.md`, docs COMMANDS.md (a section and two reference rows).
- **Tests**: `packages/anfs/tests/interaction.bats` (10 tests: the checks, the line outside and inside a space, ANFS_SPACE, a space with no id, a bad ANFS_AS, the run case, the size limit, `--json`, list's table, footer, filters and `--json`, completion); every state path under the test HOME, `XDG_*` and `WSM_SPACES_HOME` set, run variables unset. registry.bats: the new header among the lists that are not of a resource.

## Decisions

1. **`anfs interaction` lives in anfs itself** (`lib/anfs/interaction.sh`), not an `anfs-<name>` package command: it is beside `anfs report` and uses events.sh's space, actor and id directly.
2. **The space as an event's**, since `anfs report` resolves nothing itself for the caller: its events go through `anfs_emit`. The role only comes from `ANFS_AS`; an interactive session without it has no role recorded.
3. **No dedup in `note`**: "not twice in a session" is the skill's rule; the file is append-only.
4. **The SPACE cell shows ` as <role>`** like `events ls`'s BY, not a separate ROLE column (the plan's columns kept).

## Commits (branch interactions, not pushed)

| Repo | Commit | What |
| --- | --- | --- |
| core | `a4b3e99` | events.sh: `anfs_events_since` |
| core | `1b6fdf2` | `anfs interaction` note and list; interaction.bats |
| core | `155b912` | AGENTS.md, anfs README |
| core | `03e437a` | `skills/anfs-interactions`; README |
| core | `f73bb6a` | registry.bats: the list's header |
| docs | `9d78b5a` | COMMANDS.md |

## Tests

`packages/anfs/tests/all` at the end: `901 passed, 0 failed, 64 files (pmm and pcm off), 8 at a time, 112s`. A run before the registry.bats fix had rpc.bats's "refused: not a toolkit tool..." fail once (line count), which passed alone four times and in the final run: flaky under load, unrelated.

## After the merge

- Install the skill on the host: `psm install core/anfs-interactions` (after `anfs src update core` brings the merge); `anfs` itself is live through the `~/.local/lib/anfs` link.
- The seed (plan section 3), then `anfs interaction ls`.
