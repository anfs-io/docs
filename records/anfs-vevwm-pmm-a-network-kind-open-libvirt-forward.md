---
type: item
id: anfs-vevwm
title: "pmm: a network kind open (libvirt forward mode open), and changing an installed network's kind"
kind: task
state: done
unit_id: vyc5p2ov6a
name: pastel
created_at: "2026-12-31T12:51:09+08:00"
closed_at: "2026-12-31T13:45:35+08:00"
generated: {by: claude, at: "2026-12-31T12:51:09+08:00"}
---

# pmm: a network kind open (libvirt forward mode open), and changing an installed network's kind

## Why

rws/technical (report 82718986, 2026-12-31): pmm has no network kind for libvirt's `<forward mode='open'/>` (it has nat, isolated and bridged): nat and route both refuse a connection from outside to a machine, and no host rule overrides that. rws needs it for public addresses into a nested lab (rws-xno2, first slice, before node2's lab network is made; the why and the trial are in rws-xno2's research attachment). Also: pmm cannot change the kind of an installed network, so a lab has to stop for it.

## What

1. A network kind `open` (libvirt forward mode open: no NAT, no firewall rules of libvirt's own; the host's routing and firewall decide), declared like the others, validated, with its README row.
2. Changing an installed network's kind: `pmm network` says what it takes (the machines on it stopped, the network redefined, restarted), plans it with -n, and does it on -y, never silently.
3. Tests with fakes on macOS (never libvirt here); lands in 0.53.0.

## Log

### 2027-01-01

- fixed: job pastel-fix, kernel 6c6a4bc0 (report bc4edf6c): pmm network install <project>_<key> makes a project's network from its pmm.yml before any machine; pmm rm removes only the networks its machines were on. network.bats 20/21 (12 fails on main too), machine.bats remove 6/6, run with ANFS_TESTS_PMM_PCM=1 per file (the person to confirm); fix suite skipped for load

### 2026-12-31

- state: draft → done (claude): landed in kernel 2c470f6a; reaches hosts with 0.53.0
- Landed in kernel 2c470f6a (rws report 82718986): kind open, and pmm network install -y changes an installed network's kind
  - `kind: open` (libvirt `<forward mode='open'/>`): declared with nat, isolated and bridged, validated as nat is, in help, completion, `network create --kind`, the pmm README's kinds table and AGENTS.md.
  - A change of kind between nat, open and isolated: `pmm network install <network> -y` (a project's own network too, by its installed name, as `pve_mgmt`). The machines on it that run are stopped, it is defined again (uuid, bridge MAC and reservations kept) and restarted, and they are started again. `-n` plans it (stop, define, restart, start). Without `-y` you get the plan and a refusal naming what would stop. An up refuses and names the command, and validate warns. To or from bridged is still remove, then install.
  - Tests: network.bats 20/20 except 12 (fails on main too); dry-run.bats 11/11. The machine.bats and project.bats failures (19, and 4) also fail on main. ownership, layering and calls pass. `anfs tool validate pmm`: only the `run -h` command-help fail, which is on main too.
