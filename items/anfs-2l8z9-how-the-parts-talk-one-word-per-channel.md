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

## Open

1. Records: the words for items, questions, notices, reports, interactions (the person: after the
   others are settled).
