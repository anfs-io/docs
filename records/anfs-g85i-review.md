---
type: item
id: anfs-g85i
title: "Review of space management (2026-12-14)"
kind: plan
state: ready
unit_id: 5lzols7sd3
name: nettle
created_at: "2026-12-14T11:23:51+08:00"
objective: "How spaces work today, everything wsm (and psm, vsm) puts into a space directory and whether it can reach git, where a space's fnox.toml goes, the doc/code mismatches, and the decisions for the person"
---

# 06 — Review of space management (2026-12-14)

The person, 2026-12-14: wsm and spaces were built a while ago, and they don't fully recall how they
were meant to work beyond `space.yml` being a link from the source. Skills now link into spaces
(`records/anfs-6jk9-skills.md`, with `.git/info/exclude` when a space's directory is in a git repo). vsm is
meant to link a `fnox.toml` into a space for credentials, and they're unsure whether that causes git
conflicts.

Read for this review: the unit and plans 01–05, `records/shqle1y94k-catalog.md` (the scope rule),
`records/anfs-6jk9-skills.md{plan,log}.md`, `records/dzgujhsh3o-vsm.md`, `records/9s74kxc69o-secrets.md`, inventory §5, core
`packages/wsm` (wsm 3,625 lines, at core `7d58e0c`), core AGENTS.md "wsm: spaces", stack/fnox's
AGENTS.md, and stack/vsm. On this Mac, read-only: `wsm list --json`, `~/spaces/*`, the sources'
`space.yml` files. fnox's file lookup was checked against fnox 1.52.0 in a scratch directory, with
the `plain` provider and no real secrets.

## 1. How it works today

**What a space is.** A space is any directory under a source's `spaces/` that holds a `space.yml`,
at any depth. Its id is `<source>/<path>`, and `spaces/space.yml` is the root space `<source>`.
Directories without a `space.yml` are only directories. A file in `spaces/` belongs to the nearest
enclosing space. A file under no space isn't linked, and wsm warns about it once per run.

**The space's directory against the source.** The source's `spaces/<path>/` holds the space's
resource and its own files: `space.yml`, and anything else, such as anfs-dev's
`prompts/report-filed.md`. `wsm install` mirrors that directory into
`$WSM_SPACES_HOME/<source>/<path>/` (default `~/spaces`):
- one **relative** link per file (a directory entry in `links:` makes the directory one link);
- the directories themselves are real, so clones land in `~/spaces` and never in the source.

So `space.yml` is the first of the space's links, not a special one. It is also the one wsm reads
"installed" from. `wsm new` and `wsm add` work the other way: they move a file from `~/spaces` into
the source and link it back.

**Install order** (`cmd_install`, `_install_space`), per space, dependencies first:
1. The files are linked. With `-f`, anything in the way is moved aside to
   `$WSM_STATE_HOME/backup/`, and nothing restores it.
2. Leftover links are removed.
3. `files:` are copied when missing. After that they are never touched again, and `remove`
   leaves them.
4. `repositories:` are cloned: missing ones only, never pulled, never deleted.
5. `links: {src, dest}` are made. They are relative links out of the tree: `~` and `$VAR` are
   expanded, and `dest` must stay inside the space.
6. `skills:` are installed. An address that names a source's skill is linked at
   `.agents/skills/<name>` and in each harness's project folder. Anything else goes to `npx skills`
   with the space's directory as the scope.
7. The coordinator policy is recorded: `coordinator.policy` and `anfs.policy` under
   `$ANFS_STATE_HOME/leases/<space id>/`.

**`remove`** goes the other way. It takes, in order:
- the skills it declares (scoped `-a` removes, then the shared copy and the lock entry);
- the `links:` that still point at their `src`;
- the files' links that are still `ok`, and the leftovers;
- `space.yml` last;
- the empty directories, then the policy files.

Clones, copies and the user's files stay.

**The keys of `space.yml`**:

| Key | Owner | Used on this Mac |
| --- | --- | --- |
| `repositories: [{url, path?, ref?}]` | wsm | every space; `path` in a few; `ref` never |
| `depends:` | wsm | never (commented out in lgat) |
| `links:` (a package's vocabulary: `dir/`, `{path, platforms}`, `{src, dest}`) | wsm (`lib/anfs/manifest.sh`) | one `{src}`: anfs-dev's `sources` |
| `files:` | wsm | never |
| `skills:` (addresses, or the older `{repo, skills}` map) | wsm + `lib/anfs/skill.sh` | three spaces, all in the **old map form**, all `mattpocock/skills` |
| `id:` | wsm (`wsm id --new`), the event log | 8 of 12 spaces |
| `coordinator:`, `anfs:` | wsm, recorded for the harness adapter | `coordinator: claude` in anfs-dev only |
| `access:`, `agents:`, `dispatch:`, `dispatcher:`, `approvals:`, `notify:`, `post_merge:` | anfsd (wsm links the file and neither reads nor checks these) | anfs-dev only |

**The root space.** `<source>/spaces/space.yml` is the space `<source>`, installed at
`~/spaces/<source>/`. Its child spaces are installed below it, but installing a space never
installs the spaces above it. A file directly in `spaces/` belongs to the root space if there is
one, and otherwise to no space (so it isn't linked).

**State.** wsm keeps no tracker. The sources' `spaces/` say what exists. A space is installed when
`<root>/<source>/<path>/space.yml` is a link to its `space.yml`. Per-file state is the link check.
Leftovers are found by walking only the directories that mirror the source's directories, plus
one more level. A clone of any size costs one directory entry.

Three things are records after all:
- the `-f` backups;
- the two policy files per space, which `wsm ls` compares with `space.yml` to report
  `coordinator outdated`, as a tracker would;
- the leases in `$ANFS_STATE_HOME/leases/`.

**Leases and the coordinator** (agents/06b) came after this unit:
- `wsm lease claim|renew|release|list|holder` holds one role per space and process.
- `wsm listen` waits for the space's events, for the `coordinator` role.
- A space with no `id:` has no coordinator.
- The harness's adapter (stack/claude's `wsm.d/claude/hook`) reads the recorded policy.
- wsm writes no `.claude/` settings into a space.

**How a space's directory relates to git.**
- **The space directory itself** is meant to be a plain directory, and on this Mac every one is:
  `git rev-parse` fails in all seven installed space directories. wsm never runs `git init`.
- **A clone inside it** is any `repositories:` entry. Its path may not leave the space, lie inside
  a child space, or contain one. Two repositories at one path are refused.
- wsm never pulls, never deletes, and commits only in `wsm move`.
- Nothing stops a person from running `git init` in a space directory, or from setting
  `WSM_SPACES_HOME` inside a repository. The only refusal is a root inside a *source* checkout.

## 2. Everything put into a space directory, and whether it can reach git

"Committed" means an untracked file that a `git add -A` would take. "Conflict" means it lands
on a repository's tracked path. "Host" means a committed copy would break on another host.

| What | Made by | Kind | Where it can land | Committed / conflict / host | Protected today by |
| --- | --- | --- | --- | --- | --- |
| The space's files, `space.yml` included | wsm install | relative link to `~/.local/share/anfs/sources/<src>/spaces/…` | anywhere below the space, **including under a repository's path** | yes / **yes** / yes (it only resolves with the same `~` layout) | nothing for single files. Only a *directory* link that overlaps a repository is refused (`_mf_plan`). `wsm add` refuses repository paths, but install doesn't (`_in_repository` is called only by `add`) |
| `links: {src, dest}` | wsm install | relative link out of the tree | `dest` anywhere inside the space, **including inside a clone** | yes / yes / yes | `_repo_path_ok` (it stays in the space). Not checked against repositories. Not excluded |
| `files:` copies | wsm install | regular file | anywhere in the space, including inside a clone | yes / yes / no (it is a copy) | nothing |
| A source skill's links: `.agents/skills/<name>`, `.claude/skills/<name>` | wsm (`records/anfs-6jk9-skills.md`) | relative link into `<source>/skills/<name>` | the space's root | only if the space directory is in a repo / no / yes | `.git/info/exclude` lines when the space directory is inside a repository. That is **a no-op on this host**: no space directory is in one |
| npx skills: `.agents/skills/<name>/` (a copy), `.claude/skills/<name>` (a link to it), `skills-lock.json` | `npx skills add` from wsm | files, plus one relative link inside the space | the space's root | only if the space directory is in a repo / no / no (self-contained) | nothing (not excluded). `wsm add` skips them |
| Clones | wsm install, `wsm repo install` | git repositories | `repositories:` paths | n/a | the path rules above |
| ovm vault links | ovm | relative links (`anfs_link_one`) | wherever ovm is told | as for `links:` | nothing. A clash with a `links:` dest shows as `in the way` |
| `-f` backups | wsm | moved files | `$WSM_STATE_HOME/backup/`, outside the space | no | n/a, but **`-f` on a file in the way inside a clone moves a tracked file out of that clone**, which leaves it dirty |
| Policy files, leases | wsm | state | `$ANFS_STATE_HOME/leases/<id>/`, outside the space | no | n/a |
| `fnox.toml` (vsm, planned) | not built | — | — | see §3 | — |

**Findings.**

1. **On this host nothing wsm makes can reach git today.** No space directory is a repository, and
   no source puts a file under a repository path. The `.git/info/exclude` rule from 03-skills
   therefore never fires. 03-skills' log (open question 3) says the same.
2. **The real exposure is not the space directory but the clones inside it, and wsm doesn't guard
   them.** A source file at `spaces/<space>/<repo-path>/x`, a `links:` dest under a repository
   path, or a `files:` entry there gets placed inside the clone. There it is an untracked file, or
   it collides with a tracked one. With `-f`, the clone's tracked file is moved to the backup.
   Before the first clone, the same file makes the clone fail ("in the way and not a git repo").
   From reading the code: the case isn't in the tests, and wasn't run.
3. **The exclude rule covers only skills.** 03-skills' plan says "wsm makes these links the way it
   makes the space's other links, and lists them in the repo's ignore file". The other links (the
   space's files, `links:`) are just as host-bound, since they are relative to the `~` layout, and
   they get no exclude line. So if a space directory ever is a repository, `space.yml`,
   `sources`, `prompts/…` and the npx output all show up as untracked, and only the skill links are
   hidden.
4. **Absolute links.** None are made any more. `links:` became relative after plan 03 (an older
   absolute one still reads `ok`). All of them are relative to the layout of `~`, though, so a
   committed one works only on a host where `WSM_SPACES_HOME` and `ANFS_SOURCES_HOME` sit at the
   same relative place. That is "host-bound" in practice.
5. **`wsm add` can move a secret into a source.** `wsm add <dir>` takes every file under the
   directory except clones, links, `.DS_Store`, the skills CLI's output and what the *source's*
   `.gitignore` ignores. No source on this Mac has a `.gitignore`. So a `.env` or a
   `fnox.local.toml` in a space directory would be moved into the source checkout, ready to commit.

## 3. vsm's fnox.toml

**What exists.** vsm has no spaces yet: `vaults.yml` `kind: space` is "later", and
`vsm vault add --kind space` is refused. Nothing in stack/vsm writes a space's file. The requirement
is BACKLOG r-20261022-4 from partitia, carried in `records/4s0uotm6r0-setup.md` ("Input to the space-setup
rewrite"):
- a `fnox.toml` at the space's root, with a 1Password provider on the space's service-account
  token and a stable provider name;
- app directories below inherit it, and their own `fnox.toml` holds only their keys;
- activation on `cd`, and no unlock prompt.

opm writes a plain `./fnox.toml` today (`opm link`). No `fnox.toml` exists under `~/spaces` now.

**What fnox does** (fnox 1.52.0, checked here; secrets/01's log has the rest):
- From the current directory it walks up through every parent, reading `fnox.toml`,
  `.fnox.toml`, `.config/fnox.toml`, `fnox.local.toml` and profile files, and **merges** them.
- A nearer directory wins on the same name, and `fnox.local.toml` beats its directory's
  `fnox.toml`.
- `root = true` in a file stops the walk there.
- A linked `fnox.toml` is followed, and `fnox list --sources` names it by the link's path.
- `fnox set` in that directory **writes through the link into the target**, which here would be
  the source checkout. With a `plain` provider that writes a value. With 1Password it writes a
  reference.
- secrets/01 rule 3: a project's `[providers.<name>]` replaces the global provider of that name
  for every secret in its tree, the person's included.

**Where it goes.** At the **space directory's root** (`~/spaces/cnfs/partitia/fnox.toml`), never at
a repository's root:
- The space directory is in no repository, so a file there can't be committed or conflict, and
  every clone below inherits it through fnox's walk.
- At a repository's root it would collide with the project's own committed `fnox.toml` (the
  secrets unit's project layer, decision 6), or sit there untracked. That is exactly the
  git-conflict case the person suspected.
- A project's committed `fnox.toml` and the space's file don't clash. They are two layers that
  fnox merges, and the project's wins on the same name, as BACKLOG r-20261022-4 asks ("an app's own
  `fnox.toml` holds only its keys").

There are two caveats:
- **A project's `root = true` cuts the space off.** Then the space's provider and secrets don't
  apply inside that project.
- **Provider names.** If the space's file names its provider after an account (`roteoh`), it
  redirects the person's secrets in that tree to the space's token too (rule 3). Sometimes that is
  the point: agents in a space using the space's identity. Otherwise the space's provider needs a
  name of its own (`space-<id>`, or the vault's name). Either way, the name should be discoverable,
  as partitia's `PARTITIA_FNOX_PROVIDER` needs.

**Link or file: recommended, a space file in the source, linked by wsm like any other.**
- vsm writes `<source>/spaces/<path>/fnox.toml` in the person's checkout, as it already writes
  `~/.config/fnox/secrets.toml` there. It holds references and provider blocks only, never values.
  vsm says what to commit and doesn't commit it (vsm open question 1).
- `wsm install` links it into the space's root, as it does `prompts/report-filed.md`: no new
  mechanism, no new key, versioned, and the same on every host.
- This keeps the scope rule. `space.yml` names nothing, and the file is the space's content in
  the source's `spaces/`, as a `compose.yml` is a project's.

Two alternatives were set aside:
- **A `links: {src, dest: fnox.toml}` entry to a file vsm keeps elsewhere** (such as
  `~/.config/vsm/spaces/<id>.toml`). It works, but the content then lives outside the source's
  `spaces/`, which is a second place to look, and it needs a `space.yml` edit per space.
- **A copy vsm generates in the space directory.** It isn't versioned, wsm can't see it, and a
  later `wsm add <dir>` would move it into the source anyway.

With this approach, also:
- Put the person's own overrides in `fnox.local.toml` beside it. That file is per host and never
  goes to the source, so `wsm add` must skip it (§5, R3).
- A `fnox set` at the space's root edits the source's file through the link. That is fine for
  references, and wrong with a `plain` provider: vsm or the docs should say so.
- Whatever token the provider uses stays out of the file and out of argv
  (`OP_SERVICE_ACCOUNT_TOKEN`, `env = false`, as `records/9s74kxc69o-secrets.md` decision 6 has it until ssh is
  decided).

## 4. Mismatches, unused features, and the scope rule

**The design docs against the code**
- `records/5lzols7sd3-wsm-spaces.md`:
  - **Status** is "plans 01–03 written 2026-10-21": stale.
  - **The plans table** stops at 04. `05-push-spec` exists with only a `log.md` and no plan.
  - **The Completion Criteria** are unchecked, though 01–05 are merged.
- **Decision 11 says `links:` are absolute symlinks.** The code and AGENTS.md make them relative
  (`anfs_link_one`). The unit was never updated.
- **Decision 11's "keys in full"** lists `depends`, `repositories`, `skills` and `links` only. The
  code also has `files:`, `links:`' package vocabulary (`dir/`, `platforms`), `id:`,
  `coordinator:` and `anfs:`. anfsd's keys live in the same file. Inventory §5 also omits `id`,
  `coordinator`, `anfs` and anfsd's keys.
- **wsm's other commands are in no unit of wsm's.** `lease`, `listen`, `events`, `id`, `move` and
  `config` came from agents/06b and linker; this unit never mentions them. The wsm of the unit is
  about a third of today's script.
- **"Nothing is recorded" (decision 4) no longer holds strictly.** `coordinator.policy` and
  `anfs.policy` are records, and `coordinator outdated` is drift detection against a record. Three
  spaces here are `partial` for that reason alone (anfs-dev, lgat/next, cnfs/orig), and a
  `wsm install` clears it.
- **03-skills' plan.** Its "the way it makes the space's other links … and lists them in the ignore
  file" isn't what was built: only the skill links are excluded (§2, finding 3). The code comment
  says the links "point at an absolute place"; they are relative to an absolute layout.
- **`wsm id --new` writes `id:` before the first line, even before a `---`.** anfs-dev,
  cnfs/partitia and cnfs/apps are now two YAML documents (`id: …` / `---` / the rest).
  - wsm reads them fine: yq runs over both documents, and the id reader is line-based.
  - Any reader that does `yq '.key'` gets two results (`null`, `---`, the value), as
    `yq .repositories` shows on anfs-dev's file.
  - It should write after a leading `---`.
- **AGENTS.md** "Every file is linked but `.DS_Store`, `README.*` and `.gitignore` included"
  reads garbled. The intent seems to be "every file is linked, `README.*` and `.gitignore`
  included, but not `.DS_Store`". A source `.gitignore` linked into a space directory does nothing
  unless the directory is a repository.

**Unused on this Mac**
- `depends:`, `files:`, `repositories[].ref`, `links:` `dir/` and `platforms`, a stack's
  `spaces:`, and the address form of `skills:`.
- Every `skills:` in use is the older `{repo, skills}` map. `resources.md` recommendation 5 (a
  space names skills, not npx repos) and 03-skills' address form say it should be
  `mattpocock/skills:grill-with-docs`.

**Against the scope rule** ("`space.yml` and `stack.yml` reference, never define")
- **`links:` and `files:` carry no content inline.** They name the space's own files in the source,
  or a path (`{src}`), so they pass. `files:` copies come from the space's directory in the source:
  content of the space, not of `space.yml`.
- **`skills: {repo: owner/repo}` points at an outside catalog directly.** Recommendation 5 says a
  remote skill should be a resource that points at its repo. The address form
  `owner/repo:skill` still goes to npx directly, as 03-skills decided, so this is the decided
  model, not a violation. The map form is the legacy one.
- **anfsd's keys do define.** `agents:` (a role: harness, concurrency, budget) and `dispatch:`
  (rules with inline commands under `verify:`) are resources inside `space.yml`. They are the
  space's policy, much as `compose.yml` defines a project's services, but by the letter of the rule
  they are resources. The person should decide whether policy for the space's own scope is
  allowed, or whether roles become resources in sources.

**This host**
- `~/spaces/core/space.yml` is a dangling link: core has no `spaces/` any more. wsm can't see it,
  because it walks only sources that have `spaces/`.
- `~/spaces/cnfs/partitia.orig/space.yml` is a *live* second link to `cnfs/spaces/partitia/
  space.yml`. It is a renamed directory, invisible to wsm.
- `~/.local/state/wsm/{installed,stow,workspaces}` is still there: step 2 of plan 01's by-hand
  list was never done.
- Also present: `~/spaces/.trash/` and `~/spaces/.DS_Store`.
- Four spaces have no `id:`, and so no coordinator or event log: `rjayroach/evals`,
  `anfs-dev/orig`, `anfs-admin` and `rws`.

## 5. Recommendations, prioritised

**P1: keep git out by construction**
- **R1. Nothing wsm places may lie inside a repository path.** Validate every file, `links:` dest,
  `files:` entry and skill place against the space's `repositories:` paths at install, as
  directory links already are, and fail the space with the reason. Then clones can never get an
  untracked or conflicting file from wsm, and `-f` can never move a tracked file. This one rule
  answers the person's git question for every current and future thing wsm places, `fnox.toml`
  included.
- **R2. `fnox.toml` as a space file in the source, at the space's root, linked by wsm** (§3). It
  is never linked into a repository, and R1 enforces that. Record the provider-name rule and the
  `root = true` caveat in vsm's spaces plan.
- **R3. `wsm add` skips secret-looking files** unless named and confirmed: `.env*`,
  `fnox.local.toml`, `*.local.*`, keys. Ship a default ignore in wsm rather than relying on each
  source's `.gitignore`.

**P2: make the git rule uniform, fix the drift**
- **R4. Decide what a space directory inside a git repository means.**
  - Either refuse it: `wsm ls` notes it and `install` warns.
  - Or support it fully: every entry wsm makes (file links, `links:`, skill links, npx output) goes
    into `.git/info/exclude`, not only skill links.
  - Recommended: support it uniformly, since the mechanism already exists. Otherwise drop the
    skills-only special case.
- **R5. `wsm id --new` writes after a leading `---`.** Fix the three files by hand.
- **R6. Migrate the three `skills:` maps to addresses**, then deprecate the map form.
- **R7. Host cleanup (by hand, the person's):**
  - `rm ~/spaces/core/space.yml`. The clones under `~/spaces/core` (`anfs-io/docs`, `infra`,
    `website`, all clean) are what anfs-dev and anfs-admin now declare, under the old core space.
    Check for unpushed work, then remove them.
  - Decide about `cnfs/partitia.orig`.
  - `rm -rf ~/.local/state/wsm`.
  - `wsm install anfs-dev lgat/next cnfs/orig` clears `coordinator outdated`.
  - `wsm id --new` for the four spaces with no id, if they should have coordinators.

**P3: docs**
- **R8. Bring `records/5lzols7sd3-wsm-spaces.md` up to today:**
  - the status, the plans table (05, 06);
  - decision 11 (relative links, the full key list with owners);
  - a line that the policy files are the one record;
  - a pointer to agents/06b for leases, listen and the coordinator.
  - Inventory §5's key list too.
- **R9. Fix AGENTS.md's garbled sentence** about what is linked.

## Decisions for the person

*2026-12-15:* 4 answered by the `chorus` unit's revision (`records/mwuwe6que9-chorus.md` decision 16: `agents:`/`dispatch:`
move to `chorus`, now agm's and anfsd's; where a space's choice is written is its open question 3). 5 decided: drop
the unused features before pmm adds a `machines:` stanza (with the pmm plans). 1-3 and 6 stay
open: wsm's and vsm's, not pmm's.

1. **The space's `fnox.toml`**:
   - a space file in the source, linked at the space's root (recommended);
   - or a `links:` entry to a vsm-owned file;
   - and its provider: its own name, or an account's name to redirect the person's secrets to the
     space's identity on purpose.
2. **R1**: may nothing wsm places lie inside a clone (recommended), or are some overlays into
   clones wanted?
3. **A space directory inside a git repository**: supported with full excludes, or refused?
4. **anfsd's `agents:` and `dispatch:` in `space.yml`**: an accepted exception to "reference, never
   define" (the space's own policy), or roles become resources in sources?
5. **Unused features**: keep or drop `depends:`, `files:`, `links:` `platforms`, a stack's
   `spaces:` and the `skills:` map form.
6. **When vsm's spaces start** (vsm "later"): vsm finds spaces through `wsm list --json` and
   writes into the space's directory in the source. That is consistent with vsm writing into the
   source checkout today (vsm open question 1).
