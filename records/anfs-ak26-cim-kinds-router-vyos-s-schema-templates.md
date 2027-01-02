---
type: item
id: anfs-ak26
title: "cim kinds/router: vyos's schema, templates, firewall, tests; a lab run on rws-lab"
kind: task
state: dropped
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-fv7k, anfs-xd44, anfs-vkl9]
name: wagon
created_at: "2026-12-17T20:45:23+08:00"
closed_at: "2026-12-29T11:21:00+08:00"
generated: {by: claude-code, at: "2026-12-17T20:45:21+08:00"}
---

# cim kinds/router: vyos's schema, templates, firewall, tests; a lab run on rws-lab

From anfs-p6yf (a Debian 13 router instead of VyOS), the person's yes to all nine
recommendations, 2026-12-17: the design and research are there. Router legs come from
`cim network leg` (anfs-vkl9), not from ctm.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-p8ci (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-18

- cim 0.9.0, stack@c02ced0 (on main, not pushed): `kinds/router`. Tests in cim's Linux bench:
  the kind's `tofu test` 7/7 (vyos 5/5, telemetry 4/4 unchanged), `tests/cim.bats` 168/168 (12 skip: no venv), five new
  tests (verify.sh against a `qm` stand-in, the run directory, the telemetry plumbing). Not run
  against real hosts.
  - **Entry** (vyos's shape): `kind: router`, `image: {path|url|file_id}`, `members:
    {router1: {node}}` (two: a VRRP pair, keepalived unicast; one: `.40` as a second static
    address, keepalived off), `nat: {source, destination}`, `legs` (the guests' side, `leg1`..;
    `cim network leg` adds here later, anfs-vkl9), `firewall: {input, forward}` (extra nft
    statements), `dnsmasq: false`, `wireguard` (absent; peers and keys anfs-llj7), `files`, `nft`.
    FRR is disabled at boot (static routes in the network-config; EVPN later).
  - **Rendering**: cloud-init network-config (NICs matched by the fixed MACs, `set-name` lan /
    legN, addresses, routes, DNS) and user-data (the automation user with the site keys,
    nftables.conf from the image's baseline: input/forward drop, ssh from lan, VRRP from the
    peer, SNAT of the tenant supernet to `.40`, DNAT of the exposed block; keepalived.conf; no
    ICMP redirects; upgrade timers 03:00 / 05:00). Both snippets via cloud-vm (now takes an
    optional network-config); the network-config's hash and the image name are in the user-data,
    so any change replaces the VM.
  - **Image**: `image.path` on the site host, uploaded to each member's node by
    `proxmox_virtual_environment_file` (content type import, the HTTP API); disks on all.yml's
    `guest_datastore`, else `local-zfs` (anfs-trf70, for this kind; vyos untouched). Tag `cim`.
  - **verify.sh**: per member through its node (`ssh ansible@node sudo qm ...`, guest agent):
    running, agent ping, `cloud-init status` done, `nft` forward policy drop and the nat table,
    `ip_forward` 1, the member's and `.40` pinged from the node; a pair: keepalived active on
    both, `.40` on exactly one. `cim network verify` now writes `outputs.json` and gives a kind's
    verify.sh the site's agent (`CIM_SSH_OPTS`).
  - **anfs-ro9hp, done here**: with the site's telemetry, node_exporter (on the LAN address) and
    journal-upload (0.8.3's retrying drop-in) installed at first boot; lan_hosts keep
    `node_exporter`, pcm-telemetry scrapes them (`site.json` `lan_agents`). A network entry's
    site facts carry the receiver's address and VictoriaLogs port (moving it marks the network
    entries changed, as it does the Debian hosts); the services' do not.
  - Gaps filed: anfs-gdchr (`local` needs `snippets,import`: no layer sets it), anfs-sqx7g
    (pcm-telemetry's verify ignores the router's agents).
  - node2, rws-lab, site `lab` (after the push and `anfs src update`): once, `ssh pve1.lab sudo
    pvesm set local --content iso,vztmpl,backup,snippets,import`; `CIM_PROXMOX_API_TOKEN` from
    fnox (a `cim@pve` token). network.yml: `router: {kind: router, image: {path:
    ~/.local/share/pmm/exports/router-amd64-171ab4a72356b26d.qcow2}, members: {router1: {node:
    pve1}}, nat: {source: [10.42.0.0/16, 10.40.0.13/32]}}` (the /32 lets pve3 test through it);
    `cim network plan router`, `apply router`, `verify router`; then `cim cluster plan|apply`
    (replication of VM 1041) and `cim service apply telemetry` (its scrape). Internet through
    the router: `ssh pve3.lab 'sudo ip route add 9.9.9.9/32 via 10.40.0.41; ping -c3 9.9.9.9;
    sudo ip route del 9.9.9.9/32'` and `ssh pve1.lab sudo qm guest exec 1041 -- conntrack -L -d
    9.9.9.9` (src 10.40.0.13, reply to 10.40.0.40). The lab's topology: the uplink is vmbr0 on
    compute (10.40.0.0/24), gateway node2 (10.40.0.1, which NATs the lab out); there is no
    guests' side until a vnet exists (ctm, anfs-vkl9), hence the hairpin /32.
- cim 0.9.1, stack@d10809e (on main, not pushed): cim's own Proxmox API token, made by the cluster
  layer (anfs-j0v8: a credential cim makes is its own, recreated on a restore, as truenas's key).
  Through the plan's via member (pveum, roles/cluster/tasks/token.yml, filter apitoken.py): user
  `cim@pve`, role `cim` on `/` for the user and the token `cim@pve!cim` (privsep 1). The role,
  derived from the router, vyos and telemetry kinds' resources (not exercised on a real cluster):
  VM.Allocate VM.Audit VM.Config.{CDROM,CPU,Cloudinit,Disk,HWType,Memory,Network,Options}
  VM.PowerMgmt, VM.GuestAgent.Audit (PVE 9; VM.Monitor on PVE 8, whichever Administrator knows),
  Datastore.{AllocateSpace,AllocateTemplate,Audit}, SDN.{Use,Audit}, Sys.{Audit,Modify}
  (download-url, the metric server). The secret goes from `token add --output-format json`
  (no_log) to `~/.local/state/cim/sites/<site>/secrets/cluster/proxmox-api-token` (0600). A token
  with no kept secret: a `-` line and a note in `cim cluster plan`, deleted and made again on
  apply (which asks). tofu.sh: `CIM_PROXMOX_API_TOKEN` wins, else the file, else 69 naming `cim
  cluster apply`. `cim cluster verify`: GET `/api2/json/version` with the token from the site
  host (curl, the header on stdin; `-k` unless `proxmox.insecure: false`).
  - Tests: `tests/cim.bats` in the Linux bench, 173 (13 skip: no venv), five new; the real-Ansible
    ones (token tasks against the new `tests/fake-pveum.py`, the task-file parse, telemetry's) on
    macOS with a scratch venv: pass. Not run against real hosts.
  - node2, rws-lab: after the push and `anfs src update`, `cim cluster plan` (shows `+ api token
    cim@pve!cim`), `cim cluster apply`, `cim cluster verify`; then the network layer needs no fnox
    token.


- 2026-12-18, node2 (cim 0.9.3): proven on rws-lab. VM 1041 (router1) on pve1 from the router image; verify 8/8 (cloud-init, ruleset, nat, forwarding, .41 and .40 answer); replicated to pve2 and pve3 every */5 and under HA; pve3 reached 9.9.9.9 through it, source-NATed to .40 (conntrack). The role cim sufficed after +Datastore.Allocate. Fixes on the way: 0.9.1 token, 0.9.2 Datastore.Allocate, 0.9.3 node addresses, 0.9.4 cloud-init wait and node_exporter boot race. Snapshot `router` taken.
