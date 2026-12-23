---
type: item
id: anfs-72pd1
title: "anfsd's and nats's state read around them: agm, wsm, anfs bug, anfs-bus, the ui, a hook"
kind: plan
state: draft
unit: agents
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T05:03:35+08:00"}
---

# anfsd's and nats's state read around them: agm, wsm, anfs bug, anfs-bus, the ui, a hook

## Spec

One tool keeps each kind (core AGENTS.md, "One tool keeps each kind"; anfs-860hm): anfsd's state
(`$ANFSD_STATE_HOME`: its runs, agents, pid, inbox), nats's (`$XDG_STATE_HOME/nats`: config, link
files, users) and the event log (`$ANFS_STATE_HOME/events`, anfs's) are read through their tools'
commands. The ratchet (core's `tests/ownership.sh`) lists these as debts with this item, 11 lines
of `.ownership-allow`:

- agm's bin and runs.sh (anfsd's runs, agents and pid: research 5, 14 lines), wsm's implode (deletes
  anfsd's state directory), anfs bug's report.sh (anfsd's pid, nats's `link.env`), anfs-bus (nats's
  server config and the event log's files), nats's bus piece (anfsd's log), the ui's compose.yml
  (mounts nats's reader credentials and the event log).
- extensions: the claude adapter's wsm hook (anfsd's inbox summary).

When this is done:

- When a tool needs a run, an agent, the inbox or the bus's state, it shall call `anfsd`'s,
  `anfs inbox`'s, `anfs bus`'s or `anfs event`'s commands; `.ownership-allow` shall have no
  `:anfsd:`, `:nats:` or `:anfs:events` line, unless the item that removes it is a contract (a
  mount the ui is given, declared by its keeper).

## Log

### 2026-12-24

- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): its anfsd, nats and
  event log debts.
