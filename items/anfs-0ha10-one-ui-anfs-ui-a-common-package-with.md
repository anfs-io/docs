---
type: item
id: anfs-0ha10
title: "One ui: anfs/ui a common package with core's pages; anfs, fleet, pcm and pmm add plugins"
kind: plan
state: draft
needs: person
unit: ui
after: [anfs-k61py]
created: 2026-12-23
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

The evaluation: [research](anfs-0ha10-one-ui-anfs-ui-a-common-package-with.research.md).

**Needs the person:**

1. How core's app runs without pcm and podman (a core package may depend on core only):
   natively, Ruby from Homebrew as its package's dependency and a launchd or systemd service like
   anfsd, or another way; the evaluation recommends.
2. The framing for anfs and for fleet, if any: the evaluation recommends.
