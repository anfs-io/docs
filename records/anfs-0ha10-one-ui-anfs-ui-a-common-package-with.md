---
type: item
id: anfs-0ha10
title: "One ui: anfs/ui a common package with core's pages; anfs, fleet, pcm and pmm add plugins"
kind: plan
state: ready
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-k61py]
needs: person
name: dream
created_at: "2026-12-23T22:53:42+08:00"
generated: {by: claude-code, at: "2026-12-23T22:53:42+08:00"}
---

# One ui: anfs/ui a common package with core's pages; anfs, fleet, pcm and pmm add plugins

After the 0.51.0 release. The person (2026-12-23): a person who installs neither fleet nor anfs
still has upgrades, and a ui for them; the ui framework is a package any machine installs, and
anfs, fleet and every tool only add plugins.

## Where it stands (anfs-k61py's ui work)

- One toolkit, `anfs-ui-kit` (sdk `ui-kit/`, vendored): the shell and rail, the plugin host, the
  RPC client, the theme, and core's kinds (sources, stacks, packages).
- Two apps: anfs's ui (`anfs/ui`, 127.0.0.1:9292, layer anfs-extensions) and the fleet ui
  (`anfs/fleet-ui`, 9393, fleet-extensions), each mounting the plugins installed; pcm's and pmm's
  pages are plugins in either.

## Proposal (Claude's)

- `anfs/ui` is the one app, layer `common` (on core only, for either way in): it runs as a
  container through pcm and podman, which a core package may not depend on. Installable on any
  machine, with no anfs or fleet.
- Core's pages come with it: the machine (its `machine.yml`, its updates, anfs-c1d9b: "an update
  is ready: install now, or tonight"), packages, stacks, sources. The update page calls `anfs
  upgrade` over RPC (CLI first: the command is built before its page).
- Everything else is a plugin, shown when its package is installed: the agent layer's (spaces,
  items, agents, the bus), fleet's (the nodes, their rollout state, anfs-ewjz8; the "Open on your
  phone" link), pcm's and pmm's (as now).
- The fleet ui app goes, its pages becoming fleet's plugin: `containers/fleet-ui`, the stack
  `fleet-ui`, `ANFS_UI_FLEET_URL` and its redirect, port 9393 and its tailscale serve. Its removal
  is `stm remove fleet-ui` (the way back recorded), and the Mac's runbook says so.
- Names follow anfs-mku3m (the umbrella keeps `anfs/ui`).

**Decided:** (the person, 2026-12-23) one app, provided by core: the framework and its menu, no
pages of its own. Core adds plugins for what it owns: packages (with stacks and sources) and the
node's management (its `machine.yml`, its updates: anfs-c1d9b). Every tool of anfs and of fleet
adds its own plugin (fleet's cim among them). The fleet ui app is no longer a thing: it goes.
Whether anfs or fleet, as concepts, need framing pages of their own (and what would provide
them) is for an agent's evaluation.

The evaluation: [research](anfs-0ha10-one-ui-anfs-ui-a-common-package-with.research.md) (rounds 1 and 2).

**Decided:** (the person, 2026-12-23) core's app runs natively and depends on Ruby (Homebrew's,
the package's dependency). The container way is kept, on hold: no further development on it,
marked deprecated, not removed yet, while the person spends time with the native app (much of
what was built was shaped by running in podman).

**Decided:** (the person, 2026-12-23) not only plugins dropped into a menu: a collection has its
own framing. With fleet installed and anfs not, the menu shows Fleet as a section with its tools'
plugins as its entries; anfs likewise, and perhaps an anfs dashboard summarising them; core's
collection too. What provides a collection's section and dashboard (not its tools, not core's app)
is the evaluation's to argue. The styling follows the anfs-console test app (cnfs testbed,
`~/work/cnfs-testbed/anfs-console`, its screenshots in `docs/screenshots`), which looks much
better than the shipping app.

**Decided:** (the person, 2026-12-24) the evaluation's Round 2: (1) native: no mounts, ports or
image, restart in-process, one new action through the CLI that opens the person's terminal or
editor on this computer (refused from other devices), writes limited to the person's own login
(anfs-qu9s8's policy); (2) collections: each layer's door package (`anfs/core`, `anfs/agents`,
`anfs/fleet`) declares its collection in its package.yml, which gives it its menu section and its
dashboard, its members from each package's layer mark, the dashboards built from existing
commands; (3) styling: anfs-console's look in three steps (its colour tokens, the labelled
sidebar, each page's parts as the page moves to its plugin), the phone's bottom tab bar kept.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
- Built on branches 0ha10 (claude-code): sdk 0ha10 at d9ca5d1 (~/work/0ha10-sdk), kernel 0ha10 at
  c373ee49 (~/work/0ha10-kernel, 3 commits). Nothing merged, pushed or tagged.
  - Step 1, the native package: packages/ui depends on core, brew: [ruby], layer core. Its
    service is io.anfs.ui (launchd) or anfs-ui.service (systemd) through service.sh, on
    127.0.0.1:9292. Its tool is anfs-ui, also run as `anfs ui`, with status, start, stop,
    restart, logs, plugins, collections and config. Its remove takes the service, the bundle and
    its state away. Plugins are found by `ppm list --meta ui.plugin`, which now gives each
    package's dir in --json. Writes from the tailnet: a request with Tailscale-User-Login is
    allowed only through the serve on this computer, and only for a writer (tsm's policy
    `tsm.policy.show` writers when there is one, else ANFS_UI_WRITERS, else none). 127.0.0.1
    without the header is the person's.
  - Step 2, collections: meta.ui.collection in anfs/core (Core, 90: layers core, common,
    person), anfs/agents (Agents, 10) and anfs/fleet (Fleet, 20). Admin's menu has a section per
    installed collection: its Overview, its kinds, its plugins' pages. Events and Telemetry, and
    whatever is in no collection, go to Core. Each Overview (/admin/collections/<key>) shows
    tiles from existing reads:
    - core: Packages, Updates (ppm.list outdated), Sources not clean, The bus (anfs.bus.status);
    - agents: Spaces, Coordinators outdated (wsm.list), Runs (agm.run.list), and what waits in
      its plugins (their counted navs: Waiting on you, Questions);
    - fleet: Fleet (fleet.show), Nodes, Joins (the bus's link rows), Hub (NATS).
  - Step 3: packages/fleet/ui is fleet's plugin (Nodes: this machine's fleet, the nodes, Open on
    your phone; a node's entry), in the Fleet collection. fleet-ui's package, stack and container
    are marked on hold, and so is the ui container. The ui stack no longer names anfs/ui.
  - Step 4: anfs-console's tokens (shadcn neutral, light-dark()) in the toolkit's app.css, with
    its old names aliased and ruby_ui mapped onto them. From 64rem the rail is a labelled
    sidebar; under that it is the icon rail, and on a phone the tab bar (kept). Step 3's parts
    (the page head, stat tiles, cards) are on the pages I touched: the Overviews, Nodes, a node.
- Claude's choice, not confirmed by the person:
  - the app's code stays in containers/ui, which both ways run, until the container way is
    removed;
  - the tool is anfs-ui, with settings in ~/.config/anfs-ui;
  - the CLI computes the plugins and collections and passes them to the app at start (a
    restart re-reads them);
  - the agents door's tile "items" is its plugins' counts;
  - the updates tile is ppm.list's outdated rows, because `anfs upgrade` is a write and there is
    no read for "ready";
  - Hub (NATS) shows this host's nats row: no read names the fleet's hub yet;
  - the list headers use the columns vocabulary's words (KEY TITLE FROM LAYERS RANK), because
    COLLECTION is no word of it yet;
  - Homebrew's Ruby is not brew-installed by hand here: ppm would record it as the person's.
- Tests (native, mise's Ruby 4.0.10, the same version as Homebrew's; not in the anfs-ui:dev image):
  - ui-kit Minitest: 86 runs, 0 failures. RuboCop is clean.
  - The ui's Minitest: 383 runs, 4 failures, 5 errors, all also seen without this change. The 5
    LiveTest errors are Anfs::Tailnet being gone. The failures are AppActionsTest,
    AppRunningJobTest, HelpContentsTest, and TelemetryRequestLogTest, which is flaky: 2 of 6
    runs on main fail too. RuboCop is clean.
  - Plugin tests (bin/plugin-test --host): fleet 4, dsm 128, agm 27, pcm 4, pmm 3, all pass.
  - bats: packages/ui/tests/ui.bats (9) and packages/ppm/tests/list.bats (19) pass.
  - `ppm validate` passes for core, agents, fleet, fleet-ui and ui. `anfs tool check` is clean
    for ui and ppm.
- Screenshots: ~/work/0ha10-shots/build/, from Playwright's headless shell against my own
  instances on 9471 and 9472 (the worktree's anfs-ui __serve); 9292 and 9393 were not touched.
  Each is at desk and phone width, light and dark:
  - step2-*;
  - step2-with-agents-* (anfs/agents simulated as installed);
  - step3-nodes-*;
  - step4-*.
- Runbook, the switch-over. The person runs it, after the 0ha10 branches are merged. Each step
  has its check and its way back:
  1. Record the state: `pcm list`, `stm list`, `ppm list anfs/ui anfs/fleet-ui`. Check: they are
     saved. Way back: none needed.
  2. Stop the ui container: `pcm down ui`. Check: `curl -s localhost:9292/up` fails. Way back:
     `pcm up ui`.
  3. Pull the sources: `anfs source update`. Check: kernel is at the merge. Way back:
     `anfs source update` to the earlier commit.
  4. `ppm install -n anfs/ui` (it says the agent, the Ruby and the bundle), then
     `ppm install anfs/ui`. Check: `anfs ui status` exits 0, and the menu has Core and Fleet at
     http://127.0.0.1:9292/admin. Way back: `ppm remove anfs/ui`, then `pcm up ui`.
  5. `stm remove fleet-ui` (9393). Check: `pcm list` has no fleet-ui, and Fleet's Nodes is in
     9292's menu. Way back: `stm install fleet-ui`.
  6. Optional, for an Agents section: `ppm install -n anfs/agents`, then install it, then
     `anfs ui restart`. Way back: `ppm remove anfs/agents`, then `anfs ui restart`.
- **Needs the person:**
  - (1) "collection" is in no glossary. Settle the word through domain-modeling, then add
    COLLECTION to columns.yml.
  - (2) anfs/agents is not installed on this Mac, so its section is absent and its tools'
    pages sit in Core. Run step 6, or say otherwise.
  - (3) Homebrew's Ruby is installed by `ppm install anfs/ui` itself (brew: [ruby]).
  - (4) tsm has no policy yet (anfs-qu9s8). Until it has one, the writers are ANFS_UI_WRITERS,
    empty by default.
- Switch-over run on this Mac (claude-code, the person's go, 2026-12-24). Saved state, plan and
  outputs in ~/work/0ha10-state/.
  1. State saved (before-*.txt). Before: the ui container answered 500 on every page
     (Errno::ENOENT /plugins/anfs/chorus/views, since chorus's removal), so the tailnet's /admin
     answered 500 too; fleet-ui on 9393 answered 200.
  2. `pcm down ui`: 9292 refused. The container is not created, and no stack holds it: the ui
     stack (the container way, on hold) is not installed, chorus's stack is gone.
  3. Sources: kernel's main already has the merge (15befe8a..3ce358c4); not pulled.
  4. `ppm install -n anfs/ui` (plan-ppm-install-ui.txt): links ~/.config/anfs-ui/anfs-ui.env and
     ~/.local/bin/anfs-ui, a launchd agent io.anfs.ui on Homebrew's Ruby at 127.0.0.1:9292, its
     gems in ~/.local/share/anfs-ui/bundle. The plan does not say `brew: ruby`, though the install
     brewed it. `ppm install anfs/ui`: 0.51.0 → 0.52.0-dev.1, Homebrew's ruby 4.0.10 installed,
     held by the person's install (by: manual). /admin and each collection's Overview answer 200;
     the sidebar has Agents, Fleet (Overview, Nodes) and Core. Screenshot:
     ~/work/0ha10-shots/live/admin-desk.png (Playwright's headless shell).
  5. Tailnet: /admin answered 403 (the Host guard: the container's ANFS_UI_HOSTS was in pcm's
     local.env). `anfs ui config set ANFS_UI_HOSTS=roberts-macbook-pro.beardie-kardashev.ts.net`,
     `anfs ui restart`: https://roberts-macbook-pro.beardie-kardashev.ts.net/admin answers 200
     through the existing serve, unchanged. ANFS_UI_WRITERS is empty (the default): no writes
     from the tailnet.
  6. `stm remove -y fleet-ui`: the fleet-ui container and package gone, everything else kept
     (still asked for by system and bus). Nothing listens on 9393; glitchtip, postgres, telemetry
     and valkey still run.
  7. `anfs ui status` exit 0, answering; `ppm check` 238 paths ok; `anfs bus status` ok (the
     pause stays; post-merge core's failure is the 2026-12-15 one).
- Found, in the native app (not fixed: no commits in the repos):
  - launchd gives the service no LANG, so Ruby's default external encoding is US-ASCII: at start
    EventLog#load raises Encoding::InvalidByteSequenceError, and the packages read fails the same
    way, so Core's Packages page shows 0 and its skeleton. The fix: `export LANG="${LANG:-en_US.UTF-8}"`
    (or RUBYOPT=-EUTF-8) in anfs-ui's __serve, or LANG in the unit's environment.
  - `ppm install -n` leaves the package's declared brew formulas out of its plan.
  - The container's other settings are not carried over: ANFS_UI_OTLP_ENDPOINT (now
    127.0.0.1:4318, not host.containers.internal), ANFS_UI_SENTRY_DSN, ANFS_UI_GRAFANA_URL and
    ANFS_UI_GLITCHTIP_URL are unset in anfs-ui.local.env.
  - anfs/pcm's holders still list dep:anfs/ui (the container package's old depends).
- **Needs the person:**
  - (5) The LANG fix above, in kernel's anfs-ui, then `anfs ui restart`.
  - (6) Telemetry's settings for the native app, if wanted: `anfs ui config set
    ANFS_UI_OTLP_ENDPOINT=http://127.0.0.1:4318 ANFS_UI_GRAFANA_URL=... ANFS_UI_GLITCHTIP_URL=...`
    and the DSN, from ~/.config/pcm/containers/ui/local.env.
  - (7) The tailnet's writers, with tsm's policy (tomorrow, the person's plan). The tailnet's
    :9393 refuses connections now: no serve to take away there.
