---
type: item
id: anfs-iwpr3
title: "The inbox and approvals in agm: requests by the tools, performed by the CLI that answers"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-k3ehi]
name: mustang
created_at: "2026-12-24T02:38:11+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:07+08:00"}
---

# The inbox and approvals in agm: requests by the tools, performed by the CLI that answers

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 8 (§1's inbox and approvals jobs, §4) and the migration's
step 11.3, following the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: the inbox and approvals move to agm as anfs-1msga decided: `agm inbox`; a request made by
the command that needs it, performed by the CLI that answers; the policy through
`lib/anfs/policies` (the cascade, tighten only), the accepted copy in agm's state. anfs-30w1u's
runtime half is dropped, its fix goes here. This is anfs-x11ls's step 7 (`anfs inbox` into agm).

Why: anfsd performing an approved action is work, not delivery.

**Decided:** (the person, 2026-12-25) the inbox is agm's, as `agm message`: `agm message ls` (the
messages for the coordinator of the space at `.`; a SPACE, or `--to person` for the person's,
across spaces), `agm message show <id>`, `agm message answer <id>` (approve, refuse), `agm message
send --to SPACE`; filters, `--json` and paging as every list. One entry is a message (an approval
to give, work nobody handled, a report, a note between coordinators); the space is its address,
the coordinator or the person its reader, NATS only carries it. `anfs inbox` goes. Not "queue"
(it implies order, and the word is the bus's), not "inbox" (a place, not the thing in it).

The word: "message" goes into the consumers' glossary (kernel docs/concepts/glossary.md, How the
parts talk) in the same commit as the docs that first use it, when `agm message` lands: that
glossary says only what is true now. Draft: "message: something sent to a space's coordinator or
to you that may ask for an answer: an approval to give, work nobody handled, a report, a note
from another space. `agm message ls` lists them. Avoid: inbox, queue." The notification entry
("A message telling you of something") is then reworded so the word keeps one meaning.

The docs (the person, 2026-12-25): "how a message travels" is a second flow in kernel
`docs/architecture/communication.md`, beside "One flow, start to finish": "A message, start to
finish" (a command asks, the message is logged and carried, the coordinator or the person reads
it with `agm message ls`, answers it, the command that asked performs the step). Written when
`agm message` lands, in the same change, since that page says only what is true now.

## Log

### 2026-12-24

- agm message landed: ls|show|answer|send|summary in agm (kernel 6be51e29), anfs inbox deleted; callers moved (extensions c3a8588, anfs 5c171a2, events c0ebbb8, runtime deaa3f2); glossary's message and communication.md's flow
  Transport: today's path (anfsd answers no NATS request/reply). Reads through anfsd's library
  (anfsd_approvals, _approval_find/read/where, _policy_where, _unhandled, _run_read,
  _inbox_summary); answers and asks through the anfsd binary (anfsd inbox answer|ask); notes are
  agm's own state ($AGM_STATE_HOME/messages) with message.sent and message.answered events
  (message.sent in the default wake set). What anfs-1e99h replaces is logged there. Not done: the
  policy's move into agm (anfs-30w1u's fix); notes are not cross-host (a handler's, anfs-9h15d).
  Needs: an anfsd rebuild for runtime's new text; the SDK regenerated (agm.message.*, anfs.inbox.*
  gone; the dsm plugin calls agm.message.list by name until then); ppm to relink anfs/anfsd (its
  ~/.local/bin/anfs-inbox link now dangles).
