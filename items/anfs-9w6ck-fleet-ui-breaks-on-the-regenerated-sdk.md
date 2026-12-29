---
type: item
id: anfs-9w6ck
title: "fleet-ui breaks on the regenerated SDK: views index typed results as hashes"
kind: bug
state: draft
unit_id: ui
created_at: "2026-12-24T11:20:55+08:00"
generated: {by: claude-code, at: "2026-12-24T11:20:55+08:00"}
blocked_by_ids: [anfs-ts6zw]
name: village
---

# fleet-ui breaks on the regenerated SDK: views index typed results as hashes

fleet-ui (kernel `containers/fleet-ui`) stays on the SDK it vendors (4ddeab8): the regenerated SDK (0.52.0-dev.1, da14f37 and after) returns typed results, and `views/nodes.rb` indexes `Fleet::Node::ListResult` as a hash (NoMethodError). Found by the agent removing the spaces-home settings (anfs-72pd1).

**Decided:** (the person, 2026-12-25) deferred: fleet-ui stays offline (it is not running on this Mac: pcm lists it stopped) until the refactoring (the validate family anfs-g2buy, the REST grammar anfs-gptfs) is done and the SDK is rebuilt; then its views move to the typed results with the other SDK users.
