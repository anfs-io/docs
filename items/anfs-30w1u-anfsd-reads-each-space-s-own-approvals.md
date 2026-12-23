---
type: item
id: anfs-30w1u
title: "anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says"
kind: bug
state: draft
unit: agents
after: [anfs-r43pk]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T01:10:44+08:00"}
---

# anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says

From anfs-r43pk (2026-12-24): approvals (`merge`, `install`, `push`: `auto < person`) are policies
(kernel `distro/lib/anfs/policies`): a subspace inherits them and may only tighten them. wsm
validate makes a looser one an error, but anfsd reads only each space's own `approvals:`, with no
cascade, so a subspace that states none gets anfsd's default rather than its parent's, and a
looser one is not held to the stricter. Runtime: read approvals through the cascade (the layers
wsm and agm read), tighten-only by the policies file, with a test of a subspace under a root's
`person`.
