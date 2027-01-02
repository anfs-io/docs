---
type: item
id: anfs-s8v6a
title: "cim plan writes: records applies, discovers, and keeps its logs and run directories in the state"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-24T09:17:04+08:00"
closed_at: "2026-12-24T09:41:18+08:00"
generated: {by: claude-code, at: "2026-12-24T09:16:54+08:00"}
---

# cim plan writes: records applies, discovers, and keeps its logs and run directories in the state

From [anfs-ebmdf](anfs-ebmdf-commands-that-write-where-they-should.md)'s research, finding 1.

`cim plan`, `cim host plan` and `cim cluster plan` say "Changes nothing", but a host whose check
run found nothing to change was recorded as applied (`cim_plan_hosts_rerecord`, a host log line
with it), a stale discovery was run again (sudo nmap, discovered.yml, the ssh config), and the
plans' logs, the hosts' log sections, the check runs' findings (`cluster/*.json`), the plays'
vars files and the network and service entries' run directories, with the kept `tfplan`, were
all written into the site's state.

The fix: a plan writes nothing in the state. No record (the host is a note: its apply records
it), no discovery (an old one is said), no host log; what it makes goes to cim's cache,
`~/.cache/cim/sites/<site>/`, said in the help, and apply applies the kept plan there, in the
directory it was made in (the same backend.hcl, so the same state; `tofu plan -lock=false`).

## Log

### 2026-12-24

- Follow-up (extensions fb98bd7): -lock=false was there for the test "a plan leaves the site's files exactly as they were" (eab8af8's own comment: a lock "would write beside a local state"), not a plan waiting on an apply (cim's plans take cim's site lock, so a cim apply refuses them first) nor the test fake (it never locked). Real tofu 1.13.9 checked in the cim-tests container: a locked plan of a local state makes the state's directory, parents too, and leaves them; .terraform.tfstate.lock.info and an empty state it made are removed at unlock; an existing state is left byte for byte and mtime. The person's decision (2026-12-25): tofu's own locking, cim's site lock for cim's files only. Now cim plans take tofu's lock (-lock=false gone; no -lock-timeout, as nothing in cim waits on it). The fake tofu locks a local state as tofu does and refuses when held; the plan test excepts plan_tofu_owns, the state directories tofu's lock makes, each with why (directories only), checks a held lock refuses the plan and an existing state is left as it was, and fails on -lock=false and on the pre-eab8af8 records and logs. cim suite 200/200 and the kinds' tofu tests in the Linux bench; anfs tool check ok; ownership.sh 0 (extensions, kernel); layering.sh 0 (kernel; on extensions it fails on main as well, being stack).
- state: ready → done (claude-code): merged: extensions eab8af8
- (claude-code) Fixed in extensions eab8af8: a plan records nothing (a host with nothing to change whose last apply was from another fingerprint is a note: its apply records it), does not discover (an old discovery is said), writes no host log; its logs, vars files, the cluster check run's findings (CIM_FOUND) and the entries' run directories with the kept tfplan go to ~/.cache/cim/sites/<site>, said in the plan commands' help. tofu plans there with -lock=false and the same backend.hcl; apply applies the kept plan in that directory while fresh, and every apply and destroy drops it. Test: plan changes nothing (the site's files byte for byte and mtime). cim suite 200/200 in the Linux bench; anfs tool check as on main; ownership.sh 0.
