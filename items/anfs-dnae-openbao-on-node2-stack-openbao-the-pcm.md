---
type: item
id: anfs-dnae
title: "OpenBao on node2: stack/openbao, the pcm container (Raft, static seal, self-init), TLS"
kind: plan
state: ready
needs: person
unit: secrets
priority: 1
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T21:21:07+08:00"}
---

# OpenBao on node2: stack/openbao, the pcm container (Raft, static seal, self-init), TLS

From anfs-avta (OpenBao as anfs's machine-secrets store), accepted by the person 2026-12-17
(yes to all but S3 keys, deferred); one of its slices (recommendation 12). Design there.

Checks: a reboot of node2 comes back unsealed; a Raft snapshot restores into a fresh container;
the daily snapshot lands on an NFS dataset on the NAS (not S3: deferred).

## Log

### 2026-12-18

stack@afc16fa (stack/openbao 0.1.0), stack@6c8ca99 (cim 0.10.0, kinds/pcm-openbao).

- **The container**: `server` and a `snapshots` sidecar, both OpenBao 2.7.3's image running
  `openbao-pcm` as the container's root (rootless podman: the account's own files). Raft at
  `$PCM_VOLUMES_HOME/openbao/raft`; the static seal; the first start makes `state/seal.key`,
  `root-token`, `snapshot-token` (0600, 0700 dir). Self-init: KV v2 `machine`, `transit`, `pki`,
  AppRole roles `cim` and `ctm` (20m/1h tokens), policies `cim`, `ctm`, `snapshot`, the orphan
  tokens pcm-root (policy root, no expiry) and pcm-snapshots (168h period), a canary.
- **Decided:** the state lives in pcm's volume, not `$PCM_STATE_HOME`: pcm has no hook before
  `up`, and an allowed mount from there does not exist on a first `up` (validate refuses it on
  Linux). It goes with the data on `pcm remove`/`reset`; never into a snapshot.
- Found: OpenBao refuses an audit device made through the API, self-init's too ("invalid
  request"): declared in the config instead (`audit "file"`). Raft will not come up with a unix
  listener alone ("cluster addresses not found"): the first start runs on a loopback TCP
  listener (`bootstrap.hcl`), issues the TLS listener's certificate from its own PKI as pcm-root,
  then restarts with `tls.hcl`. Reissued when due or when `OPENBAO_TLS_SANS` changes (SIGHUP
  reloads it; checked: a new SAN served without a restart). The image has no openssl.
- **Decided:** `restart: always`, not `unless-stopped`: podman-restart.service starts `always`
  containers at boot. The kind enables it and lingering. pcm-telemetry's `unless-stopped` may
  not survive a reboot (*unsure*: whether podman-restart.service takes it).
- Smoke run (podman, a temp HOME): up healthy in 9 s, `/v1/sys/health` 200 over TLS with
  `ca.pem`, pcm-root valid; down and up: unsealed in under a second; a snapshot by the sidecar
  and one by hand; `pcm run openbao -s snapshots -- drill`: the snapshot restored into a fresh
  container, unsealed by the seal key, pcm-root valid, the canary read. Memory: 21 MB.
- Tests: `bats containers/openbao/tests` (7, `bao` stubbed); cim's bench, with a venv:
  `pcm-openbao|pcm-telemetry|every playbook|kinds`, 10 pass (the play runs for real against a
  fake pcm, systemctl, findmnt and a TLS fake, `tests/fake-openbao.py`).
- The snapshots' NFS mount is the hosts layer's, and the truenas kind cannot make its share yet:
  anfs-3n6zd. By hand until then (the kind's README, "The snapshots share").

**Needs the person:** on node2, the checks: the NAS share and node2's mount by hand (the kind's
README), the `openbao` entry in `~/lab/cim/lab/services.yml`, `cim service plan|apply|verify
openbao`; then a reboot of node2 (verify again: unsealed), and copy `state/seal.key` off the host.
