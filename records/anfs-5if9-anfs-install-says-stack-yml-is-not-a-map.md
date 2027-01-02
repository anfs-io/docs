---
type: item
id: anfs-5if9
title: "anfs install says 'stack.yml is not a map' when yq is not on PATH"
kind: bug
state: done
unit_id: 88snwjneq8
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:14:31+08:00"
generated: {by: claude-code, at: "2026-12-16T05:31:04+08:00"}
---

# anfs install says 'stack.yml is not a map' when yq is not on PATH

## Spec

Found 2026-12-16 trying anfs-c0gi's option B: in a Debian guest, run from a shell without brew's
PATH (anfs-l64j), `anfs install chorus -y` stopped with

```
anfs: stack stack/chorus: stack.yml is not a map
```

The file was fine; `yq` was not on PATH (it is brew's, `/home/linuxbrew/.linuxbrew/bin/yq`), so
the shape check's `yq ... -e` failed and the failure was read as "not a map". A missing yq should
say so (`anfs: yq not found`, exit 69), as the standard's missing-dependency message does, not
blame the file. Worth a look at every `yq -e` shape check in lib/anfs (and pcm/pmm's) for the same
reading of "yq failed" as "the YAML is wrong".

## Log

### 2026-12-16

- state: draft → done (claude-code): core 661692d: yq missing is 'yq is required (not on PATH ...)', exit 69, in a stack's load and pmm's validates
