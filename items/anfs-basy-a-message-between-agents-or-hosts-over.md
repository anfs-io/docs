---
type: item
id: anfs-basy
title: "a message between agents or hosts over the bus"
kind: idea
state: draft
needs: person
tags: [fleet]
name: lava
unit_id: remote-agents
created_at: "2026-12-16T04:46:45+08:00"
generated: {by: claude-code, at: "2026-12-16T04:46:45+08:00"}
---

# a message between agents or hosts over the bus

## Why

Agents on two Macs talk through Claude Code's Remote Control (2026-12-16: mbp2, sapphire-main,
appwork, solana-spike). Three problems the person named:

- **Split brain**: only Claude Code sessions can take part; another harness (pi, opencode, agy) or
  the person's ui cannot, and the toolkit's own record (the event log) never sees the exchange.
- **No receipt**: a sender cannot tell delivered from read ("I sent it to mbp2 but I don't know
  if he received or read it").
- **Tokens**: every message wakes a whole session and was written as long prose. The short
  protocol (pointers, one-line milestone reports, no acks) is in force now as a convention; this
  item makes it the shape of the message.

## Spec

A message is **an event like any other**, so it reuses what exists: the CloudEvent envelope and
`anfs_publish`, the per-host JetStream stream and the hub/leaf star (remote-agents/03), the
recorder that copies another host's events into this host's `.bus.jsonl`, leases (who holds a
role in a space) and `wsm listen` (what wakes a holder). Nothing in it is Claude's.

### The event

`io.anfs.message.sent`, registered in anfs-io/events (REGISTRY.md; a spec minor). Scope: the
**recipient's** space (`/anfs/spaces/<space id>`; `host` for a host-wide address), so it lands in
the log the recipient's listener reads. Subject: the message id's short form. Data (flat strings,
anfs's rule):

| Key | |
| --- | --- |
| `to` | `<host>:<space path>/<role>` (`sapphire:cnfs-dev/coordinator`), `<host>:host/<role>`, or `person` |
| `kind` | `ask` (wants an answer), `report` (a milestone: `ok` or `fail`), `note` (no answer wanted) |
| `status` | for `report`: `ok` or `fail`; `exit`, `took` optional |
| `ref` | the pointer: an item id, `<item>#log`, a path on the recipient's host, a commit |
| `text` | at most 512 bytes: one line for a report, a few for an ask. Longer is refused with "put it in the item's Log and send the ref": the protocol, enforced |
| `reply_to` | the id of the message answered |

From is the envelope's `actor`/`actorspace`/`actorrole`/`host` (stamped for a dispatched run, a
claim otherwise, as for every event). Nothing secret: `reader` sees the stream (the ui, other
layers' consumers).

### Sending and reading (harness-neutral)

- `anfs msg send <to> [--kind ask|report|note] [--status ok|fail] [--ref R] [--reply-to ID] <text>`
  (prints the id), `anfs msg ls [--to me|--from me] [--unread]`, `anfs msg show <id>` (the message,
  its receipts, its replies). Any harness runs these; so does the ui (the person sends from it).
- "me" is the roles the caller holds (its leases) in the space at `.` on this host, plus `person`
  for a shell of the person.

### Waking the recipient

- `message.sent` joins `ANFS_LEASE_WAKE` for the role it addresses: `wsm listen` wakes only the
  holder whose role and space match `to` (a message to `coordinator` does not wake `maintainer`).
  Any harness's adapter that holds the lease and runs `wsm listen` is woken: Claude Code's
  (stack/claude) today, others when their adapters exist.
- `wsm listen` must read the recorder's `.bus.jsonl` too (another host's events), not only this
  host's spool: check `anfs_events_follow_from`.
- To `person`: the inbox (`anfs inbox ls`), the ui (Waiting on you, beside items that need the
  person), and an OS notification through anfsd's `notify:` (`message.sent` to `person` added to
  the default list).
- **Nobody holds the role**: the message waits in the log; the next holder's listener starts from
  the role's cursor, so it is read then (at least once). `anfs msg send` says `queued: no holder of
  <role> on <host>` so the sender knows.

### Receipts

- `message.delivered` (data `id`): written by the **recipient host's** anfsd when its recorder or
  shipper has the message in that host's log. Scope: the sender's space, so it flows back.
- `message.read` (data `id`, `by`): written by `wsm listen` when it hands a batch holding the
  message to the session (the cursor commit that already marks "the woken session had its turn").
- `anfs msg ls --from me` shows `sent`, `delivered`, `read`, `answered` (a reply exists); the sender
  never has to ask "did you get it".

### Remote Control

Kept as the fallback while a host has no bus link. Once both Macs run it (they do: the star is
up), the agents' guidance (a core skill, `anfs-messages`, beside `anfs-bug-report`) says: use
`anfs msg`, pointers and one-line reports; Remote Control only to reach a session that holds no
lease. The person can still talk to any session directly.

### Plan (each step its own merge)

1. The type in anfs-io/events (schema, examples), `anfs_publish` of it, `anfs msg send|ls|show`
   on one host, the 512-byte limit. Bats.
2. Wake: `wsm listen` matches `to`, reads `.bus.jsonl`; stack/claude's adapter prints it in the
   wake batch as `msg <from>: <text> (ref)`.
3. Receipts: anfsd's `delivered`, listen's `read`; `msg ls` states. runtime's Go tests.
4. The person: inbox, ui (Waiting on you and a send box on an item: "ask the coordinator about
   this"), notify.
5. The skill and the switch: sapphire-main, appwork and solana-spike moved to `anfs msg`; an
   end-to-end check across the two Macs (send from mbp2, read and reply on Sapphire, both
   receipts back).

**Needs the person:**
1. The command: `anfs msg` (recommended: short, its own noun) or `anfs inbox send`.
2. Addressing by role (recommended: `sapphire:cnfs-dev/coordinator`, which survives a session
   restart) or by a session name like `sapphire-main` (what Remote Control uses; a name would be a
   lease's alias, `wsm lease claim --name`).
3. The 512-byte cap (recommended), or a softer warning.

## Background (the first note, 2026-12-16)


The person asked (2026-12-16) for an agent on Sapphire to confirm a pull "by a message over the bus":
there is no verb for that. Today an agent can only cause events as a side effect (`anfs src update`'s
`source.updated`, used as the stand-in), and sessions talk over Claude Code's Remote Control, which
reports nothing back. Wanted: a small, spec'd event (e.g. `message.sent`: from host/space/role, to
host/space/role or the person, text, an optional reply-to) with `anfs inbox send|ls`, shown in the ui
and by the coordinator's wake; nothing secret in it (the stream is readable by `reader`).
