---
type: item
id: anfs-5hcvl
title: "SDK and API gaps from partitia-anfs: not-found, typed writes, actor, speed, exec env, gem server"
kind: task
state: draft
unit_id: toolkit-api
name: crystal
created_at: "2026-12-23T13:11:06+08:00"
generated: {by: claude-code, at: "2026-12-23T13:11:06+08:00"}
---

# SDK and API gaps from partitia-anfs: not-found, typed writes, actor, speed, exec env, gem server

From cnfs's partitia-anfs engine, the anfs SDK's first consumer outside anfs (anfs-qprbt; built
2026-12-23 on the person's request, partitia b797326, not pushed). What the engine needed and
the SDK or the toolkit API lacks:

1. hrm and rsm are not on the API (people; reports are read from rsm's documents instead).
2. No not-found code: a missing item or space is a plain exit 1, so a client makes a second call
   to tell missing from failed.
3. `dsm new item` and `dsm new doc` commit nothing through the API (a client cannot ask for it).
4. `dsm question` and the write verbs return untyped results.
5. Paths disagree: `dsm show` gives a document's path absolute, `dsm doc` relative to the store.
6. Writes take no actor (`by:`) on `state` or `new item`: an app cannot say who acted.
7. Each call takes 0.8–4.8 s.
8. The SDK's `exec:` pipe passes the caller's whole environment to `anfs rpc` (pass a minimal one).
9. anfs-sdk is on no gem server, so a consumer's CI cannot install it.

## Log

### 2026-12-25

- cnfs's follow-up, the engine adapting as these close: cnfs-w3o9 (moved from anfs-qprbt)
