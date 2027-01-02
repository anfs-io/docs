---
type: item
id: anfs-2y2l
title: "A package whose user service could not be loaded is recorded installed, and re-installs skip it"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:14:29+08:00"
generated: {by: claude-code, at: "2026-12-16T05:34:55+08:00"}
---

# A package whose user service could not be loaded is recorded installed, and re-installs skip it

## Spec

Found 2026-12-16 trying anfs-c0gi's option B: `anfs install chorus -y` in a Debian guest, first
from a shell with no systemd user manager reachable (pmm's provision step, `su -l`; anfs-fn05 made
it worse). core/nats's and core/anfsd's hooks call `anfs_service_load` (lib/anfs/service.sh),
which on failure prints

```
anfs: could not enable anfs-nats.service (no systemd user manager?); later: systemctl --user enable --now anfs-nats.service
```

and returns 0. That line went only to ppm's run log (`~/.local/state/anfs/runs/ppm-*.log`), not
to the install's output; the packages were recorded `installed`, the stack's summary did not
mention it, and a later `anfs install chorus -y` from a proper login said `already installed` and
left the bus and anfsd disabled and dead. `ppm install -r core/nats core/anfsd` fixed it.

Fix: a service that could not be loaded is a failed (or `degraded`) install the stack's summary
counts and that the next `anfs install`/`ppm install` retries (or `anfs doctor` reports: the
package installed, its service not loaded), and the warning reaches the terminal.

## Log

### 2026-12-16

- state: draft → done (claude-code): core 782c109, 8866639: a Linux unit that cannot start fails the hook; ppm records failed: and installs it again; paths.sh sets XDG_RUNTIME_DIR from /run/user/<uid> (found on the fresh guest)
