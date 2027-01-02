---
type: item
id: anfs-3jn85
title: "A second machine joins an existing fleet: at setup or fleet join, its entry, its bus link to the hub"
kind: task
state: done
unit_id: i1bzyccu4i
name: nightjar
created_at: "2026-12-31T14:36:55+08:00"
epic_id: anfs-az85u
blocked_by_ids: [anfs-zc92a]
closed_at: "2027-01-01T13:54:20+08:00"
generated: {by: claude, at: "2026-12-31T14:36:55+08:00"}
---

# A second machine joins an existing fleet: at setup or fleet join, its entry, its bus link to the hub

## What (badger Q10, piece 3)

A second machine joins its organisation's existing fleet (Sapphire): at setup (offered when the organisation's fleet exists) or later by `fleet join`: the operations repository cloned, its node entry written and committed, and its bus link to the fleet's hub (holly anfs-1ny19: the join names the hub's role; cotton anfs-c0gi: zero-touch where it can be), scoped to the organisation (dresser anfs-74cd8's scoping). The hub sees it (`fleet node ls` on both machines), events cross. Never a tailnet change from an agent (tsm serve/join are the person's). Tests with fakes (two temp HOMEs, a fake hub).

## Log

### 2027-01-01

- state: draft → done (claude): merged (kernel cf2c2abf, extensions a4c2988): fleet join adds the host as a secrets reader and links the bus with --invite; the real join is the person's
- Built (job sled-fleet, kernel cf2c2abf, with anfs-zc92a's): setup's fleet step joins when the organisation has a fleet (or its space, installed at create, brings one: 73, joined instead); fleet join then makes this host's key and adds it as a reader of the organisation's secrets (anfs secret setup, reader add; --commit commits them in its .anfs, the person pushes; a host the secrets cannot take fails the join's last step with the reader's command); the bus to the fleet's hub (fleet.yml's hub:, holly's role): the hub's steps said (dvm invite <node> --owner <org> --spaces <org>, the root space: the whole organisation, dresser's scoping), fleet join <org> --invite <code> runs dvm join --no-push, the hub's dvm approve after; a joined machine's join does only these. Not built: zero-touch hub discovery (cotton), events across a real bus (the person's run). Tests (fakes: two temp HOMEs, a bare repo for GitHub, a fake secrets manager, a fake dvm for the hub): a second machine joins (entry committed, reader, the hub's steps, --invite, node list on both), setup's step on a second machine, the reader refusal.

### 2026-12-31

- Wires sardine's secrets slice (anfs-2sdwe): setup makes the host key and the organisation's empty secrets.toml; a join adds the host as a reader.
