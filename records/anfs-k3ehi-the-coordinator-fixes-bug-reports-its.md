---
type: item
id: anfs-k3ehi
title: "The coordinator fixes bug reports: its tools, its instructions, the bug-fix skill's brief"
kind: task
state: done
unit_id: 4oxn1ouk65
created_at: "2026-12-24T02:38:11+08:00"
closed_at: "2026-12-24T12:54:28+08:00"
generated: {by: claude-code, at: "2026-12-24T02:36:24+08:00"}
---

# The coordinator fixes bug reports: its tools, its instructions, the bug-fix skill's brief

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s
recommendations 3 and 4 (§3 "What the coordinator needs to do the report flow itself"), and the
migration's step 11.2, following the person's Decided of 2026-12-24 (recommendation 4 revised).

What: the coordinator does the report flow itself. Woken by anfsd with `report.created`, it
dispatches a subagent with the `bug-fix` skill's brief, records the work with dsm, and lands it
with the tools. `anfs/coordinator`'s definition gets §3's tools and the instructions for a report;
its wake is unchanged.

- The skill is `bug-fix`, portable, named for what it does (no "anfs"): reproduce minimally in a
  temp HOME, fix with a test, run the suite, commit on the job's branch, the four verdicts. It
  ships in the extensions catalog (anfs-io/stack, layer agents-extensions) beside the other
  workflow skills (the audits), installed into a space by `space.yml`'s `skills:`. An
  organisation's specifics (its suites, its docs) stay in its own AGENTS.md, which the skill
  points to. Its text is taken from `prompts/report-created.md`.
- When it lands, the research's prompt file (`spaces/prompts/report-created.md`, `prompt_file:`)
  and anfsd's footer (`supervise.Footer`) go.
- The person's proof: one real report end to end in their session at the space's root, with
  today's tools (`agm work`, `anfs inbox ask merge --job`, `anfs bug close`).

Why: anfsd is the bus (the first Decided): the bug-fix flow is legacy from its first build, and
the work belongs to the coordinator and the tools.

## The proof: a runbook for the person

Asked (answered below): one real report, end to end, in your session at the space's root. Nothing
below was filed or started by an agent.

The bug: anfs-ugff, `ppm upgrade` marks a cask failed when `brew upgrade` exited 0 (kernel,
`distro/lib/ppm/upgrade.sh`: what `brew outdated` still lists after the batch counts as failed,
whatever brew's exit). Small, in one file, still there on main (83f0589), and reproduced with a
stubbed brew in a temp HOME, as `packages/ppm/tests/upgrade.bats` already does.

Before: a new Claude Code session at the root (`wsm cd anfs`, then `claude`), started after
`wsm install anfs` linked `bug-fix` into the space, so it loads the skill; `wsm lease holder
coordinator` names it. This Mac's `ANFS_REPORT_TO` is the anfs docs store (`anfs config get
ANFS_REPORT_TO`: `~/.local/share/anfs/spaces/anfs/docs/BACKLOG.md`, set once: anfs-6o1zb's
question), so a report filed here is the store's item and wakes this space's coordinator. anfsd
up (`anfs bus status`): its sink commits the report's item. The fix rules are off, so no event
run starts.

1. File it, from a second terminal inside the space.

   ```bash
   cd ~/.local/share/anfs/spaces/anfs
   anfs bug new --package anfs/ppm \
     --title "ppm upgrade marks a cask failed when brew upgrade exited 0" \
     --expected "a cask brew upgraded with exit 0 is upgraded, with a note when brew outdated still lists it (anfs-ugff)" \
     --actual "orca 1.4.240 -> 1.4.310 on Sapphire, 2026-12-16: failed ... brew upgrade exited 0; ppm upgrade exit 1" \
     --steps "brew stubbed: upgrade --cask orca exits 0, outdated --cask still lists orca; ppm upgrade"
   ```

   You see: the id (`r-20261224-<n>`); a new bug item in `dsm list --kind=bug` (`report:` the id),
   made by `new` itself; `report.created`'s data names it (`item`, anfs-6o1zb).
2. The coordinator wakes with `report.created` (your root session's next input). It reads the
   report, finds anfs-ugff, and says `<id>: fixing it in job fix-<id>`; then `agm work new
   fix-<id> kernel` (`agm work ls` shows it).
3. Its subagent (an Agent call in that session): a brew stub in the job's TMPDIR, a test in
   `packages/ppm/tests/upgrade.bats`, the fix, the changed suite
   (`packages/core/tests/all --changed main --rerun --no-timing`, its last line quoted), a
   commit on `fix-<id>` naming the report, and `VERDICT: fixed: ...`. Another verdict is a
   result too: what the coordinator does with it is the skill's Part 1, step 5.
4. The coordinator checks: the commits, the suite run once more in the job, a line in the
   report item's Log; then `anfs inbox ask merge --job fix-<id>`.
5. You: `anfs inbox` (STEP merge), `anfs inbox show <request> --diff`, `anfs inbox approve
   <request>` (`merged kernel <a>..<b> (fast-forward)`). ppm runs from the source: no install.
6. The coordinator, woken by the approval's events (or told by you, "merged"): `anfs bug close
   <id> --commit <b> --source anfs/kernel`, `dsm state anfs-ugff done --note ...`, `agm work rm
   fix-<id>`, and one line to you.
7. Check: `anfs bug status <id>` is `available`; the report's item is done; `agm run ls` shows
   no event run; push is yours (`anfs source push`).

Not woken: `wsm event ls --type report.created` in the space (none: the report went elsewhere,
`anfs config get ANFS_REPORT_TO`), `wsm lease holder coordinator` (another session holds it).

## Log

### 2026-12-24

- state: draft → done (claude-code)

- Built (claude-code, 2026-12-24), merged to main, not pushed: extensions 952287a (the skill
  `skills/bug-fix/SKILL.md`, two parts: the coordinator's steps and the subagent's brief from
  `prompts/report-created.md`; anfs/coordinator: Agent, Edit, Write, `agm work`, git add and
  commit, `dsm`, `anfs bug show|note|close`, `agm work merge` for when it exists, the skill, and
  on report.created the bug-fix skill in its instructions), anfs/anfs e381c9e (`skills:` gets
  `anfs/bug-fix`; the space's AGENTS.md: a report is the coordinator's, where a fix's suite is),
  kernel 31ce042d (Testing: "A fix's suite", the changed set in the job; the reference lists the
  extensions' skills). `wsm install anfs` linked `bug-fix` into the space (`.claude/skills`,
  `.agents/skills`: 2 links made). `spaces/prompts/` stays: anfsd reads `prompt_file:` when it
  parses the rules, the disabled ones too (runtime `space.go`); anfs-fz216 removes both.
  Tests: agents.bats 4/4 on main; psm install of `anfs/bug-fix` in a temp HOME linked it; `wsm
  validate` ok and `wsm skill show anfs/bug-fix` resolved it, on a temp copy; the kernel's
  changed set 161 passed, 11 failed, all in files that do not read the two docs and fail the
  same on main (settings.bats 1-2 and cd.bats 9-10 rerun there: same failures). The proof's
  runbook above, anfs-ugff its bug.
- The runbook's step 1 files with the machine's `ANFS_REPORT_TO`, no longer one set for the command
  (claude-code, 2026-12-24): anfs-6o1zb's item in `report.created` (kernel c70167c8) and the
  sink's commit in the kernel (anfs-zf3vi); the machine's value pointing at the anfs docs store is
  anfs-6o1zb's question, in Before.

**Decided:** (the person, 2026-12-25) the proof through `anfs bug` and `ANFS_REPORT_TO` is
skipped: `anfs bug` is being retired into `agm message` (anfs-iwpr3, anfs-tu6kr), and the bug-fix
skill is proven when a report arrives as a message instead. The runbook above is kept for that
proof, its first step rewritten then.

**Decided:** (the person, 2026-12-25) closed: the skill and brief are in place, the proof skipped (decided earlier); agm message (anfs-iwpr3) starts now.
