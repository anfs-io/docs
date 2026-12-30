---
type: item
id: anfs-yj9gd
title: "Each organisation's ssh hosts on a machine, from its fleet: not in another's package"
kind: idea
state: draft
unit_id: operations
name: inkblot
created_at: "2026-12-30T14:06:37+08:00"
tags: [fleet]
generated: {by: claude, at: "2026-12-30T14:06:38+08:00"}
---

# Each organisation's ssh hosts on a machine, from its fleet: not in another's package

## Why

The person (2026-12-30): rjayroach's `ssh` package (its private `.anfs`) carries `30-hosts.conf`, the ssh host entries rws uses to reach its nodes (BP1, node2, node3 and the like). They are rws's, for rws's work, sitting in the person's own layer on this Mac. oboe's audit (anfs-mh1cm) flagged it among rjayroach's fleet values. Each organisation should be able to put its own hosts into ssh on a machine, for its own use, without them living in someone else's package.

## Questions to settle with fleet

1. Where an organisation's hosts come from: derived from its fleet (each node's entry: host, user, address on the tailnet, jump host), so `fleet` writes them; or a resource of its own beside its spaces (wombat anfs-imyze's `resources/`).
2. How ssh takes several organisations' hosts on one machine: one `~/.ssh/config.d/<org>.conf` each (anfs/ssh already includes a config.d), written by whom (fleet at join and pull, or ssh's package from the organisation's resources), and how a name two organisations use is kept apart (a prefix per organisation, or refused).
3. Which machines get an organisation's hosts: every machine of a person in that organisation, the fleet's own nodes, or only those a policy names; what a machine that leaves the organisation loses.
4. Keys and users stay out of it (vsm and sardine's: anfs-ftkl4); the hosts file holds names and addresses only.

Today rjayroach's `30-hosts.conf` stays as it is until this lands (the person commits it to rjayroach's `.anfs`).
