---
type: item
id: anfs-zob9x
title: "tsm after pim: the host's Tailscale client only; the tailnet's control to pim, its values to fleet"
kind: plan
state: done
unit_id: umbxis6sgz
tags: [fleet]
name: soccer
created_at: "2026-12-30T05:57:22+08:00"
closed_at: "2026-12-30T06:45:53+08:00"
generated: {by: claude, at: "2026-12-30T05:57:23+08:00"}
---

# tsm after pim: the host's Tailscale client only; the tailnet's control to pim, its values to fleet

## Goal

The person (2026-12-30): now that the tailnet's control goes through pim (the `anfs/tailnet` blueprint on Tailscale's provider, jar anfs-boxs0) and fleet renders its values (badger anfs-gu7u9), what is tsm still for? It joined hosts to a tailnet; maybe that is no longer needed, or only for a person's own phone or computer. A review, then the person's answers, then the build items.

## What the review found

The review is this item's attachment: [the review](anfs-zob9x-tsm-after-pim-the-host-s-tailscale.review.md). Read only: no code changed.

- Nearly all of tsm is the host's client: it installs Tailscale, joins (`tailscale up`), sets the host's preferences (`tailscale set`), serves (`tailscale serve`) and reads (`status`, `serve status`). No provider can do any of that: Tailscale's API, and pim through it, never reach tailscaled on a host.
- Its control parts are small and mostly prose: `tsm help prereqs` and the prerequisite gate (tag owners, the SSH grant, the OAuth client), the dvm adapter's `approve` and `remove` (Tailscale's API with `TS_API_KEY`), and onyx's (anfs-qu9s8) admin API, never built but called by ui-kit's `Anfs::Writers` (`tsm.policy.show`, a method tsm does not have).
- What moves is tsm's input: the one `config.yml` every host shares (rjayroach's) and each host's hand-written `serve.yml` become fleet's rendering per node.
- The verdict: shrink tsm to the host's client, not retire it.

## Needs the person

**Decided:** (the person, 2026-12-30, "yes to all") Q1 b: shrink tsm to the host's Tailscale client; Q2: keep `tsm`, its description and the unit's objective reworded; Q3: fleet renders the join's values per node and links them, the package install stops joining and serving; Q4 a: `serve apply` removes only what tsm set that the file no longer declares; Q5: fleet is `serve.yml`'s one writer, cim's telemetry play through a fleet service (rws/technical's); Q6 a: a node's approval through pim, removal the adapter's API call; Q7: a person's phone or computer is a fleet device with its own login and no tsm, a person's laptop that is a fleet node joins by `tsm join`'s login mode (teal); Q8: the prerequisite gate, onyx's admin API and the ui's writers from tsm's policy go; Q9 a, b, c: `tailnet` a consumers' term, Tailscale's join and policy file always qualified, "this host" for "this machine".

The questions as asked:

1. Retire tsm or shrink it to the host's Tailscale client. Rec: shrink (b).
2. Its name. Rec: keep `tsm`, its description and the unit's objective reworded.
3. The join's values rendered by fleet per node and linked; the package install stops joining and serving. Rec: yes.
4. What `serve apply`'s removal removes. Rec: a, only what tsm set that the file no longer declares.
5. One writer of `serve.yml`, fleet; cim's telemetry play through a fleet service (rws/technical's). Rec: yes.
6. A tailnet node's approval through pim, removal kept as the adapter's API call. Rec: a.
7. A person's phone or computer: a fleet device with its own login, no tsm; a person's laptop that is a fleet node joins by `tsm join`'s login mode (teal). Rec: yes.
8. The control leftovers go: the prerequisite gate, onyx's admin API, the ui's writers from "tsm's policy". Rec: yes.
9. The words: `tailnet` a consumers' term; Tailscale's join and policy file always qualified; "this host" for "this machine". Rec: yes to a, b, c.

## Bears on

badger (anfs-gu7u9) Spec 3, 6, 7 and Q8; jar (anfs-boxs0); oboe (anfs-mh1cm) and its audit's tsm row; onyx (anfs-qu9s8); teal (anfs-4y7p); sprinkle (anfs-xa748); yam (anfs-aac8u); dream (anfs-0ha10) and bittern (anfs-dwzba), the ui's writers; sketch (anfs-twrei), who runs tsm on a remote node.

## Plan

The build (2026-12-30), the parts that do not wait on fleet's renders. One job, `soccer-client`
(kernel, extensions, sdk).

1. **The host's client** (Q1, Q2, Q3's second half; kernel `packages/tsm`): `tsm` and `anfs/tsm`
   kept, described as this host's Tailscale client (package.yml, `CLI_DESCRIPTION`, the README's
   opening, the unit's objective); its help and README say "this host" (Q9 c). The install only
   installs: `post_install` neither joins nor serves, it says the two commands
   (`tsm join`, `tsm serve apply`); `ANFS_TSM_AUTOJOIN` goes from `tsm.env`, the README and the tests.
2. **`serve apply` removes what it set** (Q4 a): each serve it sets is recorded in tsm's state
   (`~/.local/state/anfs/tools/tsm/serves.tsv`: port, path, target); an entry recorded, still
   served with that target and no longer declared is turned off (`tailscale serve --https=<port>
   --set-path=<path> off`), shown first under `-n`; one tsm never set, or one changed since by
   someone else, stays `kept`. Tests on a fake `tailscale`.
3. **The control leftovers go** (Q8): the prerequisite gate and its acknowledgement
   (`~/.cache/anfs/tools/tsm/prereqs-ack`, `show`'s `prereq_ack`); `tsm help prereqs` keeps the
   credential (the OAuth client, the secret) and points at the tailnet's policy file, pim's
   (`anfs/tailnet`), for tag owners and the SSH grant. The sdk's ui-kit: `Anfs::Writers` takes
   `ANFS_UI_WRITERS` only (no `tsm.policy.show`), re-vendored into kernel's `containers/ui`; the
   ui's README and the fleet plugin's Phone say so. onyx (anfs-qu9s8) logged: its admin API dropped.
4. **Approval through pim** (Q6 a): extensions' `anfs/tailnet` blueprint takes
   `authorized_devices` (device ids, `tailscale_device_authorization`), its output and its tofu
   test (mock provider, offline). tsm's adapter keeps `facts` and `remove`; `approve` goes, and
   dvm's contract with it: `dvm approve` says the node is authorized by the tailnet's deployment.
5. **The words** (Q9 a, b; domain-modeling): the consumers' glossary (kernel
   `docs/concepts/glossary.md`) gets **tailnet** (a tailnet join, the tailnet's policy file:
   Tailscale's words always qualified), and **host** avoids "this machine".

**Later**, filed as anfs-4erl5 (waits on wombat anfs-imyze and badger anfs-gu7u9's later parts): Q3's first half (fleet
renders each node's `config.yml`, rjayroach's shared one goes), Q5 (fleet the one writer of
`serve.yml`; cim's telemetry play as a fleet service, an interaction to rws/technical), Q7's login
mode for a person's laptop that is a fleet node (teal anfs-4y7p: its values from the node's entry).

**Undo**: each repository's commits reverted (`git revert`, the `Dsm-Item: anfs-zob9x` commits);
nothing migrated. The record `serves.tsv` is tsm's state: deleting it makes every serve `kept`
again. A host that relied on `ANFS_TSM_AUTOJOIN` runs `tsm join` once.

## Log

### 2026-12-30

- state: ready → done (claude)
- Tests: tsm.bats 57 and tailnet.bats 3 pass; dvm.bats 13 of 14 (anfs device is dvm, fails on main too); the kernel's changed set 300 passed, 16 failed, each also failing on main (registry 41-43,52,76,78,79; rpc-declared 13; system 6; job 1,4,13; isolation 9-10; settings 1; dvm 12); pim.bats 20 of 21 (12 fails on main); ui-kit 104 runs, the same 8 as main (host gems); the ui's suite in its dev image 3F 1E, main 4F 1E; fleet ui plugin 4 runs ok; anfs tool validate tsm, dvm: only main's fails (tsm serve list 99 wide, dvm _DVM_LIB_D); layering, ownership, calls ok. Not run: the tailnet blueprint's tofu test (no tailscale provider in pim's plugin cache; tofu init would reach the registry): pim validate ok, tofu fmt ok. Live: tsm --help and tsm status ok.
- Built 1-5, merged ff-only: kernel a9149500 (tsm: this host's client; install only installs, no AUTOJOIN; no prerequisite gate, help prereqs the credential; serve apply records what it sets in ~/.local/state/anfs/tools/tsm/serves.tsv and removes what it set that serve.yml drops, -n first), 381378b2 (dvm approve takes no tailnet step; the adapter is facts and remove), 632ad4d2 (ui-kit vendored at sdk d04b918), a78cb42b and its fix (glossary: tailnet; host avoids this machine); sdk d04b918 (Anfs::Writers ANFS_UI_WRITERS only); extensions 3b7039e (anfs/tailnet authorized_devices, tailscale_device_authorization). Core names no pim (layering): the words are "the tailnet's deployment (anfs/tailnet)".
- Plan written (1-5 now, the rest after wombat and badger); job soccer-client on kernel, extensions, sdk
- state: draft → ready (claude)
