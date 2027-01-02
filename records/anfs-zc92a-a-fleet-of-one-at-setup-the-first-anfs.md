---
type: item
id: anfs-zc92a
title: "A fleet of one at setup: the first anfs setup makes the organisation's fleet with this machine in it"
kind: task
state: done
unit_id: i1bzyccu4i
name: sled
created_at: "2026-12-31T14:36:45+08:00"
epic_id: anfs-az85u
blocked_by_ids: [anfs-qu6ti]
closed_at: "2027-01-01T13:54:10+08:00"
generated: {by: claude, at: "2026-12-31T14:36:46+08:00"}
---

# A fleet of one at setup: the first anfs setup makes the organisation's fleet with this machine in it

## What (badger Q10, piece 2)

Every installation is a fleet from its first setup (decided 2026-12-30 on badger): the first `anfs setup` of an organisation makes its fleet with this machine its first member: the operations repository found or made through wsm (the holder of the fleet, wombat anfs-imyze's `holds:`), `fleet.yml`, this node's entry (`fleet/nodes/<node>`, its id the host's bus name), the person's entry (spider anfs-0v0i6, the minimum). Asked once at setup only where a choice is the person's (the repository's remote, private by default); `-n` shows it all. Setup on a machine whose organisation already has a fleet does not make one: it offers piece 3's join. Tests with fakes (a temp HOME, a fake remote).

## Log

### 2027-01-01

- state: draft → done (claude): merged (kernel 764a3243..cf2c2abf): fleet create, setup's fleet step, anfs secret setup, wsm repo create; the real run on Cherry is the person's
- Built (job sled-fleet, kernel 764a3243..cf2c2abf, extensions a4c2988; merge pending its suite): anfs secret setup <org> (core's contract, the adapter's init; vsm's adapter answers it); wsm repo create SPACE NAME --url URL --instances (the entry, the clone on main with its id, never pushed); fleet create <org> (fleet.yml, hub this node, in the repository that holds instances, else one made through wsm with --url; 73 when the organisation has a fleet, 69 when nothing holds instances), joined and its secrets set up; anfs setup's fleet step (fleet's onboard: fleet, install.sh; after repo and backend; --fleet-remote asked only on 69; a failure fails setup); the agents door installs anfs/fleet (agents.yml), each layer's package once. Choices: the holder is main's instances: true repository (wombat's resources/ spike not merged); --url's space defaults to <org>/operations; the hub is the first node. Tests: fleet.bats 33/33, secret.bats, instances.bats, setup.bats 83 of 83 together; vsm 117/117; anfs tool validate fleet and wsm (wsm's grammar fail as on main); calls, layering, ownership exit 0.

### 2026-12-31

- Wires sardine's secrets slice (anfs-2sdwe): setup makes the host key and the organisation's empty secrets.toml; a join adds the host as a reader.
