---
type: item
id: anfs-skck
title: "A Linear-style ui over chorus items, for people who don't work in chat"
kind: plan
state: done
unit_id: toolkit-api
priority: 0
repo_names: [extensions, kernel]
created_at: "2026-12-16T03:02:26+08:00"
closed_at: "2026-12-16T04:03:17+08:00"
generated: {by: claude-code, at: "2026-12-16T03:02:26+08:00"}
---

# A Linear-style ui over chorus items, for people who don't work in chat

## Spec

**The person's idea, 2026-12-16,** after a talk by Linear's cofounder ("designed for agents,
intuitive for humans"): working in chat with chorus format 2 is productive for the person, but not
everyone works that way; a second ui plugin gives them a Linear-like front end on the same items.
Researched the same day (Linear's docs, changelog, Agent Interaction Guidelines; nothing written).

**What Linear does:** an agent is an app user, set as an issue's `delegate` while a human stays the
accountable `assignee`; delegating or mentioning starts a session whose state Linear derives from
the agent's activities (thought, action, question to the person, response, error) and a plan
checklist; the person steers by prompts and a `stop` signal. Its guidelines: disclose it's an
agent, act natively, acknowledge at once, show internal state, stop when asked, a human is
accountable. Fast because local-first, a ⌘K menu scoped to the selection, single-key verbs (S
status, P priority, A assign, C create, J/K move, ⌘. copy id, ⌘⇧. copy branch name).

**Recommendation: our own ui plugin, not a Linear sync.** Format 2 already holds Linear's issue
model (kind, state, priority, assignee, unit as project, after as blocked-by, Tasks, Log) and
derives progress from git as Linear's GitHub automation does. A one-way export to Linear (FORMAT.md
section 6) only if a client wants to see the work there.

First cut (the Items plugin, on the plugin seam shared with anfs-zj4i and anfs-pu32):
- list grouped by unit or state, sorted by priority, badges (kind, state, progress, needs person,
  the agent on it), the ui's filter syntax, saved views;
- board: draft, ready, active (derived, read-only), done;
- item page: the sections, tasks progress, blocked-by and blocks, a timeline from git (commits,
  branches, state changes) and the Log, agent entries marked as an agent;
- a "Waiting on you" page: `needs: person` items plus agents waiting in the inbox (the most useful page);
- keyboard: J/K, Enter, /, ?, S, P, A, C, ⌘K, ⌘., ⌘⇧. (a branch name that makes progress derive);
- writes only through chorus commands via `anfs rpc` (never editing files); the body edited in an
  editor, not the browser. Left out: cycles, estimates, charts, drag ordering, live agent chat.

Needs first, in order: the JSON bug and progress noise (the bug item beside this one); priority,
assignee, closed, tags, needs and progress detail in `list`/`show --json`, and filters; `chorus
state`/`promote` (anfs-zr85) plus `chorus set <id> <field>`; the plugin seam; `delegate:` in
format 2 (agent) beside `assignee` (human), and a chorus `item.*` event on the bus.
Adopt Linear's guidelines as rules for how our agents appear (anfs-8qa9 has the inbox side).

**Decided:** (the person, 2026-12-16) promoted to a plan, at the top of the roadmap. The first cut is
the queue only (reports, hosts, news, `delegate:` and live bus updates later). The page refreshes;
no `item.*` events yet.

## Plan

1. **chorus fixes** (anfs-ay5g): valid JSON from `list`; progress counts code repos only.
2. **chorus's read side:** `list --json` and `show --json` carry priority, assignee, closed, tags,
   needs (and its line), after and blocks, progress detail (commits per repo, branches);
   `show --json` the body's sections; `list` filters (`--state --kind --unit --needs --assignee`)
   through the toolkit's list flags where chorus follows them.
3. **chorus's write path** (anfs-zr85): `chorus state`, `chorus promote`, `chorus set <id>
   priority|assignee|unit|after|tags`, each one commit with the trailer.
4. **The ui's plugin seam** (design first, the person reviews): how a package adds pages to
   anfs-ui (it runs in a container from core/ui; plugins live in other packages), how a plugin
   reaches its tool (`anfs rpc` runs only the toolkit's tools: chorus is stack's), navigation,
   assets, tests. Shared later with anfs-zj4i and anfs-pu32.
5. **The Items plugin:** list (group by unit or state, sort by priority, filter, saved views),
   board (draft, ready, active derived and read-only, done), item page (sections, tasks progress,
   blocked by and blocks, a timeline from git and the Log, agent entries marked), "waiting on you"
   (`needs: person`), keyboard (J/K, Enter, /, ?, S, P, ⌘K, ⌘., ⌘⇧.), writes only through step 3's
   commands.

## Tasks

- [x] T001 chorus: JSON arrays and code-only progress (anfs-ay5g)
- [x] T002 chorus: richer list/show JSON and filters
- [x] T003 chorus: state, promote, set (anfs-zr85)
- [x] T004 [P] ui plugin seam: design for the person's review
- [x] T005 ui plugin seam: build (after T004's review)
- [x] T006 Items plugin (after T001-T003, T005)

## Design: the plugin seam (T004)

Written 2026-12-16 from core/containers/ui (app.rb, config.ru, lib/anfs/{kinds,rpc,cli,jobs}.rb,
views/layout.rb, spec/), core AGENTS.md (toolkit API, pcm containers, package.yml `meta`,
declared resources) and stack/chorus 0.8.2. Nothing built; T005 builds it after review.

### 1. A plugin is a package that declares it

| Option | For | Against |
|---|---|---|
| A. `meta: {ui: {plugin: <dir>}}` in a package.yml, found with `ppm list --meta ui.plugin` | installed = enabled, removed = gone; versioned with its tool; `depends:` ties it to the tool; the documented query for "packages that provide X to tool Y" | the code sits in a package directory that is not `home/` |
| B. a source's top-level `ui/<plugin>/` (as `spaces/`) | no package needed | on whenever the source is, installed tool or not; no version, no depends |
| C. a plugin is its own container, proxied | isolation | a second server per page, cross-origin Turbo and CSP, far more than one page needs |

Picked A. A plugin is code that serves one tool, so it should come and go with that tool's
package; core's note "a top-level directory, not a package key" is for things that are not
packages (spaces). The value is a directory relative to the package, never under `home/` (not
linked): the Items plugin is `stack/packages/chorus/ui/`, declared by chorus itself (`meta: {ui:
{plugin: ui}}`), so installing chorus brings its pages. Only installed packages count (no
`--all`). A plugin's name is its package's (`chorus`), its URL prefix the name it registers
(`/items`), refused if it is a KINDS key or the ui's own (`stream events jobs up plugins`).

### 2. The container gets the code by pcm-generated read-only mounts

Options: mounts pcm writes into its override; a rebuild copying plugins into the image; mounting
all of `~/.local/share/anfs/sources`. Picked the mounts: the rebuild breaks the dev loop the ui
has now (edit on the host, see it on the next request), and the whole sources tree is more than
the ui should read.

- A new `container.yml` key, `plugins: ui.plugin` (the meta path), read by pcm at `up`: one
  `ppm list --meta ui.plugin --json`, each package's directory resolved as pcm resolves
  `depends:`, and each mounted `:ro` at `/plugins/<source>/<package>` in pcm's override (pcm's own
  mounts, so no `x-pcm.allow_mounts`); `ANFS_UI_PLUGINS` lists them. `pcm show` says them;
  `validate` errors on a declared directory that does not exist. Generic: any service can take
  plugins by a meta path.
- On the host (`bundle exec puma`) the ui asks `ppm list --meta ui.plugin` itself, or takes
  `ANFS_UI_PLUGINS` by hand.
- A plugin brings no gems: it uses the ui's (Roda, Phlex, stdlib; T005 adds a pure-Ruby markdown
  gem for item bodies). A gem a plugin needs goes into the ui's Gemfile, reviewed there.
- Reload: a plugin's `views/` join rack-unreloader's list, as the ui's do; its `plugin.rb`
  (routes, actions) needs `pcm down ui && pcm up ui`, as `app.rb` does. A package installed or
  removed takes `pcm up ui` (the override changed, so the container is recreated); automatic on
  a `package.*` bus event later.
- A release image (Containerfile `release`) bakes plugins in later; nothing publishes one yet.

### 3. The tool is reached by `anfs rpc`, widened by a tool's own declaration

Options: a. the tool's package declares what `anfs rpc` may run; b. `anfs rpc` runs whatever a
ui plugin names; c. chorus joins `ANFS_TOOLS`. Picked a. b lets any package widen any binary in
`~/.local/bin` to every token holder; c puts a stack tool in core.

- The tool's package says it, with its verbs explicit, since a stack tool's `show` or `status`
  is not bound by core's read table:
  `meta: {rpc: {tool: chorus, read: [list, show, units, project], write: [state, promote, set]}}`.
  `anfs rpc` allows `anfs`, `ANFS_TOOLS`, and each installed package's `meta.rpc.tool`, its
  verbs only (`chorus project list` checked as group and verb, as `_rpc_verb` does); anything
  else from that tool is refused, under either grant. The binary is still `$ANFS_BIN_DIR/<tool>`,
  an argv, never a shell. The list is cached in `$ANFS_STATE_HOME/rpc/tools` and rebuilt when
  ppm's tracker is newer (a `ppm list` per connection is too slow for a poll).
- The declaration is the tool's, not the plugin's: a plugin package cannot widen another tool.
- Security stays as it is: one token per grant (macOS) or socket (Linux), in the ui's
  environment; the ui is `toolkit: write`, so chorus's declared writes are reachable from it, and
  from nothing that holds only the read token. A plugin's write goes through the ui's action path
  (same-origin, `may_act?`: local only unless `ANFS_UI_REMOTE_ACTIONS=1`), never a call it makes
  itself. A plugin is trusted like the ui (in-process, reviewed, installed by the person): no
  per-plugin grant in the first cut.
- Over rpc the cwd is the listener's (`$HOME`), so every chorus call names its project:
  `--project <name>` on `list`, `show`, `units`, `state`, `promote`, `set` (T002/T003 should
  take it; `list [DIR]` already does by path). The projects are `chorus project list --json`.

### 4. The plugin API in the ui

```
<package>/ui/
  plugin.rb     Anfs::Plugin.define("items", label: "Items") { ... }
  views/        Phlex, under Views::Items (reloaded in dev)
  public/       served at /plugins/items/; index.js registers its Stimulus controllers
  spec/         its specs, run with the ui's (5)
```

- `define` gives: `nav label, path` (entries after the kinds, before Events/Activity; a plugin
  may give a count, `Waiting on you 3`); `routes { |r| ... }`, mounted with Roda's
  `hash_branches` under its prefix, inside the ui's host check; `read(*argv)` (a tool's
  `--json`, any shape: `Anfs::CLI` gains `read` beside the list-only `run`, rpc or `ANFS_BIN`
  alike); `action name, params -> argv or nil` (nil refuses, 422).
- Writes are jobs: POST `/<prefix>/action` runs the ui's `act` (same-origin, `may_act?`), the
  plugin's action validates and returns the argv, `Anfs::Jobs` runs it as now (stream, `yes`,
  77 needs a terminal, Activity lists it). Jobs is generalized from `(kind, verb, subject)` to an
  owner, a subject and an argv; `on_finish` nudges the owner's page.
- Pages render in `Views::Layout` (nav, CSP nonce, event stream); a page can register a watch
  (DOM id, hub keys, content) so a job's end re-renders it, as kinds do.
- Components the ui gives every plugin: `Views::Sortable` tables, `Help` popovers, `Clock`, the
  filter syntax (`key:value` words, the filter controller), tones and badges, and a new keyboard
  layer (a `keys` controller: a page's map of key to action, `?` lists it, J/K and Enter on any
  table). Board, item detail and the ⌘K menu are built in the Items plugin first and move to the
  ui when a second plugin needs them.
- Assets: `/plugins/<name>/` from its `public/` (same origin, so the CSP holds; no inline script
  or style). `app.js` exports its Stimulus `application`; the layout adds each plugin's
  `index.js` (`import { application } from "/app.js"`, controllers named `items--board`) and
  `plugin.css` if present, on the ui's CSS variables.
- Kinds: a list that fits the KINDS table (one command, rows with an id and a status) may be
  declared with `kind ...` and gets a panel, polling, events and row actions free; `KINDS`
  becomes a registry the plugins add to at load. The Items plugin does not use it (its rows have
  no status, and it groups and badges); reports and hosts (anfs-zj4i) likely do.
- Bus subscriptions later: `on "anfs.*.chorus.item.*"` to a hub key.
- A plugin that fails to load is skipped and named on the Overview with its error; the ui runs on.

### 5. Tests

A plugin's specs run in the ui's dev image with the ui's bundle: the ui ships
`spec/plugin_helper.rb` (a rack-test app with the plugin loaded, `FakeAPI` answering its tool's
requests from fixtures) and `bin/plugin-spec <dir>` (`podman run` of `localhost/anfs-ui:dev`
with the ui and the plugin mounted, or `bundle exec rspec` on the host). The ui's own suite holds
the seam with a fixture plugin (`spec/fixtures/plugins/hello`: nav, route, read, action, asset).
The plugin's fixtures are real `chorus ... --json` output, and chorus's bats tests hold that
shape, so the two stay in step. `anfs rpc`'s declared-tools rule is bats in core/anfs.

### 6. The Items plugin, first cut

Project from the URL, `/items/<project>/...` (`/items` goes to the first of `chorus project list
--json`); every call below adds `--project <project> --json`.

| Page | Path | chorus call | Shows |
|---|---|---|---|
| List | `/items/<p>` | `list` (`--state`, `--unit`... from the query) | grouped by state (`?group=unit`), sorted by priority; badges kind, state, progress, needs person, assignee; the filter |
| Board | `/items/<p>/board` | the same `list` | draft, ready, active (derived from progress, read-only), done; S moves, no drag |
| Item | `/items/<p>/<id>` | `show <id>` | front matter, sections as markdown, tasks progress, blocked by and blocks (links), progress per repo and branches, the Log |
| Waiting on you | `/items/<p>/waiting` | `list --needs=person`, and `anfs inbox ls` | each item with its `**Needs the person:**` line; the inbox's waiting requests (read only; answered in the inbox's own way) |

Keys (shown by `?`): J/K move, Enter open, / filter, S state (draft, ready, done, dropped:
`chorus state <id> <state>`), P priority (0-4: `chorus set <id> priority <n>`), ⌘K the same
verbs for the selection, ⌘. copy the id, ⌘⇧. copy the branch name chorus derives progress from,
Esc back. Each write is one job, one commit by chorus with its trailer; the page re-renders when
the job ends. Out of the first cut: saved views (the URL is the view: bookmark it), A and C,
the body edited anywhere but an editor, live updates, timeline beyond what `show --json` gives.

### 7. Phasing

- T005, the minimum seam for one plugin: `plugins:` in pcm's container.yml and its mounts;
  `meta.rpc` in `anfs rpc`; the loader, `Anfs::Plugin.define` (nav, routes, read, action),
  generalized Jobs, assets and the exported Stimulus application, the keyboard layer, the
  markdown component; the plugin spec helper and the fixture plugin; core AGENTS.md and the ui's
  README. chorus's package.yml gains `meta.ui` and `meta.rpc` in T006.
- Waits for later plugins: plugin kinds in the KINDS registry and bus subscriptions
  (anfs-zj4i), board, detail and ⌘K moved into the ui (the second plugin), a plugin that reads a
  remote feed through its own tool (anfs-pu32's news), per-plugin grants, recreating the ui on a
  `package.*` event, plugins baked into a release image.

The person's review (taken 2026-12-16, below): review this design before T005; decide (a) the Items plugin inside the chorus package (as here) or a separate `chorus-ui` package that depends on it; (b) `meta.rpc` with explicit verbs on the tool's package (as here) versus `anfs rpc` running any tool a ui plugin names; (c) whether anfs-zj4i's reports and hosts are a plugin (a core package's) or the ui's own pages; (d) adding a markdown gem (kramdown, pure Ruby) to the ui.

**Decided:** (the person, 2026-12-16) the design's recommendations: (a) the Items plugin lives in
the chorus package; (b) tools expose their commands to the ui with explicit verbs in their own
package (`meta.rpc`); (c) anfs-zj4i's reports and hosts become a plugin from core/anfsd; (d) the ui
may add kramdown. And: chorus finds a project from the ui by **`--repo <space>/<path>`** (wsm's
repository id, `anfs-dev/docs`) or **`--space <id>`** (when the space has one chorus source), not a
`--project` flag: the existing layouts and names.

## Log

### 2026-12-16

- state: ready → done (claude-code): the plugin seam and the Items plugin built and merged
- T001-T003 done in stack@ab1548d (chorus 0.9.0) and stack@03da2d3 (chorus 0.9.1). `list --json`
  is valid JSON (every list key an array); progress counts only the code repos (an item's
  `repos:`, else every governed repo but the source), so a fresh item's docs commit is no longer
  `merged`. `list --json` adds `needs_line`, `blocks`, `closed`, `priority` (a number),
  `assignee`, `tags`, `repos`, `merged`, `unmerged`, `branches`, `commits` (`repo@sha`),
  `tasks_done`, `tasks_total`; `show --json` adds `commit_log` (`[{sha, repo, subject, merged}]`),
  `body` and `sections` (by heading). Filters are the toolkit's list flags (`--state ready,draft
  --needs person --assignee 'claude*'`). `chorus state`, `promote`, `set` (anfs-zr85), one commit
  each with the trailer, units synced, `--json` the result object.
- The ui's addressing (Design above): `--repo <wsm repository id>` (`anfs-dev/docs`) or `--space
  <wsm space id>` on list, show, units, new item, lint, state, promote, set and project list|show,
  resolved by `wsm repo list --json`; the project found by its source. 0.9.0's `--project` was
  replaced by these in 0.9.1 (the person's decision).
- **Decided:** list's progress detail is flat (`commits` as `repo@sha`, counts), since a toolkit
  list carries strings, numbers and lists of words; the subjects are `show`'s `commit_log`.
- T005 done in core@b431e28 (core/ui 0.6.0, pcm 0.15.0, anfs 0.34.0) and core@975dfc5; T006 in
  stack@8110251 (chorus 0.10.0). Built as designed: pcm's `plugins: ui.plugin` (mounts at
  `/plugins/<source>/<package>`, `ANFS_UI_PLUGINS`), `anfs rpc` honouring `meta.rpc`, the ui's
  `Anfs::Plugin.define` (nav with counts, routes, `read`, actions as jobs), plugin assets and the
  exported Stimulus application, the `keys` layer, `Views::Markdown` (kramdown), `plugin_helper.rb`,
  `bin/plugin-spec`, the hello fixture plugin; chorus's `meta.ui`/`meta.rpc` and `ui/` (list, board,
  item, waiting on you, S, P, ⌘K, ⌘., ⌘⇧.). Tests: the ui's rspec (151, 0 failures) and RuboCop
  clean in its dev image; the plugin's 14 specs and RuboCop through `bin/plugin-spec`; node's
  keys.js tests; `rpc-declared.bats` (7), `pcm/tests/plugins.bats` (6), rpc, toolkit, packages,
  settings and isolation bats.
- Where building changed the design (the smallest thing each time):
  - The project is not in the URL (`/items/<project>`) but a per-browser setting: a cookie set from
    the page's Project select, or `?repo=`; the first chorus project whose source `wsm repo list`
    knows by default; the page says which. Pages are `/items`, `/items/board`, `/items/waiting`,
    `/items/<id>`. The ui gained Roda's `cookies` plugin for it.
  - A plugin page has no watch of its own: when a job it started ends, its hub key
    (`plugin:<name>`) makes the event stream send a Turbo `refresh` (morph, scroll kept), and the
    plugin's 15 s read cache is cleared first. Smaller than a per-page watch, same effect.
  - A declared tool's verb must be `run[1]` (or a group's two words) with no option before it:
    `_rpc_verb` skips options but not their values, so `chorus --repo list state x done` would have
    passed as the read `list`.
  - `Jobs#command(owner:, verb:, subject:, argv:)`: the owner (a kind, a plugin) gives its hub key
    and where the job's page links back.
  - chorus's declared reads leave out `lint`; writes are `state promote set` (the ui uses state, set).
  - `Views::Markdown` requires kramdown when it renders, not at load: the merge reloaded the
    person's running ui's `views/` on its old image (no kramdown) and it answered 500 until
    core@975dfc5; it serves again, the plugin pages after the rebuild below.
- To see it: `ppm upgrade core/anfs core/pcm stack/chorus` (the rpc declarations and pcm's
  `plugins:`; chorus's tracker change makes `anfs rpc` read them again), then `pcm down ui &&
  podman rmi localhost/anfs-ui:dev && pcm up ui` (the Gemfile gained kramdown), then
  http://localhost:9292/items.
- Left for later (as the design's phasing): saved views (the URL is the view), A and C, plugin kinds
  and bus subscriptions, `delegate:` and `item.*` events, board/detail/⌘K moved into the ui for a
  second plugin.

**Decided:** (the person, 2026-12-16) during heavy development a change need not keep the running
ui working: the person's ui serves core main live (dev target), so a break shows at once and is
fixed in the next commit. Agents don't add work to protect it. If it ever matters, run the ui from
a release image instead of the live tree (a setting, not a discipline).

**Decided:** (the person, 2026-12-16) anfs-ui adopts **Tailwind CSS and ruby_ui**: one stack with
cnfs (which leans on ruby_ui), ruby_ui's component library for every plugin, and Tailwind as the
standard agents know best. No Node: the `tailwindcss-ruby` gem's standalone binary; in dev a watch
process beside Puma (the edit-reload loop stays), `@source` scanning the mounted plugins, the CSS
built once in the release image. The existing CSS migrates gradually. (Before, the accordion had
adapted ruby_ui's pattern only, to avoid a build step.)
- Tailwind and ruby_ui adopted in core@cd5727b (core/ui 0.7.0): `tailwindcss-ruby` 4.3 (no
  Node), `ruby_ui` 1.6 with `tailwind_merge`; app.css kept in the lowest cascade layer, ruby_ui's
  colour names mapped onto its variables, no preflight. `bin/serve` builds the CSS over the ui,
  the gem and every mounted plugin before Puma, in both image targets (a release builds again at
  start because plugins mount at run time; its image-build CSS is the fallback); development also
  watches, and a page rebuilds it when a source is newer (the podman machine's watcher misses
  host edits on macOS). The person rebuilds the ui's image once (the Gemfile changed):
  `pcm down ui && podman rmi localhost/anfs-ui:dev && pcm up ui`.
- The filter bar in stack@db6ad73 (chorus 0.12.0): chips (field, is/is not, values, ×), Add
  filter (F; ruby_ui's Combobox with counts per choice), search over id and title (/), Clear;
  filtered in the plugin over its one cached `chorus list` read, whitelisted by declared filters;
  the URL is the view (`?state=ready&state=draft&unit=chorus&not=unit&q=rpc&group=unit`), Board
  takes the same.
- **The ui review** (the person: replace hand-rolled pieces with ruby_ui, polish), in slices:
  core@8a1a354 (core/ui 0.8.0: a sticky nav with ThemeToggle, dark mode chosen or the system's;
  Overview's tiles as Cards with Skeletons; one Badge for every status, its variant from the
  tone), core@93a538a (core/ui 0.9.0: kind pages' Input, Buttons, Alerts, Skeleton; Events and
  Activity page heads, the bus line's dot, an empty-state Card), stack@1942679 (chorus 0.13.0:
  Items on the same Badge, tabs, NativeSelect, ShortcutKeys, the item as a card).
  **Decided, kept the ui's own:** sorting (ruby_ui's Table has none), the per-source accordion on
  `tbody` (ruby_ui's Accordion is div-based and needs `motion`), the help popovers (the browser's
  `popover`, works without JS), the one body tooltip (survives morph), the phone card layout, and
  the ⌘K palette (ruby_ui's Command needs fuse.js; ours is a dozen commands).
