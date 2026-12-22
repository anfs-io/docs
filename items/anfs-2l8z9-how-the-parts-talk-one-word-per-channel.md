---
type: item
id: anfs-2l8z9
title: "How the parts talk: one word per channel, noun-then-verb code names, a page in core/docs"
kind: plan
state: ready
unit: docs-cleanup
after: [anfs-25m4x]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T13:14:53+08:00"}
---

# How the parts talk: one word per channel, noun-then-verb code names, a page in core/docs

The person, 2026-12-22: "sends an event" made a local callback sound like the bus. ppm both invokes
callbacks and logs an event under the same name (`package.installed`), and the code called the
callback "emitting an event". One word per thing, in prose and in code.

**Decided:** the vocabulary (the person, 2026-12-22):

| Channel | What it is | We say | Code |
|---|---|---|---|
| Callbacks | a tool runs the handlers other tools registered with it; synchronous, on this machine | a tool **invokes callbacks**; a listener **registers a handler** | `anfs_callback_invoke` (was `_emit`); a tool's own runner `<tool>_callback_run` (was `<tool>_callback_invoke`) |
| Event log | a CloudEvent appended to a space's or the host's log; the record of what happened | a tool **logs an event** | `anfs_event_log` (was `anfs_publish`) |
| The bus | NATS JetStream, stream `ANFS`; pub/sub across processes and hosts | anfsd **publishes** events to the bus; a program **subscribes** | `anfs_bus_publish` / `anfs_bus_subscribe` if the library ever has them |
| RPC | the toolkit API: JSON-RPC 2.0, described by OpenRPC | a client **calls a method**: request, params, response, result, error, notification; a **streaming call**; read and write are grants; a ui **job** tracks one streaming call | unchanged |
| Signals | logs, metrics, traces over OTLP | a service **emits signals** | `anfs_signal_emit` if ever |
| Hooks | a script a program runs at a fixed point of its lifecycle (pcm's bind and upgrade hooks, an agent harness's) | a program **runs a hook** | unchanged |
| Records | items, questions, notices, reports, interactions | to settle (below) | |

So "publish" is the bus's only, "emit" telemetry's only, and a callback and an event may share a
name (the same moment, told two ways) but a callback is never "sent".

**Decided:** library functions are `anfs_<noun>_<verb>`, noun first as the CLI is (`anfs
organization add`), and each family's noun is singular: `anfs_events_*` becomes `anfs_event_*`
(`anfs_event_ls`, `_follow`, `_since`, ...) beside `anfs_callback_*` (the person, 2026-12-22).

**Decided:** the renames are one small cut right after anfs-25m4x's switch-over; the page is written
after it too, with the new commands (the person, 2026-12-22).

## The page

`core/docs/architecture/communication.md`, "How the parts talk" (architecture: how the pieces
connect; concepts is for the shared vocabulary): the table above, a diagram, one worked flow
(`anfs organization new`: a method called, callbacks invoked, events logged, published to the bus),
linking `architecture/signals-events-work.md` instead of repeating it. Listed in core/docs's README.

**Decided:** records (the person, 2026-12-22):
- notices are **posted**, not published: `dsm notice post`, its column POSTED BY ("publish" is the
  bus's only);
- `anfs interaction note` becomes `anfs interaction new` (`new` creates; "note" is "add a note to",
  as `anfs report note`);
- prose says **create** for every record, as the CLI's `new` (no "file an item");
- the ui's Home notice (anfs-f9uf9) becomes the Home **banner**: a notice is always the register's.
- Unchanged: ask, answer, wait (questions); state, promote (items); respond, final, withdraw
  (notices); close, reopen, note, wait (reports).

## What the cut touches

Kernel's libraries and every caller; the tools' commands and help (`dsm notice post`, `anfs
interaction new`); the OpenRPC schema and the generated SDK (`dsm.notice.post`, `anfs.interaction.new`),
re-vendored into the ui; the ui (the notice panel's form, the Home banner's views and names); the
skills that name them (dsm, anfs-interactions); core/docs; tests.

**Decided:** this cut comes after anfs-25m4x's switch-over and before the person's end-to-end test
of `anfs organization new` from the ui (anfs-fdmwe), so that test runs on the final names (the
person, 2026-12-22).

**Decided:** the cut includes an audit of every channel's naming, RPC above all: kernel, the SDK and
the ui, for anything naming a concept with another word than the table's, renamed to it. Known: the
ui's RPC client is `Anfs::CLI` (`containers/ui/lib/anfs/cli.rb`) though it runs no CLI (its methods
`read`, `list`, `call`, `request`, `stream`: a streaming call is `stream` today); packages' RPC
metadata says `cli_cmd --read`. The audit lists every finding and its new name in this item before
renaming (the person, 2026-12-22).

**Decided:** the SDK is in the cut: its OpenRPC schema (`dsm.notice.post`, `anfs.interaction.new`,
and whatever the audit renames), the generated Ruby client, its own names where the audit finds
them, a version bump, and the ui's vendored copy re-vendored (the person, 2026-12-22).

**Decided:** also in this cut (the person, 2026-12-22):
- `~/.config/anfs/organizations.yml` becomes `~/.config/anfs/machine.yml` (top key `organizations:`
  kept; `policy:` later, anfs-m1y4f): one file per layer, `machine.yml`, `organization.yml`,
  `space.yml`. Kernel's default becomes the default `machine.yml`, the same shape. The anfs `.env`
  settings files stay as they are. "machine", not "host": the layer is already called machine
  (`anfs organization list`/`show`); host is a machine seen from outside (cim).
- The audit: the event log's "host" scope is this machine's; rename it `machine`.
- Runtime: `ANFS_CORE_LIB`'s e2e tests find the kernel's library at `distro/` (one line); kernel:
  wsm's `space.schema.yml` describes `post_merge:` as `{<org>/<source>: [argv...]}`; runtime:
  `Denied` adds `anfs source add|remove|set` and `anfs organization add|remove|set`, and a test
  that Claude Code's sandbox keeps `~/.config/anfs` unwritable to a dispatched run (Antigravity's
  and Pi's gap recorded, not fixed).
