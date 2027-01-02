---
type: item
id: anfs-gvlp
title: "Run the ponytail-audit skill on core, then stack, from the anfs-dev space"
kind: task
state: draft
needs: 
repo_names: [anfs]
name: kale
unit_id: 1pu9rakntj
created_at: "2026-12-17T15:05:30+08:00"
generated: {by: claude-code, at: "2026-12-17T15:05:29+08:00"}
---

# Run the ponytail-audit skill on core, then stack, from the anfs-dev space

## Spec

The person, 2026-12-17: declare the ponytail audit skill (skills.sh: `dietrichgebert/ponytail:ponytail-audit`, about 81k installs) in a space that has anfs core and stack in it, then run the audit on core, then on stack. Evaluate the result before anything goes on the backlog.

## The skill, read before running

`DietrichGebert/ponytail` at c018488 (2026-12-14), read in a scratch clone, not installed from it.
What `npx skills add` installs of it is one file, `skills/ponytail-audit/SKILL.md` (5.4 KB; the
installed copy is byte-identical). It is a prompt only: map the repo, look for bugs, risks, scale,
missing tests, speed and lean, check each finding has a concrete case, report up to 20 ranked
findings in plain English ("One-shot report, changes no code"). It ships no script, makes no
network call, sends no telemetry and writes nothing; it reads only the repo it is pointed at. The
rest of the repo (hooks, the statusline, the "band" board, benchmarks, other agents' plugin files)
is the ponytail plugin's and is not installed by a skill install. The only network and telemetry
in the path is the skills CLI itself (`npx skills@latest`, anfs-rrmp), run with
`DISABLE_TELEMETRY=1`. Safe to run: yes.

## Done

- Declared in the anfs-dev space's `space.yml` (`wsm path -s anfs-dev`: the anfs-dev source's
  `spaces/space.yml`), as `- repo: DietrichGebert/ponytail` / `skills: [ponytail-audit]` (the form
  cnfs's appwork space uses). The anfs-dev source is governed by agm's guard (then `chorus`'s),
  so the commit is on the branch `anfs-gvlp-ponytail-audit` (417689b) of
  `~/.local/share/anfs/sources/anfs-dev`, not merged, not pushed; the clone is back on main.
- `DISABLE_TELEMETRY=1 wsm skill install anfs-dev` (run with the branch checked out): landed at
  `~/spaces/anfs-dev/.agents/skills/ponytail-audit/`, linked from `.claude/skills/ponytail-audit`,
  recorded in `skills-lock.json` (commit c018488). With the clone back on main, `wsm skill ls` no
  longer lists it (main does not declare it) but the files stay.
- The audit, read-only, on core (c737635) then stack (6f34edd): nothing in either was edited, run
  or committed. Reports: [audit-core](anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-core.md),
  [audit-stack](anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-stack.md). The auditing agent
  was told to read AGENTS.md first and to list what it left out as deliberate; the skill itself
  only asks for the README.

## Evaluation

Ten findings (4 core, 6 stack), each checked against the code afterwards: all ten are real, none
is wrong. One duplicates an open item (core 3, the unpinned skills CLI and its telemetry:
anfs-rrmp). Twelve candidates the agent dropped itself as deliberate per AGENTS.md, units or items
(listed in the reports). Noise: 0 of 10 false, 1 of 10 a duplicate; 3 of 10 are minor (lean or
nice to have). Depth is the limit: about a third of each repo was read (wsm, psm, pmm,
`chorus lint` (now `dsm lint`), cim are "not checked"), so a clean run is no clean bill.

Real findings, ranked:

core
1. `anfs implode` `rm -rf`s the source clones with no check for unpushed or uncommitted work
   (`-y` skips even the prompt); job worktrees lose their `.git` with them.
2. `anfs work new`'s hand-written lock breaks a stale lock without a guard: two waiters can both
   take it and get the same job number, ports and TMPDIR; `anfs_lock` already does it right.
3. `anfs_repo_clone` and `anfs_repo_update` run git without `GIT_TERMINAL_PROMPT=0`
   (`anfs_repo_fetch` has it): a private https source can hang an install at a password prompt.
4. (anfs-rrmp) `skills@latest`, telemetry on.

stack
1. stack/ssh appends `Include config.d/*.conf`: after a trailing `Host` block it applies to that
   host only, and earlier `Host *` lines beat it; cim, pmm and 1Password's ssh config silently do
   nothing. Its test asserts the broken position.
2. stack/nfs overwrites `/etc/exports` without a backup, uses bare `sudo` (blocks unattended), has
   no remove hook, and names example files it does not ship.
3. git onboarding and `git account` read `GH_TOKEN` only, while the shell's `gh` prefers
   `GH__GH_TOKEN`: "not signed in" with gh working. The two helpers are copies.
4. Small: bash's post_remove restores the oldest backup; `_omz_checkout`/`_omb_checkout` copies;
   tmux's tpm unpinned and unquoted.

Proposed items (not filed):
- bug, core, P1: implode refuses while a source clone is dirty or ahead (core 1).
- bug, core, P2: `anfs work new` uses `anfs_lock` (core 2).
- bug, core, P3: `GIT_TERMINAL_PROMPT=0` on clone and update (core 3).
- bug, stack, P1: stack/ssh puts the Include line first (stack 1).
- bug, stack, P2: stack/nfs: `_system_sudo`, a backup, remove hooks, the file names (stack 2).
- bug, stack, P3: one gh-token helper that follows fnox's prefix rule (stack 3).
- idea, stack, P4: the three small ones (stack 4), as one item.

Recommendation: keep it declared. It is a prompt with no code, it found two real must-fix bugs
per repo in minutes, and its "concrete case or no finding" rule kept the noise near zero. Its
value is in how deep the agent goes, so run it per package (wsm, psm, pmm, dsm) rather than
per repo for what this pass did not read.

**Was needed from the person (decided below):**
1. Merge the branch `anfs-gvlp-ponytail-audit` of the anfs-dev source (417689b, the `skills:`
   line) into main, so the space declares what is installed; or drop it and `wsm skill remove`?
2. Which of the seven proposed items to file (and at which priority)?
3. Run it again per package on what was not read (wsm, psm, pmm, dsm lint, cim)?

**Decided:** the person, 2026-12-17: merge the skills: branch; file all seven proposed items (anfs-b142 anfs-x5mg anfs-aw87 anfs-7lsd anfs-g4nx anfs-dzje anfs-aj0e); re-run it package by package, core then stack (anfs-2ois).
