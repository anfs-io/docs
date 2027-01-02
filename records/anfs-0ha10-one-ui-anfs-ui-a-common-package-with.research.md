---
type: document
kind: research
created_at: "2026-12-23T23:07:21+08:00"
description: "Core's app runs natively on Homebrew's Ruby with plugins from ppm's meta; round 2: a terminal hand-off and owner-only tailnet writes, collections declared by their door packages, anfs-console's look in three steps"
generated: {by: claude-code, at: "2026-12-23T23:04:08+08:00"}
---

# Research: One ui: anfs/ui a common package with core's pages; anfs, fleet, pcm and pmm add plugins

For [anfs-0ha10](anfs-0ha10-one-ui-anfs-ui-a-common-package-with.md), after the person's decision
of 2026-12-23 (one app provided by core, a framework with its menu and no pages of its own; core's
plugins for packages and the node; every tool of anfs and fleet its own plugin; the fleet ui goes).
Read on 2026-12-23; nothing changed, installed, started or restarted. Paths are from
`~/spaces/anfs` (kernel, extensions and anfs are links to the sources' clones, k61py merged into
each main). **[unverified]** marks what was not checked.

## What was read

anfs-0ha10, anfs-c1d9b, anfs-mku3m, anfs-ewjz8, anfs-e1qgw whole; anfs-k61py's decisions on the
uis, its task 6 and 7 log entries, "The uis and the bus", "Choices in task 6", "Trying the uis
from the branch" and the Mac's runbook; records/34ty0utnsu-architecture-core-anfs-and-fleet.md; both
glossaries (machine, fleet node, the dashboard). Code: sdk `ui-kit/` (README, plugin.rb and its
loader, restart.rb, stale.rb, rpc.rb, views/rail.rb, views/telemetry.rb, views/failure.rb);
kernel `containers/ui` (app.rb, config.ru, container.yml, compose.yml, Containerfile, Gemfile and
its lock, .env.schema, bin/serve, bin/plugin-test, views/anfs_menu.rb, lib/anfs/kinds.rb, README)
and `containers/fleet-ui` (app.rb, lib/kit.rb, container.yml); the plugins' package.yml meta and
plugin.rb navs (kernel `packages/{dsm,agm,pcm,pmm}/ui`, extensions `packages/chorus/ui`); pcm's
`lib/pcm/plugins.sh`; kernel AGENTS.md (layering, "Every change to the machine is shown and
reversible", pcm's `plugins:`, "The toolkit API" with its socket and resident server, the ui's
layout entry); `lib/ppm/validate.sh`; `lib/anfs/{service,events,config}.sh`; ppm's machine events
(`package.installed`, `package.removed`); the packages ui, fleet-ui, telemetry, anfsd, anfs, ruby,
varlock, podman; the stacks ui, fleet-ui, telemetry; glitchtip's bind. This Mac, read-only:
`ppm list`, `stm list`, `pcm ps`, `tailscale serve status`, the key names (not the values) of
`~/.config/pcm/containers/{ui,fleet-ui}/local.env`. The anfs-ui-page and ruby-ui skills were not
needed beyond what the code says.

## Verdict

The decision holds and costs less than it looks: the toolkit already runs an app on the host
(`bin/serve`, `bin/test --host`, `plugin-test --host`, the RPC client's pipe to `anfs rpc` when no
socket is given), core already has the service library anfsd and nats use, and ppm already answers
"which installed packages declare `ui.plugin`". What the container gave that a native app loses is
isolation, and that is the one real trade (7.1). The work is mostly moving pages: the anfs ui's own
pages into wsm's, psm's, anfsd's and core's plugins, the fleet ui's into fleet's and tsm's.

## 1. How core's app runs with no pcm or podman

Recommendation 1: natively. The package (`anfs/ui`, layer core, `depends: []`, section 6) declares
`brew: [ruby]` and runs the app as a user service through core's `lib/anfs/service.sh`, as
anfs/nats and anfs/anfsd do: `~/Library/LaunchAgents/io.anfs.ui.plist` (KeepAlive) on macOS,
`~/.config/systemd/user/anfs-ui.service` on Linux, the unit written with absolute paths (the
Homebrew Ruby's `bin/ruby`, never the PATH's: this Mac's PATH has mise's Ruby first). Its gems go
in a bundle of its own, `BUNDLE_PATH=$XDG_DATA_HOME/anfs/ui/bundle`, installed by its
`post_install` from the checked-in Gemfile.lock (frozen, without development and test). Its
`post_remove` unloads and deletes the unit and deletes the bundle and its state; ppm uninstalls
Homebrew's Ruby only when ppm brewed it and no other installed package needs it (ppm's
installer.sh, "Uninstall the brew formulas ... ppm installed for a package, unless another
installed..."). `anfs implode` does the same through the remove.

Reasons:

- It is the only way that keeps the layer rule: `ppm validate` checks `depends:` against
  `PPM_LAYER_MAY` (core may depend on core only), and a `brew:` formula is not a package. podman,
  pcm and varlock are common; running podman directly from a core package would still name it.
- It is shown and reversible by the rule's own terms: Homebrew's Ruby and the service are the
  package's install (the plan, `ppm list`, the summary), and one remove undoes both.
- Homebrew is on every machine anfs installs (install.sh installs it on macOS and Linux;
  `PPM_BREW_PREFIXES` has Linuxbrew), and its prerequisites (Xcode's command line tools,
  build-essential) are what the native gems need: puma, nio4r, json, bigdecimal, racc, prism,
  google-protobuf's platform gem.
- The toolkit is already host-ready. The RPC client takes `ANFS_RPC_URL` or execs `anfs rpc`;
  config.ru reads the event log from `$XDG_STATE_HOME/anfs/events` when `ANFS_UI_EVENTS_DIR` is
  unset; bin/serve is the same entry on the host.
- It is faster and simpler: no gvproxy between the app and the RPC socket, no image to build, and
  Tailwind's `--watch` hears edits on macOS (the podman machine never did: `Anfs::Styles.refresh`'s
  per-page rebuild can go).

The others, and why not:

| Way | Why not now |
|---|---|
| A container through pcm (today) | The package would be common (pcm), not core: against the decision. |
| A container started by core with podman | Core names podman (common); the same break, hidden. |
| A formula of its own (`anfs-io/tap/anfs-ui`, gems in its libexec, `brew services`) | A release per ui change, a second service mechanism beside service.sh, and a checkout still needed for development. A later option: the package's software can become the formula (`brew: [anfs-io/tap/anfs-ui]`, as anfs/fleet does) once the ui is released with the formulas. |
| A Ruby bundled with the app (a portable or single-binary Ruby) | Unusual to build and patch, for no gain over Homebrew's. |
| On demand (started by the first request, stopped when idle) | Saves Puma's resident memory, but launchd's socket activation is not one Puma speaks [unverified]; a later setting, not the start. |

What changes:

- The toolkit (sdk `ui-kit/`) stops naming pcm. `Anfs::Restart.calls` (pcm.down, pcm.up),
  `Anfs::Stale.restart`, `Views::Failure.restart`/`.rebuild` and `Views::Telemetry`'s hints (the
  pcm local.env path, host.containers.internal, CONTAINER_DSN) take what the app configures:
  `Anfs::UIKit.configure(restart: [{method: "anfs.ui.restart"}], settings: "anfs ui config set")`.
  The plugin loader reads its list from ppm (2), the env variable kept for tests and development.
  `Anfs::CoreKinds` (sources, stacks, packages) moves out of the toolkit into ppm's plugin (4): the
  framework has no pages of its own.
- A command first (the person's rule, CLI before ui): `anfs ui` (the package's executable
  `anfs-ui`, as anfsd's package ships `anfs-bus` for `anfs bus`): `status`, `start`, `stop`,
  `restart`, `logs`, `open`, `config` (core's `anfs_config_declare`). The Restart becomes
  `anfs.detach` of `anfs.ui.restart`, so it outlives the process it stops, as now.
- The settings: `.env.schema`'s names stay (`ANFS_UI_BIND`, `_PORT`, `_HOSTS`, `_REMOTE_ACTIONS`,
  `_OTLP_ENDPOINT`, `_SENTRY_DSN`, `_ENVIRONMENT`, `_GRAFANA_URL`, `_GLITCHTIP_URL`) in the tool's
  `anfs-ui.env` and `anfs-ui.local.env`; varlock (common) no longer validates them, the tool's
  `config set` does. `ANFS_UI_BUS_URL`, `ANFS_UI_FLEET_URL` and every `ANFS_FLEET_UI_*` go.
  `ANFS_UI_BIND` keeps its meaning (the address Puma binds, loopback by default).
- The RPC: the socket (`ANFS_RPC_URL` from `$ANFS_STATE_HOME/rpc/port`, the write token read from
  `rpc/token.write` on macOS, `rpc-write.sock` on Linux), so anfsd's resident server is used when it
  runs; the pipe to `anfs rpc --grant write` stays the fallback. The grant is the package's
  setting (write by default, actions local only unless `ANFS_UI_REMOTE_ACTIONS=1`, as now).
- Mounts become paths: Help reads the installed core's `docs/`; the event log its directory; no
  NATS password file (2 and 4: the bus is anfsd's plugin's, or not the ui's at all).
- The Containerfile: its `release` target goes (nothing publishes it); its `dev` target stays,
  renamed for what it is, the hermetic test image (Ruby, the gems, node and nats-server for the
  suites). compose.yml, container.yml, .containerignore and the `ui` and `fleet-ui` stacks go.
- Gemfile.lock: add the platforms the native bundle needs (`bundle lock --add-platform
  arm64-darwin x86_64-darwin`; it lists `arm64-darwin-23` today, which a frozen install on a newer
  macOS may refuse [unverified]). `nats-pure` leaves the core app's Gemfile (2).
- Telemetry: the same gems, loaded only when set; `ANFS_UI_OTLP_ENDPOINT` is
  `http://127.0.0.1:4318` (not host.containers.internal); the DSN is glitchtip bind's `DSN` (the
  host's, which bind already prints), not `CONTAINER_DSN`; `service.name` stays `anfs-ui`, so
  Grafana's queries and GlitchTip's project carry over. The Telemetry page is anfs/telemetry's
  plugin (4).
- The dev image's tests: `bin/test --host` and `bin/plugin-test --host` become the default, run
  with the app's own bundle and Ruby (`ANFS_UI_RUBY`, the unit's); the image stays for a run that
  must not touch the host (CI, a Linux check from the Mac), `--image` choosing it. plugin-test
  moves with the app (kernel `packages/ui/bin/plugin-test`), and its RuboCop run adds one cop: a
  plugin's code does not write files, spawn processes or open sockets (`File.write`, `system`,
  backticks, `IO.popen`, `Open3`, `Socket`), so "a plugin only calls the CLI through RPC" stays
  checked once no container enforces it (7.1).
- A fresh-machine test, as k61py's task 7: a Debian VM (pmm) with `install.sh --core` (anfs-mku3m's
  door) and `ppm install anfs/ui`: the dashboard with no pcm, podman, anfsd or NATS; then `ppm
  install anfs/pcm` shows Containers without a restart (2).

## 2. How plugins are found and mounted without pcm

Recommendation 2: the app asks ppm, over the RPC, at start and whenever a package is installed,
upgraded or removed; a change to the set restarts the app in place; a plugin brings no gems.

- The contract stays the one that exists: `meta: {ui: {plugin: ui}}`, a directory inside the
  package (never under `home/`, no `..`). `meta.fleet.plugin` goes (pcm's and pmm's second key):
  one app, one key.
- One list, in core: `ppm list --meta ui.plugin --json` gains the plugin's resolved directory (the
  package's directory in its source's clone, links followed, the check pcm's `plugin_dir_ok`
  makes). Today that resolution is pcm's (`plugin_list`, through gitsrc); moving it into ppm makes
  core the owner of its own contract, and pcm, for any container that still takes `plugins:`, calls
  it instead of keeping a copy.
- When it changes: ppm writes `package.installed` and `package.removed` to the machine's event log
  (installer.sh's `anfs_event_log --machine "package.$verb"`). The app follows the log (4, Events)
  and, on such an event, reads the list again; a new or missing plugin restarts it in place (Puma's
  restart, its listening socket kept: a second or two). Loading in-process is what the toolkit's
  development reload does for one plugin's files; unloading a removed plugin's constants, matchers
  and kinds in-process is not safe in Ruby, so a set that changed is a restart. A plugin whose
  files changed (an upgrade, a source update) reloads as today in development; in production the
  next restart takes it. The page that started the install says "Restarting..." as the Restart does.
- A plugin's Ruby dependencies: none, as now ("A plugin brings no gems: it uses the ui's"). Every
  plugin there is uses only what the toolkit's Gemfile has. The one gem that is not core's is
  nats-pure, the bus's; with Events read through core's CLI (4) the app needs no NATS client at
  all. When a plugin first needs a gem, the way is a `Gemfile` fragment in its directory, which the
  app's Gemfile takes with `eval_gemfile` over the installed plugins, `bundle install` run before the
  restart above; a fragment that does not resolve fails that plugin (the loader's failures, on
  Home), never the app. Not built until a plugin asks.
- Styles: `bin/tailwind` builds over the plugins' real directories, as it does over `/plugins/...`
  now.

## 3. Framing pages for anfs and fleet

Recommendation 3: none. The menu's sections frame the layers, and every page a layer needs has a
tool beneath it, so it is that tool's plugin.

- What the anfs ui's own pages did for the agents layer is already composition the toolkit has: the
  Home's "needs you" (each plugin's attentions), a space's page with the other tools' sections
  (`space_section`), an organisation's pages (`organization_pages`). A space's page is wsm's; the
  bus's state is anfsd's.
- Fleet's overview is `fleet show`, a command of the fleet tool: fleet's own plugin (anfs/fleet's
  `ui/`), not a framing page.
- A page for a layer with no command beneath it would break CLI first. The agents door
  (`anfs/agents`, today `anfs/anfs-temp`) is a package of install hooks, no tool: a plugin there
  would be a page with no command. If a layer's overview is wanted later, its command comes first
  (an `anfs agents status`, say), then its page in that command's package.
- What a person with core alone needs to learn of the layers is an offer, not a home: core's
  packages plugin lists the doors (`anfs/agents`, `anfs/fleet`) as installable, with what each
  brings (`ppm install -n`'s plan).

## 4. The menu

Recommendation 4: sections by task, from a small vocabulary the framework owns; each plugin's
navs name one. Layers decide which plugins exist, not what the menu calls them: a person knows what
they want to do, not which layer does it, and a common tool (pcm, pmm) has no layer section to sit
in. The tasks happen to follow the layers, so installing fleet makes Fleet appear.

| Section | Holds (plugin) |
|---|---|
| Home (alone) | the framework's: every plugin's attentions and banners, the commands' ends |
| Work | Spaces, a space's page, Repositories (wsm); Items, Documents, Register (dsm); Agents, Definitions, Harnesses, Session hosts, Drift (agm); chorus's pages; Skills (psm) |
| This computer (word to settle, 7.5) | Updates and its `machine.yml`, the version, Events, Help (core's node plugin); Packages, Stacks, Sources, Organisations, the Catalog of every declared kind (core's packages plugin); Containers (pcm); Images, Machines (pmm) |
| Fleet | Fleet, Nodes, a node's page, the rollout (fleet); Tailnet and Open on your phone (tsm); clusters (cim, cloud-infrastructure-manager, when it has one) |
| Observe | Telemetry (anfs/telemetry's plugin); the bus's state (anfsd's) |

Core's two plugins:

- Packages (anfs/ppm's `ui/`, core): Packages, Stacks, Sources with their rows' Install, Remove,
  Push (the kinds `Anfs::CoreKinds` holds today, moved in), Organisations (`anfs organization
  list|show`, and the New organization form when anfs-fdmwe builds its command), and the Catalog:
  every kind the register declares that no plugin shows, read in place (`anfs catalog list
  <kind>`: reports, contexts, blueprints, people, targets), as the anfs ui's Catalog does now.
- This computer (the core package's `ui/`, anfs/core after anfs-mku3m): the version and What's new
  (`anfs.version`); `machine.yml`; Updates (anfs-c1d9b: "an update is ready: install now, or
  tonight", calling `anfs upgrade` through `anfs.detach`, so it survives the app's own upgrade);
  Events (the event log is core's, `lib/anfs/events.sh`: `anfs event ls` for the list, `anfs event
  ls -f --json` as a streaming call for what comes, on core alone; anfsd's recorder writes the
  bus's events into the same files, so nothing is lost without NATS); Help (core's docs/; 7.6).

Where today's anfs ui pages land:

| Page today | Lands in |
|---|---|
| Admin (overview) | the framework's Home |
| Spaces, a space, its skills, Repositories | wsm's plugin (new) |
| Items, Documents, Register | dsm's (as now) |
| Agents and the rest of agm's | agm's (as now) |
| Skills | psm's plugin (new) |
| The bus (the top bar's dot, "Bus broken", "unreachable") | anfsd's plugin (new): `anfs bus status` over RPC |
| Events, an event | core's node plugin, through `anfs event ls` (the Poller's NATS consumer goes) |
| Reports, Contexts | the Catalog (core's packages plugin), until rsm and cxm ship plugins |
| Toolkit (anfs's kinds), Catalog | core's packages plugin |
| Telemetry | anfs/telemetry's plugin (common) |
| Help | core's node plugin |
| About (the logo's popover) | the framework's chrome (`anfs.version`) |
| An organisation's Home and pages (`/<org>/...`) | the framework's scoping (`organization_pages`), each plugin's pages under it; Home its attentions |
| The fleet ui's Home (the node, its fleet, the tailnet, the phone) | core's node plugin (this computer), fleet's (its fleet), tsm's (the tailnet, the phone) |
| The fleet ui's Nodes and a node | fleet's plugin |

URLs: a plugin's pages are at its prefix, so `/admin/spaces` becomes `/spaces` and
`/admin/events` `/events`, each old address a 301; `/admin/system` a 301 to the node plugin's page.
The person's links (`/<org>/items/<id>`) are dsm's and do not move.

## 5. The migration from two apps

Recommendation 5: one branch per repo (kernel, extensions, sdk), as k61py did; the fleet ui removed
first, then the anfs ui's container stopped before the merge deletes its code, then the native
package; each step with its check and its way back. On this Mac (read today): anfs/ui 0.1.0
installed (by `manual`), its container up on 127.0.0.1:9292; the fleet-ui stack installed, its
container up on 127.0.0.1:9393, anfs/fleet-ui held by the stack alone; the ui stack not recorded
(`stm list`: `anfs/ui -`); the ui's local.env sets `ANFS_UI_FLEET_URL`; `tailscale serve` has `/`
to 9292, `/grafana` to 8080 and :8443 to 19292, and no 9393 (k61py's runbook step 10 was never
run). pcm, anfsd, nats and fleet are each held by `manual`, so nothing they hold goes with the uis.

The build (on the branches, none of it on the Mac):

1. The toolkit: the pcm names out (1), the plugin list from ppm (2), CoreKinds out to ppm's plugin.
2. ppm: `--meta` lists the plugin's directory; pcm's `plugin_list` calls it.
3. `anfs ui` (the tool, its tests in bats with launchctl and systemctl stubbed, as service.sh's).
4. The app: `containers/ui` to kernel `packages/ui/` (the Roda app beside package.yml, outside
   `home/`), the anfs pages out to their plugins, config.ru without the Bus and Poller.
5. The new plugins: wsm, psm, anfsd, ppm, the core package (kernel); fleet, tsm (kernel); telemetry
   (extensions); pcm and pmm drop `fleet.plugin`.
6. Gone: `containers/fleet-ui`, `packages/fleet-ui`, the `ui` and `fleet-ui` stacks, compose.yml
   and container.yml of the ui, `ANFS_UI_FLEET_URL` and Home's "Fleet ›", the fleet ui's
   tests (moved with their pages: the System and phone tests to the node, fleet and tsm plugins).
7. Tests: the app's suite and every plugin's with `--host`, the image run once, the ui-kit's
   suite, RuboCop; the headless check (k61py's: 1280 and 390 px, no console error); the Debian VM
   with core alone (1).

This Mac's runbook (the person runs it; it replaces anfs-k61py's runbook steps 8 to 10: step 8's
`ANFS_UI_FLEET_URL` line goes, step 9 is reversed by step 1 below, step 10 is dropped):

0. Record: `ppm list > ~/0ha10-before.ppm; stm list > ~/0ha10-before.stm; pcm ps >
   ~/0ha10-before.pcm; tailscale serve status > ~/0ha10-before.serve; cp
   ~/.config/pcm/containers/ui/local.env ~/0ha10-before.ui.env`. Check: the files. Back: nothing.
1. The fleet ui goes: `stm remove fleet-ui` (stops its container; removes anfs/fleet-ui, held by the
   stack alone; anfs/fleet stays, `manual`). Check: `pcm ps` has no fleet-ui; `ppm list` has
   anfs/fleet and no anfs/fleet-ui; 127.0.0.1:9393 refuses. Back: `stm install fleet-ui` (while
   the old mains are checked out). Its tailnet serve: none to remove on this Mac.
2. The anfs ui's container stops: `pcm down ui` (before the merge: compose mounts
   `containers/ui`, which the merge deletes). Check: `pcm ps` has no ui; 9292 refuses. Back: `pcm
   up ui`.
3. Merge: `git merge --ff-only` of each branch in the sources' kernel and extensions and in
   `~/spaces/anfs/sdk`, as k61py's step 1 (the guard: the person's own shell). Check: each head.
   Back: `git reset --keep <main before>` in each, then step 2's way back.
4. The native dashboard: `ppm upgrade -y` (anfs/ui 0.1.0 to 0.2.0: `brew install ruby`, the
   bundle, `io.anfs.ui` loaded on 127.0.0.1:9292; pcm's and pmm's packages lose `fleet.plugin`;
   the new plugins' packages move). `ppm upgrade -n` first: it should list Homebrew's ruby, the
   service and no removal of pcm, anfsd or nats. Then the settings from ~/0ha10-before.ui.env with
   `anfs ui config set`: `ANFS_UI_HOSTS` as it was (the tailnet name), `ANFS_UI_OTLP_ENDPOINT=
   http://127.0.0.1:4318`, `ANFS_UI_SENTRY_DSN` the `DSN` line of `pcm bind glitchtip --as anfs/ui
   ...` (not CONTAINER_DSN), the two links as they were; not `ANFS_UI_FLEET_URL`. Then `anfs ui
   restart`. Check: `anfs ui status`; http://127.0.0.1:9292/ 200; the rail's sections (Work, This
   computer, Fleet, Observe) with Containers, Images and Machines; `/anfs/items/anfs-0ha10` opens;
   `/admin/system` 301; Grafana's Explore has `service.name:"anfs-ui"` again; `ppm list` has
   pcm, anfsd, nats, fleet as in ~/0ha10-before.ppm. Back: `ppm remove anfs/ui` (unloads the
   service, deletes the bundle; Ruby uninstalled when ppm brewed it), step 3's way back, `ppm
   install anfs/ui` (0.1.0), `pcm up ui`.
5. Reload, end to end: `ppm remove anfs/pmm` then `ppm install anfs/pmm`, watching the rail: Images
   and Machines go and come back within seconds, no restart by hand. Back: `ppm install anfs/pmm`.
6. The tailnet: nothing changes: `/` still proxies 127.0.0.1:9292, which the native app now binds
   itself (`ANFS_UI_HOSTS` must keep the tailnet name or the guard refuses it); :8443 (19292) and
   `/grafana` untouched; 9393 never served. Check: the phone opens it; `tailscale serve status`
   against ~/0ha10-before.serve unchanged. Back: nothing.
7. Clean (optional, the person's): `podman rmi localhost/anfs-ui:dev localhost/anfs-fleet-ui:dev`
   (back: rebuilt from an old main's Containerfile); `~/.config/pcm/containers/{ui,fleet-ui}`
   (they hold the DSN: kept until the person deletes them).

## 6. Naming

Recommendation 6: the package is `anfs/ui`, layer core, its command `anfs ui`; the consumers call
it the dashboard (their glossary's word already, "The dashboard"). Under anfs-mku3m anfs is the
umbrella, and the dashboard spans the layers as the `anfs` command does, so it takes the umbrella's
name, as 0ha10's proposal said. Not `anfs/core-ui`: the app is core's, but what it shows is every
layer's.

- The executable `anfs-ui` (as `anfs-bus`), the services `io.anfs.ui` and `anfs-ui.service`, its
  settings `anfs-ui.env`, its telemetry `service.name` `anfs-ui` (unchanged).
- One package name, its meaning moved: `anfs/ui` 0.1.0 (anfs-extensions, the container on pcm) to
  0.2.0 (core, native) is an upgrade on a machine that has it, so the person's `manual` claim
  carries over. The container `anfs/ui` (pcm's kind) and the stack `anfs/ui` go.
- The toolkit keeps `anfs-ui-kit` (provisional, k61py's choice 1) and the plugin key
  `meta.ui.plugin`. Core's plugins are named for what they hold (their route prefixes may not take a
  kind's key, so not `packages`): e.g. `catalog` for ppm's and `computer` for the node's, after
  7.5.

## 7. Risks and open questions

1. Isolation is lost. In the container the app, and every plugin, could read only its mounts and
   reach the tools only through its RPC grant. Natively they run as the person, with everything the
   person can read, and the app has no login. Kept: loopback by default, the write grant's actions
   local only, the plugin cop (1); on Linux the unit can add `NoNewPrivileges`, `ProtectSystem`,
   `PrivateTmp` and `InaccessiblePaths=%h/.ssh` [unverified in user units]; on macOS nothing
   practical. A plugin is a package the person installed, whose hooks already run as them, so the
   trust is not new; the exposure of a web server holding it is.
2. Homebrew's Ruby moves. Its `ruby` takes each yearly release (25 December: Ruby 4.1 within days
   [unverified]) and the bundle's native gems then need building again. The app's start checks
   (`bundle check || bundle install`, the bundle path keyed by Ruby's ABI as Bundler already does)
   and anfs-c1d9b's upgrade re-bundles after `brew upgrade`. The alternative is a versioned formula
   (`ruby@4.0`, once Homebrew has one): fewer surprises, a pin to move by hand.
3. Events without NATS: the Events page and the page updates fed by `anfs event ls -f` over the RPC
   (core's, a bash follow per app) instead of the bus. Latency is the follow's poll, not the bus's
   push [unverified: its interval]; in return the core app needs no NATS client and no bus.
4. A plugin's gems: none, until a plugin needs one (2).
5. The section's word: "machine" is pmm's virtual machine in the consumers' glossary (and machine.yml
   is core's file of this computer); "fleet node" is a fleet's. "This computer" is the proposal; it
   goes through the domain-modeling skill.
6. Help: core's node plugin (core's docs are the consumers' docs of every layer), or a framework
   foot that every package's docs feed later.
7. The `ui` and `fleet-ui` stacks go: the architecture note's ladder step 2 becomes `ppm install
   anfs/ui` (and no longer brings pcm and podman).
8. A plugin's code is read from its source's clone, not from what ppm installed, as with pcm today:
   a source update changes a running plugin before `ppm upgrade` does.
9. Order: anfs-mku3m's rename first (the node plugin lands in `anfs/core` once); the Updates page
   after anfs-c1d9b's `anfs upgrade` policy commands (CLI first); the rest of 0ha10 needs neither.
10. Memory: one Puma (4 to 32 threads) always on where the dashboard is installed; on demand is a
    later setting (1).
11. The item's title still says "a common package with core's pages"; after the decision it would
    read "One ui: anfs/ui in core, a framework with no pages; every tool adds its plugin".

**Needs the person:**

1. Natively, accepting 7.1's loss of isolation (with the plugin cop, loopback and Linux's
   hardening), or another way?
2. Homebrew's `ruby`, re-bundled on each upgrade, or a versioned formula?
3. Events and the page updates through `anfs event ls -f`, the core app with no NATS client?
4. No framing pages for anfs and fleet (3), and the menu by task with the sections of 4?
5. "This computer" for the section, through the domain-modeling skill?
6. The ui and fleet-ui stacks dropped, `ppm install anfs/ui` the ladder's step?

## Round 2 (2026-12-23)

After the person's two further decisions (native, depending on Ruby, the container way on hold;
a collection has its own framing, and the styling follows anfs-console). Round 1's
recommendation 3 (no framing pages) is withdrawn; its recommendation 4 (sections by task) is
replaced by 2 below. Read for this round: anfs-console in the cnfs testbed (README, `app/components`
shell, rail, status, its Tailwind entry and tokens, its `config/initializers/partitia_ui.rb`, its
`docs/screenshots`; read only), the toolkit's `assets/app.tailwind.css`, `public/app.css`,
`lib/views/{shell,rail}.rb`, `lib/anfs/ui_kit/roda.rb`'s guards, `lib/anfs/notify.sh`, agm's
`attach` declaration, `anfs -h` and `fleet -h`. Screenshots of the shipping app, taken with
Playwright's headless shell against http://127.0.0.1:9292 (GET only, 1280 x 900 and 390 x 844,
light and dark): `~/work/0ha10-shots/` (beside the other `~/work/*-shots`, not in the docs store);
anfs-console's are `~/work/cnfs-testbed/anfs-console/docs/screenshots/`.

### 1. Native: what it opens, what it exposes

Recommendation 1: take what native gives the app itself now (no mounts, ports or image; the
restart in-process; the real peer address; speed), add one new kind of action, the hand-off to
the person's terminal and editor on this computer, through the CLI; keep "the ui only calls the CLI
through RPC" for everything else; and close the exposure that is there today, the tailnet serve,
with identity from Tailscale's headers.

What changes in the app itself, from the code:

1. Mounts and their allow-list go: compose.yml's four `x-pcm.allow_mounts` (the NATS reader's
   password, the event log, core's docs, reserved-names) become paths the app reads; pcm's
   override and `ANFS_UI_PLUGINS` go (round 1, 2).
2. No ports or forwarders: Puma binds `ANFS_UI_BIND:ANFS_UI_PORT` itself; no gvproxy between the app
   and the RPC socket, no `host.containers.internal` (the bus URL, the OTLP endpoint, the DSN).
3. The restart is the process's own (Puma's), not `anfs.detach` of `pcm down ui` then `pcm up ui`
   (`Anfs::Restart`, `Anfs::Stale.restart`, `Views::Failure.restart` and `.rebuild`: the stale
   banner's "Restarting..." and its three-minute fallback text go). No image to rebuild after a
   Gemfile change: `bundle install` and a restart.
4. Styles: Tailwind's `--watch` hears edits on macOS (the podman machine never did), so
   `Anfs::Styles.refresh`'s rebuild on a page, when a source is newer, can go.
5. The guard sees the real peer. In a container every request came from podman's forwarder, so
   `may_act?` (roda.rb) trusts whatever is published on loopback (`opts[:local_only]`). Natively
   `REMOTE_ADDR` is the browser's, so "local" means this computer (with the serve's caveat below).
6. Speed: each RPC call no longer crosses gvproxy and the podman VM, and the event log is read
   from disk instead of a virtiofs mount [unverified: not measured].

The new kind of action, a hand-off (built as commands first, then buttons):

7. Today a command that needs a terminal is error 77 and the page says "Run this in a terminal:
   <command>" (`agm attach`, `agm skip end`, `tsm join`, a confirm without `yes`, sudo). A core
   command, say `anfs terminal -- <argv>` (the name to settle), opens the person's terminal (their
   `TERMINAL` setting: Ghostty here; `open -na` on macOS, `$TERMINAL -e` on Linux) running that argv
   in their login shell: their environment (mise's shims, the 1Password ssh agent, `gh`'s auth),
   which no service has. The page's 77 becomes a button: "Attach" on an agent's row (agm attach in
   herdr-core), "Run in a terminal" on a refused write.
8. `anfs open <path>` (a source's, a space's or a store's file, nothing else: the path checked as
   Help's are) in the person's editor (`VISUAL`, in that terminal for nvim) or the system's opener:
   "Edit" on an item, a document, a package's package.yml, a space's space.yml; "Open the
   directory" on a space (a terminal at its directory).
9. Both are a new grant, `desktop`: a command that needs this computer's screen. The API serves it
   only to a caller that says the request came from this computer's browser (the app does, from
   the peer address and no Tailscale identity), never to anfsd's dispatched runs, and refuses it
   from the phone. A browser on the tailnet sees no such button.

What native does not change (said so the expectations are right):

10. Git and ssh: Push and every other write still run through `anfs rpc` (stdin `/dev/null`, the
    RPC agent's environment), container or not. Whether the 1Password agent signs is the RPC
    service's environment (`SSH_AUTH_SOCK` in its unit, a setting as `ANFS_SERVICE_PATH` is), not
    the app's; the hand-off (7) is the way for anything interactive.
11. Notifications: core has them (`anfs notify`, anfsd's notify sink for a space's rules). The app
    need not post any: the browser's own notifications (a tab open) at most, later.
12. Reading files directly (a store's markdown instead of `dsm show`) would be faster, but it puts
    logic in the ui: the rule stays.

What it exposes, and the mitigations:

13. The serve is the exposure that matters, and it is there today. `tailscale serve` proxies `/`
    to 127.0.0.1:9292, so a tailnet request reaches the app from loopback: in the container,
    published on loopback, `may_act?` is true for every request; natively `REMOTE_ADDR` is
    127.0.0.1 for them too. Either way every device on the tailnet can install, remove, push and
    stop. Mitigation: the serve adds `Tailscale-User-Login` to a tailnet request [unverified: the
    header's presence for `serve`, not funnel, was not checked here]: a request carrying it is
    remote, whatever its address, and may act only when the login is in `ANFS_UI_OWNERS` (the
    person's own login by default, asked at install); one with it and the address not loopback is
    refused. No hand-off (9) for a remote request, ever.
14. Full access, no login: an exploitable bug in the app, a plugin or a gem runs as the person
    (their ssh keys, their tokens), where in the container it reached the mounts and the RPC grant.
    The RPC grant was never the limit for actions (a write grant runs any write as the person), so
    what is new is code execution in the app's process. Mitigations: loopback by default; the
    owners check (13); Rack's host check (as now, against DNS rebinding) and CSRF and same origin
    (as now); on Linux the unit's `NoNewPrivileges`, `PrivateTmp`, `ProtectSystem=strict` and
    `InaccessiblePaths=%h/.ssh %h/.gnupg` [unverified in user units]; on macOS none practical.
15. Plugin trust: a plugin is a package the person installed, whose hooks run as them already, so
    the trust is not new; what is new is that nothing stops a plugin reading or running anything.
    Mitigations: round 1's RuboCop cop in plugin-test (no `File.write`, `system`, backticks,
    `IO.popen`, `Open3`, `Socket` in a plugin), and the loader taking plugins from the organisation's
    sources only (as now: ppm's installed packages).
16. The bundle: gems from rubygems.org, frozen by the lock; `bundler-audit` in the app's checks
    (the console runs it).

### 2. Collections: the menu, their dashboards, who provides them

Recommendation 2: a collection is declared by its layer's door package, in its package.yml
(`meta: {ui: {collection: ...}}`, data, no code); its members are the packages of the layers it
names, by their `meta.layer` (already declared on every package and checked by `ppm validate`);
its dashboard is the framework's page, composed of its members' summaries and its door's status
command. The doors: `anfs/core` for core (renamed from anfs/anfs, anfs-mku3m), `anfs/agents` for
the agents layer (today anfs/anfs-temp), `anfs/fleet` for fleet.

The menu (anfs-console's sidebar, 3): Home on its own; one labelled section per installed
collection, in the collections' order; each section's first entry its dashboard ("Overview"), then
its members' plugins' entries, a plugin's children its submenu (navs with children, as today: Items
with Board, Waiting on you, Questions; counts as badges); Help in the foot.

| Collection | Door (declares it) | Layers (members) | Section, in order |
|---|---|---|---|
| agents | anfs/agents | anfs, anfs-extensions | first, labelled with the organisation inside one (as the anfs ui's Work and anfs-console's "ANFS" are); Spaces, Items, Documents, Register, Agents, Skills, chorus's |
| fleet | anfs/fleet | fleet, fleet-extensions | second: Fleet, Nodes, Tailnet (tsm), clusters (cim) |
| core | anfs/core | core, common | last: This computer (its updates), Packages, Stacks, Sources, Organisations, the Catalog, Containers (pcm), Images and Machines (pmm), Telemetry, Events |

- Absent: a collection whose door is not installed has no section. With fleet and not anfs, the
  menu is Home, Fleet, This computer (the person's example); with core alone, Home and This
  computer. A plugin whose collection's door is absent (tsm installed without fleet: `ppm
  validate`'s warning) shows in core's section under a "More" group, never lost.
- Ordering: the collection's `order` (agents 10, fleet 20, core 90); within a section the
  plugins' `order` (a nav's, default its package's name), the dashboard first.
- Home: across the collections, what needs the person (each plugin's attentions, as now), above
  each installed collection's tiles in one row: the dashboards' headlines.

A collection's dashboard, from commands (CLI first: a figure no read gives is a command before it
is a tile):

| Dashboard | Summarises | From |
|---|---|---|
| core (This computer) | the version and whether an update is ready; packages installed, outdated, broken; sources dirty, unpushed, behind; stacks; the last day's warnings and errors; containers running (pcm's summary, when installed) | `anfs.version`; anfs-c1d9b's check (`anfs upgrade --check`, to build); `ppm list`; `anfs source list`; `stm list`; `anfs event ls --since 1d --severity warn+`; pcm's plugin. Today's Admin Home's Broken and Behind blocks (screenshot `admin-desk-light.png`) are this. |
| agents (per organisation) | waiting on you, questions, spaces and their coordinators, agents running and what they spent, the bus, latest reports | dsm's counts (`dsm list`, `dsm question`), `wsm list`, `wsm lease list`, `agm status`, `anfs bus status`, `anfs inbox`, rsm's reports: anfs-console's Home (`home-desktop.png`: four tiles, then Waiting on you, Questions, Spaces, Latest reports) |
| fleet | this node and its owner, the nodes (version, last upgrade, state), the rollout, the tailnet | `fleet show`, `fleet node list` (each node's version and state from anfs-ewjz8's events), `tsm status` and `tsm serve list` |

A door's own `status` command (`anfs status`, an `anfs agents status`, `fleet status`) is added
when a headline needs logic of its own (an update ready, a rollout's state), never computed in the
page.

Who provides it, the options:

| Option | For | Against |
|---|---|---|
| A. The door package, a declaration in its package.yml (recommended) | The door is already what "the layer is installed" means (a door is a package: the architecture's rule 3); installed, the section appears, removed, it goes; data only: no tool's plugin, no core app code names a layer; members by `meta.layer`, which exists and is checked | anfs/fleet is both the fleet tool and its door, so fleet's declaration sits in a tool's package (as data, not in its plugin); the anfs door's install path must install anfs/agents too (below) |
| B. The door package's own ui plugin (pages in Ruby) | A dashboard can be anything | Pages with no command beneath (the agents door has no tool); three dashboards built three ways |
| C. A new key on each plugin (`meta.ui.collection: fleet`) | Explicit | Every package says what `meta.layer` says already; nothing declares the collection itself (its label, order) |
| D. A new kind (`collections/<name>/collection.yml` in a source) | Declarative, organisation-wide | A resource with no package to install or remove it: shown and reversible only through a stack; one more kind for three entries |
| E. The layer's setup file (`share/anfs/setup.d/<layer>.yml`, the formula's) | One file per door already | Installed by Homebrew, not ppm: no `ppm list`, no remove; core alone has no such file |
| F. The ui package (core's app) holding the three | Simple | Core names the layers above it: the rule broken |

What A needs:

1. The declaration: `meta: {ui: {collection: {key: fleet, label: Fleet, icon: fleet, order: 20,
   layers: [fleet, fleet-extensions], status: [fleet, show]}}}`; ppm's `--meta ui.collection`
   lists them (round 1's resolved list beside `ui.plugin`); `ppm validate` checks that a layer
   belongs to one collection.
2. A door on every path: today `install.sh` (the anfs door) sets up the anfs layer without
   anfs/anfs-temp, which only the fleet-first path installs. Either way in must end with the same
   machine (the architecture's idea), so the anfs layer's setup file installs anfs/agents on both
   paths (anfs-mku3m's rename is the moment). Core's door is anfs/core, on every machine.
3. The words: the section's label for core's collection ("This computer": round 1, 7.5) and for the
   agents collection outside an organisation, through the domain-modeling skill.

### 3. Styling: anfs-console's look in anfs-ui-kit

Recommendation 3: adopt it in three steps, tokens, then the shell, then the page parts, each
shippable alone; ruby_ui (the gem the toolkit has, 1.6) has every component anfs-console uses,
Sidebar included, so the work is the toolkit's views and the retirement of app.css, not a new stack.

What differs (screenshots: the console's `home-desktop.png`, `items-desktop-dark.png`,
`rail-sheet-phone.png`; the shipping app's `org-home-desk-light.png`, `admin-desk-light.png`,
`items-desk-dark.png`, `packages-desk-light.png`, `items-phone-light.png`):

| | anfs-console | The shipping app |
|---|---|---|
| The menu | RubyUI's Sidebar: labelled entries, a group label (the organisation), submenus with count badges, the brand block, collapsible to icons (a cookie), a Sheet on a phone, Help in the foot | `Views::Rail`: icons only, separators for sections, no labels (tooltips), three kinds with no icon drawn as dots; on a phone a bottom tab bar (Admin or Home, Work, Toolkit or Catalog, Events) |
| Tokens | shadcn's neutral (oklch), light and `.dark`, `--warning` and `--success` darkened for 4.5:1, `--radius` 0.625rem, the sidebar's own tokens | app.css's own variables (`light-dark()`, a warm grey page, an indigo accent), mapped onto ruby_ui's names in `assets/app.tailwind.css`; Tailwind with no preflight beside app.css (475 lines, 148 rules) |
| A page's head | crumbs, an eyebrow, the title, one line of what it is, the count right, a status badge | a title and a help mark (Packages), or tabs (Items); no description |
| A dashboard | stat tiles (Card: label, icon, number, "of N"), then cards of rows with "View all" and "N more" | cards of rows ("Waiting on you 57"); then the space's sections inline; containers as cards |
| Status | one component, an icon and a word (`Components::Status`) | per kind (`statuses:`), the same icons; a badge that collides with the state's word in a narrow cell ("Draft blocked idea", `items-desk-dark.png`) |
| Phone | the sidebar as a sheet; a table of two columns | the tab bar; two-line rows with more on them (arguably better: keep it, 3.4) |

The steps:

1. Tokens (small): the console's token block (partitia-ui's `tokens.css`: `:root`, `.dark`, `@theme
   inline`) replaces the mapping in `assets/app.tailwind.css`; app.css's variables become aliases of
   the tokens (`--surface: var(--background)`, `--text: var(--foreground)`, `--accent:
   var(--primary)`, ...) so the pages app.css still styles take the new look at once. Dark: keep
   the system's by default and the toggle's class (`.dark`, `.light`), as now; the console's
   variant (`&:is(.dark *)`) is the same class. Check every tone at 4.5:1 in both (the ux-design
   skill's check), as the console did for warning and success.
2. The shell (medium): `Views::Shell` on `SidebarWrapper`, `Sidebar(collapsible: :icon)` and
   `SidebarInset`; `Views::Rail` drawing one `SidebarGroup` per collection (2) with
   `SidebarMenuButton`s, `SidebarMenuSub` for a plugin's children and `SidebarMenuBadge` for counts;
   the trigger, the organisation picker (`DropdownMenu`), the search and the theme toggle in the top
   bar; ruby_ui's sidebar Stimulus controller copied into `public/controllers/ruby_ui/` (the gem
   ships the components, not their controllers: the toolkit already copies combobox's, dropdown
   menu's, theme toggle's, toggle's). The plugins change nothing: their navs feed the rail as now.
   Every kind gets an icon (no more dots).
3. The page parts (the bulk): a page head part (crumbs, eyebrow, title, description, count, status)
   in `Views::ListPage` and the show pages; `Views::Panel` on `Card`; a stat tile part for the
   dashboards; one Status part; `Empty` and `Skeleton` for empty lists and lazy panels; Markdown on
   Tailwind's typography with the console's `prose-anfs` (the standalone Tailwind binary bundles
   the typography plugin [unverified for tailwindcss-ruby 4.3]). Then app.css's rules go as their
   last users move, and Tailwind's preflight is turned on when none is left.
4. Phone width: the sidebar's Sheet for the menu, and the bottom tab bar kept for the collections'
   dashboards and Home (four places, one tap: the person's choice to make on the phone); list rows
   stay two-line.

Cost: the views to touch are the toolkit's (2,764 lines), the app's own pages (3,084, most of which
move to plugins anyway: round 1, 4), the fleet ui's (552, going), and the plugins' (dsm's 4,254,
agm's 1,197, chorus's, pcm's and pmm's under 200). Steps 1 and 2 touch the toolkit alone and change
every page's look; step 3 is per page and per plugin, best done as each page moves to its plugin
(round 1's migration), not as a pass of its own. The tests: the toolkit's and the app's view tests
assert on structure more than classes [unverified: not counted], and the headless check (1280 and
390 px, light and dark, no console error) runs after each step with the screenshots beside these.

**Needs the person:**

7. The hand-off (`anfs terminal`, `anfs open`, a `desktop` grant served to this computer's
   browser only): build it, after the native app?
8. The tailnet's writes: only the logins in `ANFS_UI_OWNERS` may act (today every tailnet device
   may), from Tailscale's identity header?
9. Collections declared by their door packages (option A), members by `meta.layer`, and anfs/agents
   installed by both doors?
10. The order of the collections (agents, fleet, core) and the phone's bottom tab bar kept beside
    the sheet?
11. The styling in the three steps, the page parts done as each page moves to its plugin?
