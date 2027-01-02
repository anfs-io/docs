---
type: item
id: anfs-nwwkm
title: "cim after a reboot: the site agent's socket is gone and ssh falls back to site.pub, then hangs"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-19T14:41:39+08:00"
closed_at: "2026-12-24T18:02:29+08:00"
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

## Log

### 2026-12-24

- state: ready → done (claude-code)
- Fixed: extensions fd597f7 (cim 0.14.6): the site's ssh config fails before connecting when the agent holds no key (Match originalhost <site>'s names, !exec ssh-add -l: a ProxyCommand that says "cim site agent"), and runs in BatchMode with ConnectTimeout 10; site.pub is written 0600 (an existing 0664 one made 0600 when the agent starts); CIM_SSH_OPTS, host ssh, PIKVM_SSH_OPTS and ANSIBLE_SSH_COMMON_ARGS in BatchMode too. cim's own commands already start the agent from the key on disk (cim_agent_start). Test: cim.bats "the site's ssh config without its agent" (real OpenSSH -G, and a run to 127.0.0.1:1), Linux bench. Left: the boot order that starts the agent before anything uses it is anfs-m8dwu's; the proof on node2 after a reboot is the person's.
