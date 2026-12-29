---
type: item
id: anfs-t6ra
title: "a user layer installed after the core layer stopped on the core layer's link"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-13T14:00:00+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# a user layer installed after the core layer stopped on the core layer's link

**Done** (core `0449385`, ppm 0.2.15, branch `fresh-install`): **a user layer installed after
the core layer stopped on the core layer's link** (2026-12-13, the Mac VM: rjayroach/anfs,
brought by core packages' bare `depends: [anfs]`, met core/anfs's `.config/anfs/anfs.env`,
"stowed to a different package", and ppm aborted every package). A link that is the same path
of another layer of the same package now follows the skip list's rule across runs: a lower
layer's is replaced (no `-f`) and dropped from its tracker, a higher layer's is left. A real file
in the way is still a conflict.

