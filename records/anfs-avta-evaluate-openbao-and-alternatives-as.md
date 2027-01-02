---
type: item
id: anfs-avta
title: "Evaluate: OpenBao (and alternatives) as anfs's machine-secrets store (incorporate)"
kind: plan
state: done
unit_id: 9s74kxc69o
created_at: "2026-12-17T20:51:32+08:00"
closed_at: "2026-12-24T17:42:07+08:00"
generated: {by: claude-code, at: "2026-12-17T20:48:44+08:00"}
---

# Evaluate: OpenBao (and alternatives) as anfs's machine-secrets store (incorporate)

## Spec

The person, 2026-12-17, answering [anfs-8om8](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md)'s
recommendation 8: "a more robust secrets solution" (they named HashiCorp's Vault); then "an
evaluation of OpenBao (and alternatives) as the machine-secrets store". Everything must be free:
nothing in the stack costs money except Claude.

stack/fnox and stack/vsm serve a person's secrets. The coming needs are machines': cim's and
ctm's Proxmox API tokens; ctm's per-tenant tokens (privilege-separated, expiring, rotated);
OpenTofu state encryption keys; S3 keys for tofu state buckets on the NAS and tenants' bucket
keys; the toolkit API (`anfs rpc`) running a tool with its secrets; an audit trail.

Focus: incorporate (adopt or integrate), and how it fits fnox, vsm, pcm and ctm.

## Plan

The research, with the sources, the unseal options, the vsm mapping and the tofu config:
[anfs-avta-evaluate-openbao-and-alternatives-as.research.md](anfs-avta-evaluate-openbao-and-alternatives-as.research.md).

### Verdict

**Adopt OpenBao as the machine-secrets store, and keep 1Password/Bitwarden (vsm, fnox) for the
person.** OpenBao is Vault's API under MPL-2.0, run by the Linux Foundation (an OpenSSF sandbox
project), with monthly patch releases and 314 commits from 52 authors in the last 90 days. It
covers KV v2, transit (OpenTofu has an `openbao` key provider for it), PKI, AppRole and cert
auth, and an audit log, with nothing paid. Vault is ruled out by its BSL licence (an open
framework can't ship it, and RWS is a paid cloud). Infisical's and Bitwarden's free tiers lack
what matters here (rotation, audit, self-hosting). No Proxmox or S3 dynamic-secrets plugin
exists: ctm mints tenant tokens itself and stores them in Bao. **The real cost is unsealing**:
with the static seal (key from 1Password) nobody acts at a reboot. With Shamir, every reboot is
an outage until the person comes.

| Area | They (OpenBao / others) | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Store for machine secrets | KV v2: versions, metadata, policies per path | none: fnox reads 1Password (secrets, vsm) | large | **adopt** OpenBao | tools write and read secrets unattended, by the hundred |
| Encryption keys for tofu state | transit; OpenTofu's `openbao` key provider | pbkdf2 passphrase planned (anfs-8om8) | medium | **adopt** | per-tenant key, never leaves Bao, rotatable |
| Machine auth | AppRole, cert, JWT | `op` service account (stack/1password) | medium | **adopt** AppRole, cert later | headless, CIDR-bound, short TTLs |
| Audit | file, syslog, socket, http devices, fail closed | none for machines | large | **adopt** | every read of a tenant token recorded |
| Tools reach secrets | (fnox has a `vault` provider) | fnox `meta.fnox.wrap` (secrets) | small | **integrate** | tools keep asking fnox |
| The person manages them | Bao's UI and CLI | vsm, a plugin per backend (vsm) | medium | **integrate**: a vsm `openbao` plugin | one tool for every vault |
| Secrets under rpc | n/a | gap (anfs-8om8 rec 8, toolkit-api) | large | ours to build | same fix whatever the store |
| Proxmox dynamic tokens | no plugin exists | ctm (deploy, anfs-8om8) | n/a | **watch**; ctm mints, Bao stores | a custom plugin later if leases are wanted |
| S3 dynamic keys | MinIO-only community plugins, stale | cim/ctm (deploy) | n/a | **ignore** for now | the NAS's S3 server isn't picked; Garage has no IAM |
| HashiCorp Vault | BSL 1.1 (IBM) | n/a | n/a | **ignore** | licence |
| Infisical | MIT core; rotation, dynamic secrets, audit retention paid | n/a | n/a | **ignore** | free tier lacks the needs |
| SOPS + age | MPL-2.0, files in git; fnox has `age` | n/a | n/a | **lift** for break-glass | bootstrap secrets, not the store |
| Bitwarden Secrets Manager | self-hosting needs Enterprise | vsm's Bitwarden backend (person) | n/a | **ignore** | paid |

### Ideas to lift

1. **Static seal chained to 1Password** (OpenBao's own advice for it): the unseal key lives with
   the person's existing trust → secrets (decision of rec 3).
2. **Self-initialization** (`initialize` stanza): a fresh Bao configures its audit, mounts and
   policies on first start, no root token by hand → the pcm resource.
3. **A provider per mount**, like Bitwarden's per collection (`vault_provider`) → the vsm plugin.
4. **Mint outside tofu**: a token minted by API call never lands in tofu state → ctm (anfs-8om8).
5. **SOPS/age for break-glass**: a site's fallback state passphrase in git, encrypted → deploy.

### Our distinct ground, and where we are behind

Ours: the declare-and-wrap model (a package declares, fnox delivers, nothing in the shell), vsm's
rules over vaults, references in git. Bao doesn't replace it. It becomes one more backend under
it. Behind: anything a tool writes, rotates or audits.

### Risks

Bao sealed or down stops cim, ctm and every tofu plan. Lose the seal key and all data goes with
it, so keep two copies off the host. The static seal protects disks and snapshots, not root on
the site host. Fnox's `vault` provider shells out to a binary named `vault` (BSL): whether
`bao` can stand in is *unsure*. Divergence from Vault is growing. It's one more service to
upgrade and back up. Raft on NFS is untested (*unsure*), so data goes on local disk and
snapshots go to the NAS.

Was needed from the person (2026-12-17: yes to all but 10, below):

1. **The pick.** OpenBao for machine secrets; 1Password/Bitwarden stay the person's, under vsm.
   Or keep machine secrets in 1Password service accounts (no new service, no audit or minting of
   our own). Recommendation: OpenBao.
2. **Where it runs.** A pcm container `openbao` (a stack resource) on the site's host beside
   cim: node2 in the lab. Not on the cluster (cim needs its token to build the cluster) and not
   on the NAS. Storage: single-node Raft on local disk, with a daily `raft snapshot` to cim's
   bucket on the NAS. Or PebbleDB (no snapshot command). Recommendation: Raft, local, snapshots
   to the NAS.
3. **Unsealing.** (a) Shamir: the person unseals after every restart. (b) A static key in the
   container's STATE. (c) A static key fetched from the person's ops vault in 1Password at start,
   with recovery keys and a copy of the key in Private. Recommendation: (b) in the lab, (c) in
   production. The person acts only when 1Password can't be reached (`pcm up openbao` at a
   terminal).
4. **Machine auth.** One AppRole per tool (cim, ctm, the rpc host), its secret_id in the tool's
   STATE (0600), bound to the site host's address, with short token TTLs. Cert auth from Bao's
   PKI later. Recommendation: yes.
5. **fnox.** Tools keep asking fnox, through its built-in `vault` provider, with
   `credential_command` doing the AppRole login. The lab first checks `bao` standing in for
   `vault`. If it can't, ask fnox upstream for an `openbao` option. Recommendation: yes.
6. **vsm.** A vsm `openbao` plugin (a vault is a KV v2 mount, a provider per mount), in a
   stack/openbao package, after the lab. Recommendation: yes, as slice 5.
7. **rpc.** Confirm anfs-8om8's recommendation 8: `anfs rpc` runs a declared tool through `fnox
   exec`, which Bao makes work headless. Recommendation: yes, file it (toolkit-api).
8. **Tofu state.** OpenTofu's `openbao` key provider (transit): one key per cim site and one per
   ctm tenant, with a pbkdf2 fallback passphrase as break-glass (1Password, or SOPS/age in git).
   Recommendation: yes, replacing anfs-8om8's pbkdf2-only plan.
9. **ctm's tenant tokens.** v1: ctm mints each token through the Proxmox API (not tofu, so not
   in state) and writes it to KV `ctm/<site>/<tenant>/proxmox` with its expiry. `ctm tenant
   rotate` and `verify` warn before expiry. A Proxmox secrets plugin only if tenants come to
   fetch short-lived tokens themselves. Recommendation: yes.
10. **S3 keys.** cim and ctm make them through the S3 server's admin API and store them in KV.
    Revisit dynamic keys once the NAS's S3 server is picked. Recommendation: yes.
11. **Audit.** The file audit device on the container's volume, rotated. Shipping events to the
    bus or telemetry comes later. Recommendation: yes.
12. **The lab start on node2, then slices.** File these as plans in secrets, in order:
    1. *openbao on node2*: stack/openbao (the `bao` CLI) and the pcm resource (Raft, static
       seal, self-init: audit, KV v2 `machine`, transit, AppRole, policies for cim and ctm).
       Self-signed TLS. Checks: a reboot of node2 comes back unsealed, and a snapshot restores
       into a fresh container.
    2. *fnox on Bao*: the `vault` provider with `bao`, AppRole's `credential_command`, and
       `CIM_PROXMOX_API_TOKEN` moved into Bao for anfs-xd44's site.
    3. *rpc through fnox* (toolkit-api; recommendation 7).
    4. *tofu state on transit* for cim, then ctm (in anfs-8om8's slice 3).
    5. *the vsm plugin*.
    6. *production*: the static key from 1Password, recovery keys, a restore drill, audit shipping.

    Recommendation: yes.

### Follow-ups proposed (not filed)

- plans, secrets: slices 1-6 above (slice 3 is the toolkit-api task anfs-8om8 proposed).
- idea, secrets: upstream fnox, an `openbao` provider type or a `binary` field (if slice 2 needs it).
- task, deploy: anfs-8om8's research 4.4, state encryption through Bao (amend when slice 4 lands).
- idea, deploy: a Proxmox secrets engine plugin for OpenBao (only on recommendation 9's trigger).

### Follow

For anfs-pu32: "follow OpenBao: releases, the dedicated OpenTofu provider (RFC), PKCS#11/TPM
unseal; follow Proxmox secrets plugins". Proposed, not written there.

### Sources

All in the research file's "Sources", read 2026-12-17: OpenBao's repo (LICENSE, CHANGELOG,
docs), openbao-plugins, openbao.org, OpenTofu's state-encryption docs, fnox's vault provider
docs and `fnox provider add --help` (1.52.0), Vault's and the Vault provider's LICENSE files,
Infisical's LICENSE and pricing, Bitwarden's Secrets Manager self-hosting docs (from a search
summary), and searches for Proxmox and MinIO plugins. GitHub API figures (stars, contributor
totals) couldn't be fetched (rate-limited). Activity comes from a clone.

## The person's answers (2026-12-17)

Yes to all, except **10 (S3 keys): deferred**. cim and ctm need no buckets of their own (tofu
state is in Postgres, anfs-8om8 point 6 revised), so S3 waits until tenants need buckets
(anfs-sk5k). Point 2's daily Raft snapshot goes to an NFS dataset on the NAS, not a bucket, as
Postgres's backup does (anfs-k85i).

Closed done by the coordinator (2026-12-24, triage of the ready items): OpenBao as machine-secrets store: Answered 2026-12-17; slices filed (dnae done, 0pj3, z9ih, 2ee4, qnx7, j9te).

## Log

### 2026-12-24

- state: ready → done (claude-code)
