---
type: item
id: anfs-shm0
title: "install.sh failed on a fresh machine"
kind: bug
state: done
tags: [toolkit]
created_at: "2026-12-13T14:00:00+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# install.sh failed on a fresh machine

**Done** (core `0f664be`, anfs 0.3.4, branch `stack-tools-order`): **install.sh failed on a
fresh machine** (2026-12-13, a tart macOS VM): `anfs install system -y` was 69, "pcm is not
installed, and the stack has containers", because `stack_install` checked every kind's tool
before anything ran, and `system` installs core/pcm in its own packages and has `containers:
[core/ui]` (core `6ac190b`). A tool the stack's packages (its own or its stacks') provide now
passes the pre-check and is checked, and its kind's state read, once the packages have run; a
tool neither installed nor provided is still 69 before anything runs.

