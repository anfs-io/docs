---
status: complete
summary: Steps 1-4 and 6 built. A source's skills are linked live by psm (user scope) and wsm (a space), everything else goes through npx, and psm records who asked. Step 5 (package skills) was not built.
started_at: 2026-12-14
completed_at: 2026-12-14
deviations: psm's record holds the user scope only, because wsm keeps recording nothing. install takes an `add` alias and `--stack`. list takes a `status` alias. The dashboard's Skills panel was changed too. Status is done, not verified: step 5 is out of scope, the dashboard specs were not run, and questions are open below.
---

## In the repos

Both repos were changed in worktrees under `~/work/skills-live-{core,stack}`, then fast-forward
merged into `main`. core was rebased onto `c2ab284` first, because machines/03 landed meanwhile.
The worktrees and branches are removed. Nothing was pushed.

**core** (`c2ab284..0a4e568`)
- `829c137` anfs 0.4.0:
  - `lib/anfs/skill.sh` gets what psm and wsm share:
    - `anfs_skill_parse`:
      - `<source>/<name>` or a bare name (the highest-priority source's) is a link.
      - `owner/repo[:skill]` and URLs go to npx.
      - Interception: an npx address whose repo URL is in the source lists, or whose `:skill` a
        source has, is linked instead.
      - A lower source's skill of the same name is `shadowed`.
    - `anfs_skill_folders` reads `meta.skills.{user,project}` from installed packages.
    - `anfs_skill_agent_folders` does the same for one agent id.
    - `anfs_skill_places` / `_link` / `_link_state` / `_unlink_dir` link a skill's whole
      directory, relative. A folder that is, or links to, `.agents/skills` gets no second link.
  - `stacks.sh` runs `psm install -y --stack` and `psm remove -y --stack`.
  - `report check` judges a linked `anfs-bug-report` by its links, with no npx.
- `2434d00` psm 0.2.0:
  - It is rewritten around a record, `$PSM_STATE_HOME/skills.yml`: address, name, how
    (link|npx), scope, dir|repo, `by: [stack, hand]` and installed_at.
  - `install` (alias `add`) installs; `--stack` marks a stack's claim, and without it the claim
    is by hand.
  - `remove` drops one claim and removes the skill only when nobody else asks.
  - `list` (aliases `ls`, `status`) gives ok, partial, missing, replaced, missing src, waiting or
    unknown. `--all` adds the source skills that are not installed, and the shadowed ones.
  - `sync` puts every recorded skill in place. `update` is npx update, then sync.
  - `prune` removes dead links and npx skills that are not recorded.
  - `agents rm` also unlinks from the harness's own folder.
  - Gone: the `repo` group and reading `~/.config/psm/*.yml`. A leftover config is reported,
    not read. `example.yml` is now the migration note.
  - `psm install <source>/` stays.
- `4e83eb2` wsm 0.15.0:
  - A string entry in `space.yml` `skills:` is an address:
    - A source's skill is linked at `.agents/skills/<name>` and in each harness's project folder.
    - When the space's directory is inside a git repository, the links are added to that
      repository's `.git/info/exclude`.
    - Anything else goes to npx in the space, as before. `{repo, skills}` maps still work.
  - `remove` and `skill rm` take away the links and their exclude lines, dangling links
    included.
  - An npx copy that the space's lock names gives way to the link. Anything else in the way
    fails and is left alone.
  - `__agents_rm` unlinks a removed harness's project folder.
  - `skill ls` shows the linked skills.
  - `anfs_skill_parse` keeps wsm's `ANFS_SRC_NAMES`/`_DIRS` intact.
- `8899151` ui 0.3.4: the Skills panel reads psm's new list (skill, how, by). Its action is
  `install <skill>` for a partial, missing or replaced skill (it was `sync <config>`).
- `0a4e568` AGENTS.md:
  - A new section, "psm: skills".
  - wsm's `skills:` is described as above.
  - `meta.skills` is documented in the package.yml section.
  - The psm/wsm list tables are updated. The `psm repo` examples are gone.

**stack** (`08fb028..91404d7`)
- `91404d7` claude 0.1.6, opencode 0.2.1, pi 0.1.5: each declares `meta.skills` beside
  `meta.agent`:
  - claude: `~/.claude/skills` and `.claude/skills`.
  - opencode and pi: `~/.agents/skills` and `.agents/skills`. They read the shared folder
    themselves, so they get no extra link.
- AGENTS.md "Harness adapters" says so.

## Harnesses: do they follow a linked skill directory?

- **Claude Code.** It reads `~/.claude/skills` (user scope) and `.claude/skills` (project scope,
  from the start directory up to the repository root).
  - User scope: yes, a linked folder works. On this Mac `~/.claude/skills` is itself a link to
    `~/.agents/skills`, and every skill there loads in sessions (this one included).
  - A per-skill link (`<folder>/<name> -> dir`) was not run here; the evidence is indirect. npx
    itself makes exactly that link for Claude Code at project scope:
    `~/spaces/anfs-dev/.claude/skills/grill-with-docs -> ../../.agents/skills/grill-with-docs`.
  - **To confirm after applying:** link `stack/chorus-hello` (the probe skill) and say "hello
    world" in a fresh session.
- **pi.**
  - It reads `~/.pi/agent/skills`, `~/.agents/skills`, `.pi/skills` and `.agents/skills`
    (project folders from the cwd up to the repository root).
  - It follows symlinked skill directories and dedupes them by canonical path (pi's
    docs/skills.md, and CHANGELOG entries #304, #3417, #3818).
  - Yes in both scopes, from its documentation.
- **opencode** (2.5.1).
  - Read from the strings of its binary: config discovery takes `~/.claude` and `~/.agents`
    globally, and `.claude`, `.agents` and `.opencode` walking up from the cwd. Paths are
    resolved with realPath.
  - Its docs were not available offline. It reads the shared folder in both scopes, so the link
    in `.agents/skills` is the one it sees.
  - Following a linked directory: likely (realPath), not verified.

## Tests

Each run was `timeout 300 bats <file> </dev/null`, in a temp HOME with every XDG directory inside
it and npx stubbed. All passed:

| File | Result |
| --- | --- |
| `packages/anfs/tests/skill.bats` | 11/11, 3 new: parse and interception; link, state and unlink in both scopes with the shared folder once; agent_folders |
| `packages/psm/tests/skills.bats` | 19/19. It replaces `sources.bats` (the repo and config tests are gone with the feature) |
| `packages/wsm/tests/skills.bats` | 25/25, 8 new |
| `packages/anfs/tests/report.bats` | 43/43, 1 new: a linked skill |
| `packages/anfs/tests/stacks.bats` | 35/35, 1 new: remove passes `--stack` |
| `packages/anfs/tests/registry.bats` | 69/69, run again after the rebase |
| `packages/wsm/tests/install.bats` | 29/29 |
| `packages/wsm/tests/links.bats` | 16/16 |
| `packages/wsm/tests/manage.bats` | 36/36 |

Not run: the dashboard's RSpec (`containers/ui/spec/app_spec.rb`, updated). Its gems are not
installed on this host, and nothing was installed.

## Open questions

1. **Who asks for core's tool skills until step 5?** Before, every source's skills went to
   every agent without anyone asking. Now nothing is installed unless asked:
   - A fresh host gets no `anfs-bug-report`, `anfs-interactions`, `pcm-containers` or
     `pmm-images`.
   - Recommended until package skills exist: `core/system`'s `stack.yml` lists `skills:
     [core/anfs-bug-report, core/anfs-interactions]` (the toolkit's own), and pcm-containers and
     pmm-images wait for step 5.
   - Not done here: it changes what `install.sh` does on every host.
2. **psm's record holds the user scope only.** The plan says the record holds "scope (user, or
   the directory)" and "who asked (... a space ...)". wsm still records nothing: its links and
   `skills-lock.json` are its state, as before, and wsm does not need psm. Recording a space's
   skills in psm's record would make wsm call psm (or share the file). Keep it as built, or
   change that? *Answered 2026-12-15: change it, with chorus's revision (`records/mwuwe6que9-chorus.md`
   decision 15): psm gets a space scope, and wsm calls psm.*
3. **`.git/info/exclude` applies only when the space's directory is inside a git repository.**
   None of this Mac's space directories is (`~/spaces/anfs-dev` is a plain directory, and the
   clones live inside it). So today the rule does nothing on this host. A space whose directory
   is itself a clone gets the lines.
4. **Step 5** (`package.yml` `skills:`) waits for the person, as the plan says. `psm install
   <source>/` stays until it is built.
5. `psm adopt` (optional in the plan) was not built.

Out-of-scope findings went to BACKLOG.md:
- Claude Code's claude.ai `synced/` lands in the shared `~/.agents/skills` through this Mac's
  `~/.claude/skills` link.
- The dangling `~/.agents/skills/hello`.
- A stack entry that psm intercepts reads as not installed.

## Applying it on this machine

The code is already live: `~/.local/lib/anfs`, `psm` and `wsm` are links into the core checkout,
and the harnesses' `meta.skills` are read from the stack checkout. Nothing in `~/.agents/skills`
or `~/.claude/skills` has changed yet.

1. Optional, to bring ppm's records up to the new versions: `ppm install core/anfs core/psm
   core/wsm stack/claude stack/opencode stack/pi`. Rebuild the dashboard with core/ui's usual
   rebuild.
2. Write the person's list: a stack in the user source, e.g.
   `rjayroach/stacks/me/stack.yml`:
   ```yaml
   version: 0.1.0
   description: My agent skills, on every host
   skills: [core/anfs-bug-report, core/anfs-interactions, core/pcm-containers, core/pmm-images,
            stack/chorus, stack/chorus-hello]
   ```
   `find-skills` is an npx skill of unknown origin (there is no `.skill-lock.json`). Add its
   repo (`<owner>/<repo>:find-skills`) or leave it alone.
3. Run `anfs install rjayroach/me`. Each of the six npx copies now in `~/.agents/skills` is
   removed through npx (scoped with `-a`) and replaced by one relative link to
   `~/.local/share/anfs/sources/{core,stack}/skills/<name>`.
   - `~/.claude/skills` is a link to `~/.agents/skills`, so it gets nothing of its own; Claude
     Code sees the links through it.
   - npx's `~/.pi/agent/skills/pcm-containers` link either goes with the npx remove or keeps
     resolving to the new link.
   - `find-skills`, `synced/` and the dangling `hello` are not touched.
   - If npx does not list one of the copies, the install stops with "in the way". Delete that
     copy (`~/.agents/skills/<name>`) and run it again.
4. Check with `psm ls` and `anfs report check`, then the chorus-hello probe.
5. Do not run `psm prune` until everything you want is recorded: it removes npx skills that
   nobody recorded (`find-skills` today).
