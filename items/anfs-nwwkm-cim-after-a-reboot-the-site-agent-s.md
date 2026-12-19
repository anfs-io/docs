---
type: item
id: anfs-nwwkm
title: "cim after a reboot: the site agent's socket is gone and ssh falls back to site.pub, then hangs"
kind: bug
state: ready
unit: deploy
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T14:41:38+08:00"}
---

# cim after a reboot: the site agent's socket is gone and ssh falls back to site.pub, then hangs

Found restoring node2's lab after the 2026-12-18 crash (anfs-m8dwu; node2's session, 2026-12-19).
The cim site agent's socket lives under /run/user/1000/cim/sites/lab, which a reboot clears. ssh
to pve*.lab then fell back to `IdentityFile site.pub` and failed ("UNPROTECTED PRIVATE KEY FILE
0664 ... Permission denied"), and a check loop hung on it for 10 minutes. `cim site agent`
reloaded the key from ~/.local/share/cim/sites/lab/ssh/id_ed25519 (no op), good for 8 h.

Fix: cim's ssh (and every check that shells out to it) sees the agent missing and says to run `cim
site agent` (or starts it when the key is on disk), never falls back to the .pub as an identity;
ssh runs with BatchMode=yes and a ConnectTimeout so nothing waits on a prompt; the site's ssh
config never names a 0664 file. A host's boot (anfs-m8dwu's order) starts the agent before
anything uses it.
