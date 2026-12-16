---
type: item
id: anfs-bfq9
title: "Enable systemd linger during install, not by hand (polkit, then sudo -n, else print)"
kind: task
state: ready
unit: config
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T21:50:22+08:00"}
---

# Enable systemd linger during install, not by hand (polkit, then sudo -n, else print)

The person's request, 2026-12-16 (relayed from bp1 by Rws-sg-main): after bp1's upgrade the bus
showed `linger off`; the person doesn't want to copy a command at install. Today it's manual
(core AGENTS.md "Services": "by hand; `anfs bus status` says so"; packages/nats/README.md:56;
lib/anfs/service.sh:145).

Shape: in lib/anfs/service.sh on Linux/systemd, when a unit is enabled and `loginctl show-user
"$USER" -p Linger --value` isn't yes: try `loginctl enable-linger "$USER"` (polkit's
set-self-linger often allows it without sudo), else `sudo -n loginctl enable-linger "$USER"`, else
print the one-line command as today, never failing the install or prompting. Opt-out
`ANFS_LINGER=false` in anfs.env. Docs (AGENTS.md, nats README) and bats (bus.bats stubs loginctl).
Maybe also lets the `su -l` "no user manager" case (anfs-2y2l) recover on a retry. Test on bp1
afterwards (sudo needs a password there: the polkit path).
