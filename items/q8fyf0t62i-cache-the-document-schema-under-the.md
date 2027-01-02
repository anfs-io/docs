---
type: item
id: q8fyf0t62i
title: "Cache the document schema under the schemas' hash, not loaded on every read"
kind: task
state: draft
unit_id: docs-cleanup
name: marshland
created_at: "2027-01-02T11:41:50+08:00"
generated: {by: claude, at: "2027-01-02T11:41:50+08:00"}
---

# Cache the document schema under the schemas' hash, not loaded on every read

## What

Found by spigot's build (43zj1tmiuo), 2027-01-02: the document schema is loaded by running the schema package's show on every read (cnfs unit show +31%); cache it under the schemas' hash.
