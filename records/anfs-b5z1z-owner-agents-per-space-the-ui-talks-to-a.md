---
type: item
id: anfs-b5z1z
title: "A coordinator per space: the ui talks to it over the bus, a button starts one"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: cabin
created_at: "2026-12-20T14:35:19+08:00"
generated: {by: claude-code, at: "2026-12-20T14:35:12+08:00"}
---
# A coordinator per space: the ui talks to it over the bus, a button starts one

From the person (2026-12-20), out of anfs-hzhgq's chat-on-the-question: a space's questions are
best answered by the agent responsible for the space, which holds its context and uses subagents
as a terminal session does. The ui is how a person without Claude on their phone reaches it.
Also the base for the small-business template's department owners (anfs-yn1ip).

## The shape

1. **Talk over the bus.** The ui puts the person's message on the bus, addressed to the space's
   owner and tied to an item or question. The owner replies on the bus; the ui shows the thread
   beside the question. A settled answer is written with `dsm answer` (and `--decide`).
2. **Start a coordinator.** When no owner is running, the ui shows **Start coordinator**: it
   puts a start request on the bus and anfsd hands it to the space's launcher. Later the same
   request can come from an anfsd rule (`on: message.to_owner`, `wake: owner`), so a message
   starts the owner by itself.
3. **The launcher is a real terminal.** The launcher opens the coordinator in a terminal
   session: a herdr session per space (herdr already has `session list|stop`, `agent start`,
   `agent read`), or a tmux window. The person can attach from a terminal and see the same
   session the ui talks to. The person has seen tmux-resurrect bring Claude Code panes back after
   a restart: a resurrect file with one window per space, each running the coordinator, would
   bring every owner back with the machine.

## Layering

Core holds the contract: the message and start events, the thread in the ui, the anfsd rule, and
"a launcher starts the owner of space X". Stack holds the adapters: a launcher (herdr, tmux) and a
harness adapter (Claude Code; opencode or pi later) that turns a bus message into input to the
session and its reply back into a message. Core names neither.

## Notes

- Use the terminal for the launch, not for the messages. Typing into a pane (`tmux send-keys`)
  and scraping its screen is brittle. The message route is the harness adapter, a push into the
  live session or a resume by session id, with herdr's `agent read` as a fallback to watch it.
- A generated resurrect file depends on tmux-resurrect's own file format. The launcher can create
  the sessions directly (`herdr`/`tmux new-session`), and resurrect then saves and restores
  them as usual.
- One session, two inputs: the terminal and the ui feed the same conversation; the adapter
  queues messages, it never starts a second session.
- Permission prompts in a session nobody is watching go to the ui through anfsd's approvals.
- Needs a working harness sign-in on the host (anfs-umsto, paused, to be redesigned the same
  way) and a cap on how many coordinators run.

## Decisions

**Decided:** (the person, 2026-12-20)

1. herdr is the first launcher, as the more modern of the two; tmux can come later behind the same
   contract.
2. The button comes first, and the wake rule soon after: a message to a space with no owner
   running starts one by itself.
3. A coordinator runs all the time in every active space. What makes a space "active" is still
   to be defined.
4. The first end-to-end test is a spike space made from the small-business template
   (anfs-yn1ip), so this follows yn1ip's first template.
