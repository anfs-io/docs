---
type: item
id: anfs-gw0g
title: "cim telemetry: kind fixes, node_exporter and journal-upload, PVE webhook, TrueNAS"
kind: plan
state: dropped
unit_id: mgjj62c0y0
created_at: "2026-12-17T22:17:29+08:00"
closed_at: "2026-12-29T15:38:51+08:00"
generated: {by: claude-code, at: "2026-12-17T22:17:26+08:00"}
---

# cim telemetry: kind fixes, node_exporter and journal-upload, PVE webhook, TrueNAS

A slice of anfs-9rxb (telemetry for an RWS site), accepted by the person 2026-12-17; the design and
answers are there.

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): moved to rws/technical (it owns cim)

### 2026-12-24

- state: ready → done (claude-code)

### 2026-12-17

- cim 0.8.0, stack@3bed642 (on main, not pushed). Tests: tests/cim.bats 155/155 in cim's Linux
  bench (7 skip: no venv there, anfs-gmomz), the kinds' tofu tests 4/4 and 5/5; the four tests
  that run the plays for real (syntax, pcm-telemetry's play, its refusals, the cluster's telemetry
  tasks) pass on macOS with ansible-core 2.22 against a fake pcm, `tests/fake-pvesh.py` and
  `tests/fake-telemetry.py`. Nothing reached a real host.
  - **Decided: a new kind, `pcm-telemetry`** (a playbook), for pcm's telemetry on the site host:
    `telemetry: {kind: pcm-telemetry, host: node2, listen: 10.40.0.1}` (listen defaults to the
    host's target_ip; `retention: {traces: 168h, metrics: 90d, logs: 30d}` the defaults). It sets
    local.env (TELEMETRY_LISTEN, GRAFANA_ANONYMOUS=false, the retentions, GRAFANA_ADMIN_PASSWORD
    made once in the site's secrets, 0600), lingering, writes `scrape.d/cim-<site>.yml` (the file
    the container documents, not `pcm bind`: a bind job cannot label each target `host=`), runs
    `pcm up telemetry` as the account cim reaches node2 as (the backplane: cim's own), resets
    Grafana's admin to cim's password. The existing **`telemetry` kind stays** (it was never a VM:
    only Proxmox's metric server through the API, toward a collector at an address), fixed:
    `deployment.environment` from site.yml's new `environment:` (none when unsaid), syslog 1514.
    A site declares one; pcm-telemetry wins.
  - **Every play gets the receiver** (`sh/telemetry.sh`, `-e @<state>/telemetry.json`); its
    address is in the fingerprints of the Debian hosts and the cluster (moving it re-applies them;
    retention does not).
  - **Hosts**: role `telemetry_agents` on `debian:proxmox`: `prometheus-node-exporter` on
    `<target_ip>:9100` only, `systemd-journal-upload` via `journal-upload.conf.d/cim.conf` to
    `/insert/journald`; host-verify checks both.
  - **Cluster**: through the first member, `pvesh create|set /cluster/metrics/server/cim-otlp`
    (opentelemetry, http, 4318, gzip, `cim.site` + `deployment.environment`), and the PVE
    notification webhook **to VictoriaLogs** (`/insert/jsonline`, one JSON line per notification,
    stream `source=proxmox, fields.hostname`; not the collector: it has no plain-JSON receiver
    and these are logs, not metrics), webhook `cim-events` + matcher `cim-events`. Plan lines from
    `cluster/telemetry.json`; verify fails on any difference; taken away (- lines) when no
    longer declared; a `cim-otlp` of another type is refused. Unverified: the API's base64 for the
    webhook body and header, a rule-less matcher matching all.
  - **TrueNAS**: the truenas kind adds Graphite exporter `cim` (prefix truenas, namespace the entry)
    to the site host's 2003 through `reporting.exporters.*`. **Unverified API** (27.0's docs); a
    NAS without it is a note, a problem for verify.
  - **verify** (`cim service verify telemetry`): `proxmox_node_*` by `proxmox_node` from every
    Proxmox host and `node_uname_info{job="cim-node"}` by `host` from every Debian host in the
    last 5 min (VictoriaMetrics), logs by `_HOSTNAME` from every Debian host in the last 15
    (VictoriaLogs).
  - **node2's steps** (after the person pushes stack): `anfs src update stack`; site.yml
    `environment: lab`; services.yml `telemetry: {kind: pcm-telemetry, host: node2, listen:
    10.40.0.1}`; `cim host plan` then `cim host apply node2 pve1 pve2 pve3` (sudo for node2);
    `cim cluster plan` (+ cim-otlp, + webhook, + matcher) then `cim cluster apply`; `cim service
    plan telemetry` then `cim service apply telemetry`; after 5 minutes `cim host verify`, `cim
    cluster verify`, `cim service verify telemetry`, which should say "node2 (10.40.0.1):
    proxmox_node_* from pve1, pve2, pve3; node_* from node2, pve1, pve2, pve3; logs from node2,
    pve1, pve2, pve3". The NAS's Graphite: `cim service apply nas` once anfs-ug4q's VM exists.
    Watch: the victoriametrics container scraping node2's own 10.40.0.1:9100 through rootless
    pasta (unproven; verify names node2 if it cannot).
  - Gaps filed: anfs-xuaax (pcm cannot print PCM_VOLUMES_HOME), anfs-ro9hp (the Debian router as
    a network entry gets no agents), anfs-9zcl5 (pcm for the automation user on a site host that
    is not the backplane). Alerts stay deferred (anfs-9rxb's answers).

### 2026-12-18

- cim 0.8.1, stack@fa5d09b (on main, not pushed): two bugs from node2's run. pve1-3's resolv.conf
  named only 10.41.0.1 (the isolated storage network's dnsmasq, from a lease on the ring NIC), so
  apt resolved nothing, and the agents' `apt-get update` had `failed_when: false`.
  - **roles/resolvers**, a `Resolvers` play (debian:proxmox) before the agents, verify in
    host-verify.yml: lan_dns and site_domain set the way the host's network expects. Proxmox:
    `pvesh set /nodes/<node>/dns --search --dns1..3`, after a dhclient enter hook
    (`make_resolv_conf() { :; }`) and dhcpcd's `nohook resolv.conf` (when there) keep leases off
    the file. Debian: dhcpcd's `static domain_name_servers` / `domain_search` and `dhcpcd --rebind`
    (debian-13-netinst: DHCP on every NIC); systemd-resolved's drop-in with `Domains=~.`
    (debian-13's cloud image, the router: resolv.conf is resolved's stub, checked in
    /run/systemd/resolve/resolv.conf); the file itself when nothing manages it. Left, and said: the
    backplane (its network is its own; node2 is 10.40.0.1 itself) and a host that is a site
    resolver. A check run says "would set" (a changed task); `cim host plan` lines now name the
    tasks that would change. verify: the resolvers named are the site's (alone, but for
    resolved) and `getent ahosts deb.debian.org` succeeds.
  - **roles/apt_refresh** (telemetry_agents, bootstrap): fails "apt update failed: <first E:/W:
    Failed to fetch/Err: line>", enterprise.proxmox.com aside, and when /var/lib/apt/lists has no
    Packages files.
  - Tests: tests/cim.bats 161/161 in cim's Linux bench (11 skip: no venv there); the new real-play
    tests (Proxmox through fake pvesh, dhcpcd through a fake dhcpcd, the file, the skips,
    apt_refresh through a fake apt-get) and the parse test pass on macOS with ansible-core 2.22.
    Unverified on a real node: which DHCP client PVE 9's ifupdown2 runs (both handled).
  - node2's steps (after the person pushes stack): `anfs src update stack`; `cim host plan pve1
    pve2 pve3` (resolvers would set), `cim host apply pve1 pve2 pve3`, `cim host verify`; then
    this item's telemetry steps.
  - Filed anfs-yqaf1 (machine-images): pmm's isolated networks should not advertise DNS or a
    gateway (`<dns enable='no'/>`); not done here.

- 2026-12-18, node2: 0.8.1 failed on two things, fixed in 0.8.2 (stack c054257): resolvers' assert rendered `lnk_target` on a plain resolv.conf (ansible renders fail_msg even when the assert passes); host verify required journal-upload active, which it cannot be until the telemetry service (applied after hosts) listens off loopback: now a warning, the service's verify proves logs arrive.

- 2026-12-18, cim 0.8.4, stack@23fdd73 (on main, not pushed): three bugs from node2's PVE 9 run.
  - The matcher is `cim-events-all` (PVE keeps endpoints and matchers in one namespace: 400 on
    `cim-events`), still to the `cim-events` webhook; node2's leftover webhook with no matcher
    plans as one `+` line, the matcher alone.
  - The metric server's create failed PVE's connection test (rc 111) before the services layer
    starts the collector. Checked in pve-manager: `PVE/Status/OpenTelemetry.pm` overrides
    `test_connection` without `Plugin.pm`'s `return if $cfg->{disable}`, and the API calls it on
    create and set, so `--disable 1` does not skip it. Instead: `wait_for` from the node (3 s),
    and while the collector does not answer the server is neither made nor set, a note (not a
    problem; verify passes), and the next `cim cluster apply` makes it.
  - verify.yml's replication/HA `when:` is `(… | default(false)) is truthy` on both (replication
    is a dict); guests_verify.yml's uses are fine.
  - Tests: tests/cim.bats 163/163 in cim's Linux bench (12 skip: no venv there); the real-play
    tests (fake pvesh now has PVE's shared namespace and connection test) and the verify
    conditional pass on macOS with ansible-core 2.22.
  - node2: `anfs src update stack`; `cim cluster plan` (+ matcher cim-events-all, metric server a
    note), `cim cluster apply`, then the services layer, then `cim cluster apply` again for the
    metric server, `cim cluster verify`.

- 2026-12-18, node2 (cim 0.8.4): proven on rws-lab. Hosts: site DNS, node_exporter and journal-upload on node2 and pve1-3. Cluster: replication */5 and HA healthy, metric server cim-otlp, webhook cim-events plus matcher cim-events-all. Telemetry verify: proxmox_node_* from pve1-3, node_* and logs from all four. NAS (TrueNAS 27.0.1): pool tank mirror, NFS on the storage net, Proxmox storages nas-backups and nas-iso active on pve1-3. Snapshot `storage-telemetry` taken.

Closed done by the coordinator (2026-12-24, triage of the ready items): kind fixes, node_exporter, PVE webhook, TrueNAS: Done: cim 0.8.0–0.8.4 (23fdd73…), proven on rws-lab 2026-12-18.
