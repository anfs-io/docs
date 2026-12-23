---
type: research
date: 2026-12-23
description: "Core's app runs natively (Homebrew's Ruby, a user service on core's service.sh, its own bundle); plugins come from ppm's meta; no framing pages; the menu by task; the fleet ui goes first"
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
from the branch" and the Mac's runbook; notes/architecture-core-anfs-and-fleet.md; both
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
