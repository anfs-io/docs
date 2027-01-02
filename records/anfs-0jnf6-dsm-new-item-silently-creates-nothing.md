---
type: item
id: anfs-0jnf6
title: "dsm new item silently creates nothing when the title starts with a dash"
kind: task
state: draft
name: shadow
created_at: "2026-12-23T07:43:26+08:00"
generated: {by: claude-code, at: "2026-12-23T07:43:26+08:00"}
---

# dsm new item silently creates nothing when the title starts with a dash

Found 2026-12-23: `dsm new item --kind idea "--commit for ..."` printed nothing, made no item and exited without an error (the title taken for a flag). Like titles over 100 characters (no id, silently), it must fail loudly: an error naming the cause, a non-zero exit. `--` before the title should also work.
