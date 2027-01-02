---
type: item
id: anfs-n5phd
title: "Security review before opening night: a full audit, our own credential mechanisms above all"
kind: task
state: draft
unit_id: 9s74kxc69o
name: merlin
created_at: "2026-12-30T16:19:51+08:00"
tags: [opening-night]
generated: {by: claude, at: "2026-12-30T16:19:51+08:00"}
---

# Security review before opening night: a full audit, our own credential mechanisms above all

## Why

The person (2026-12-30, answering mesa anfs-zud2s): "after the dust settles, but before opening night, we need the security review: a full audit of the entire thing, but also specifically around this mechanism. I'm wary of rolling our own security." The repositories are public now, unannounced: buyer beware until this is done.

## Scope

1. **A full audit of anfs** (the security-audit skill's full mode): the kernel, extensions, runtime, sdk, the ui, anfsd and dsmd's sockets and RPC, the bus, the hooks, the installers (ppm, psm, brew), what agents may run, secrets handling everywhere (vsm, fnox, pim's resolver, sardine when built), the public repositories' histories (gitleaks found four false positives in talc's moves; squash anfs-vjo8e puts it in pre-commit).
2. **Specifically the credentials we wrote ourselves**: mesa's GitHub App helper (JWT signing by openssl, the installation token exchange, the 0600 token cache and its directory, the temp key file, errors that never print a value, the git config it writes), sardine's store and fleet join's handover of a node's age key and secrets (mesa Q2), pim's resolver (cheese anfs-w1k16).
3. **Rolling our own, weighed**: for each mechanism, what established implementation exists (a maintained git credential helper for GitHub Apps, GitHub's own tooling, SOPS/age's own tooling, OpenBao) and whether we should use it instead of ours; the review recommends keep, replace or wrap.
4. A sanity check of the release path (vrm, the tap, trusted publishing, signing).

Done when every finding is fixed or accepted by the person in writing, before anything is announced.

## Log

### 2026-12-30

- RPC output leftovers (cnfs report b178c230 (4)): fixed. anfs rpc (kernel 8369b8e5 on main as 29ab993f's line) clears a call's files once answered and removes its pid-named directory on exit (trap; TERM, INT, HUP too); anfsd keeps a run's output in unnamed files (runtime 23c4a73) and sweeps gone anfs rpc processes' directories at start and every 10 min (cbf15cb). Counts in $TMPDIR, names only, nothing opened: before 4 (/private/tmp 0; cnfs had deleted the 702 and the 5); after the first restart 14 (11 the old anfsd's in-flight calls KILLed by its restart, 2 live); after the second start's sweep (removed 11) 1, of the older form under an hour (a resident anfs rpc started before the merge), which the 10-minute sweep takes once it is an hour old.
- The person's go (2026-12-30): anfsd's start sweep deletes the 702 leftover $TMPDIR/anfs-rpc.* directories on this Mac (107 non-empty, old call outputs, some with secrets; never opened) once the fix (job turret-rpc) lands.
