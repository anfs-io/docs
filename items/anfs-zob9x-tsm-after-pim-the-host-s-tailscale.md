---
type: item
id: anfs-zob9x
title: "tsm after pim: the host's Tailscale client only; the tailnet's control to pim, its values to fleet"
kind: plan
state: draft
unit_id: tsm
needs: person
tags: [fleet]
name: soccer
created_at: "2026-12-30T05:57:22+08:00"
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
