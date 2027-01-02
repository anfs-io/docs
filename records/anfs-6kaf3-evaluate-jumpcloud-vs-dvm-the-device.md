---
type: item
id: anfs-6kaf3
title: "Evaluate: JumpCloud vs dvm, the device manager (lift, gaps): what fits a small git-backed toolkit"
kind: idea
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [fleet]
name: emu
created_at: "2026-12-21T10:04:09+08:00"
generated: {by: claude-code, at: "2026-12-21T10:01:43+08:00"}
---

# Evaluate: JumpCloud vs dvm, the device manager (lift, gaps): what fits a small git-backed toolkit

## Spec

The caller, for the person, 2026-12-21: evaluate JumpCloud (directory, SSO, device management,
MDM, patching, policies, remote access) for ideas to lift into **dvm**, the narrow core device
manager of anfs-pz4sy (question 2: `devices/<name>/device.yml`, a device names its owner's
handle). The person used JumpCloud as an organisation-wide people-and-devices authenticator. Do
not recommend becoming it. Focus: lift, gaps. Everything below is a proposal (Claude,
2026-12-21); nothing is decided. Evidence: [the research](anfs-6kaf3-evaluate-jumpcloud-vs-dvm-the-device.research.md).

## Plan

**Verdict.** Nothing to adopt: JumpCloud is proprietary SaaS, priced per user, and its device
half is a root agent with a command channel. Lift four ideas: one owner per device
(`primarySystemUser`), how a device came (`provisioner: administrator|mdm|user`), posture as a
gate in front of access (conditional access), and every change as an event (Directory Insights).
Adapt its gate to what we own: the tailnet (device authorization, posture in grants), the bus
(a leaf user per device) and the ui. The one honest difference: its record is observed (only a
name is writable), ours is declared in git, with observations as events beside it.

| Area | JumpCloud | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Device record | `JcSystem`: hostname, serial, os, `osVersionDetail`, `fde`, `lastContact`, `agentVersion`, ~50 fields | none; dvm proposed (pz4sy Q2) | large | lift (narrow) | declared fields in git, observed ones as events |
| Owner binding | `primarySystemUser`, many users bound | hrm handles (ox8dn) | medium | lift | `owner:` one handle; no local accounts |
| Provenance | `provisioner.type` admin/mdm/user; `mdm.vendor` | none | small | lift | `enrolled_by`, `managed_by` (an MDM we do not run) |
| Enrolment | connect key: per admin, never expires, "not a secret"; user key 1 hour | tsm join (4y7p), keys (ceeb) | medium | adapt | one-time invite bound to the owner; approval by default |
| Agent | root, long poll, runs commands, accounts, sudoers, sshd | anfsd, bus (agents) | not a goal | ignore | a command channel into someone's laptop |
| Device groups | static or dynamic by attribute | none | small | adapt | `tags:` and selectors in a posture profile |
| Policies (config push) | screen lock, FileVault, updates applied | cim, ppm (stack) | not a goal | ignore | dvm checks, never configures |
| Posture | disk encryption, OS version, firewall, EDR | Tailscale default posture (pz4sy idea 1) | medium | lift | `dvm check`: a few local checks, an event |
| Conditional access | allow, MFA, deny on SSO and portal; deny wins | ui trusts the tailnet (zzmqe gap 4) | large | adapt | gate the tailnet, the bus, the ui; level is the ceiling |
| Device trust | certificate or JumpCloud Go | tailnet node identity | small | adapt | the node already is the device's certificate |
| Telemetry | System Insights: osquery tables (apps, Wi-Fi, USB...) | none | not a goal | ignore (watch osquery) | a life inventory; take only what a check needs |
| SSH | user keys to authorized_keys, sshd_config edits | none | small | adapt | record host keys (public); user keys are hrm's |
| Suspension | revokes all access; local logout at next login | hrm revoke planned | medium | lift | owner revoked: each device revoked, as events |
| Lock, erase, lost mode | queued commands; Linux erase wipes the disk | none | not a goal | ignore; adapt "lost" | lost = revoke and rotate, never touch the device |
| Patching, remote assist, password manager, LDAP, RADIUS | yes | ppm keeps tools current | not a goal | ignore | another product |
| Audit | Directory Insights, OCSF export, 15-90 days | core events, the bus log | small | lift | `device.*` events, kept in git history and the log |

**Ideas to lift** (land in dvm, unit agents until dvm has one): (1) declared vs observed: the
record in git, `device.posture` and `device.seen` as events, `dvm show` merges, no commit per
check; (2) one owner and provenance: `owner:`, `enrolled_by:`, `managed_by:` (an outside MDM,
noted, never acted on); (3) posture as a gate with a fallback: deny wins, unknown fails (as
Tailscale's unset attribute), a message says how to fix it (Tailscale's `onFailure`);
(4) suspension reaches the device's identities at once, server-side, nothing queued; (5)
expiring evidence: Tailscale's custom attribute `expiry` (Premium), else dvm's `checked_at` age.

### device.yml (proposed)

```yaml
# devices/jdoe-mbp/device.yml (made-up)
owner: jdoe                # a people/ handle, or the organisation's for its own hosts
kind: laptop               # laptop desktop server vm phone
os: macos                  # macos linux (family; the version is observed)
tier: joined               # pz4sy: standalone joined managed
state: active              # pending active suspended lost revoked (declared intent)
identities:                # kinds a setting (DVM_KINDS), as HRM_KINDS
  tailscale: n1a2b3CNTRL   # node id
  bus: jdoe-mbp            # leaf user name; never its password
  ssh: [SHA256:...]        # host key fingerprints, public
serial: C02XXXXX           # optional; private source only
posture: laptop            # a profile: which checks, which thresholds
tags: [dev]
enrolled: 2026-12-21
enrolled_by: jdoe          # self, or an operator's handle
approved_by: asmith
managed_by: none           # or the outside MDM's name
until: 2027-03-31          # optional: a contractor's end; dvm suspends after it
revoked: {at: , by: , reason: }   # or lost: {at:, reported_by:}
```

Never secrets, never observed values (OS version, last seen, posture results: events).

### Posture: the first checks, and the gates

First, macOS and Linux, each run locally by `dvm check` with stock commands (osquery optional):
(1) disk encrypted (FileVault, LUKS on root), (2) OS at or above a minimum per family (a
setting), (3) screen lock with a timeout (desktops), (4) Tailscale current and auto-updating
(from Tailscale's default attributes, nothing run), (5) firewall on (laptops; second wave),
(6) sshd: no password, no root login (servers). A stack package may contribute a check (a
posture-check contract in core; tsm's, agm's guard hook present). Honest limit: on a device
its owner controls, posture is hygiene, not proof; it says which device reported, not that it is
true.

Gates, lowest effort first: (a) **tailnet**: device approval on, dvm's `approve`, `suspend`,
`revoke` call the adapter (`POST /device/{id}/authorized`, `DELETE`); OS and Tailscale version in
`defaultSrcPosture` cost nothing; custom attributes only on Premium. (b) **bus**: the leaf user
is the device's; failing posture or `suspended` disables it on the hub (core/nats), which we own
fully. (c) **ui**: an operator action needs a signed-in person (zzmqe gap 4) *and* an active,
passing device. (d) **hrm level is the ceiling**: a device grants at most its owner's level;
posture and state only lower it, never raise it.

### Flows

- **Enrol, from the device**: an operator runs `dvm invite <owner>` (one-time, short-lived, bound
  to the handle); on the device `dvm enrol <invite>` gathers facts, runs the checks, writes a
  `pending` device.yml by PR or commit to the organisation's source; `dvm approve <name>`
  authorizes the node, issues the leaf user, publishes `device.approved`. The owner's own device
  at tier 3 (standalone) needs none of it.
- **Offboard**: `hrm revoke <handle>` (or `until:` passing) publishes `person.revoked`; every
  device the handle owns goes `revoked` (tailnet node deleted, leaf user removed, host key
  dropped from the organisation's known hosts), each an event; the records stay with `revoked:`.
  `dvm lint` flags a device whose owner has `left:` and is not revoked.
- **Lost**: `dvm lost <name>`: as revoke, plus a list of what the device held to rotate (vault
  items by name, tokens), and `lost:`; wiping is the owner's (Find My) or their MDM's.

### What dvm never does (proposed)

MDM (no Apple push certificate, no profiles), lock, erase or wipe, patching or installing
software, creating or taking over local accounts, sudoers or sshd edits, running commands on a
device, collecting apps, browsing, Wi-Fi or USB inventory, holding disk recovery keys.

### Layering (proposed)

Core dvm: the `devices/` type (standard parts 1, 2, 6; no install, read in place as hrm's),
lifecycle states, `device.*` events, the posture-check contract, and the provider contract that
hrm's invite uses (grant, revoke, list for audit), with core's own bus (nats) and ssh host-key
steps. Stack: the Tailscale adapter in the tailscale package (tsm), an optional osquery check
runner, Fleet never required. Core names no stack tool; `tailscale` as an identity kind is
already hrm's precedent (`HRM_KINDS`).

**Our distinct ground**: records in git with history, a bus for events, the person's level as a
ceiling, nothing on the device with root. **Behind**: everything that needs control of the device.

**Risks**: a stale record (lint and `dvm audit tailscale` against the provider answer it);
posture checks that lock the person out (an enforcement setting, Q3); Tailscale plan limits
(custom posture on Premium, finer roles on Standard); *unsure*: what JumpCloud's System Insights
cadence is; the Directory Insights retention per tier.

**Needs the person:** the recommendations below; "yes to all" is a valid answer.

1. **Declared vs observed**: device.yml holds only declared fields (above); observations are
   events. Options: this; observed fields written into the record. Recommendation: this.
2. **The field list** above for dvm 0.1, `identities` kinds as a setting (`DVM_KINDS`).
   Recommendation: yes; `serial` optional.
3. **Enforcement**: posture failing at first only warns (`DVM_ENFORCE=warn`), `deny` once the
   checks are proven on our own devices. Options: warn first; deny from the start (the secure
   default). Recommendation: warn first, one release, then deny as the default.
4. **First checks**: disk encryption, OS minimum, screen lock, Tailscale version; firewall and
   sshd second. Recommendation: yes.
5. **Gates**: tailnet authorization and the bus leaf first, the ui after zzmqe gap 4; level is
   the ceiling. Recommendation: yes.
6. **Offboarding**: pz4sy's `anfs leave` (hrm then dvm, in order) plus dvm reacting to
   `person.revoked`, and lint for drift. Options: leave only; event only; both.
   Recommendation: both.
7. **The never list** above as dvm's README's scope. Recommendation: yes.
8. **Layering** as above; osquery an optional stack check runner, Fleet not used.
   Recommendation: yes.

**Follow-ups proposed** (not filed): plan, agents (or a new dvm unit): dvm 0.1, the type, the
record, lint, `ls`/`show`; plan, tsm: the device adapter (authorize, delete, list, attributes);
task, agents: the posture-check contract; task, agents: write the answer to pz4sy Q2's open
offboarding question back there.

**Follow**: for anfs-pu32, "follow osquery: a one-shot `osqueryi --json` as a posture source
without a server; watch Fleet's Tailscale integration below Enterprise".

**Sources**: in [the research](anfs-6kaf3-evaluate-jumpcloud-vs-dvm-the-device.research.md),
all read 2026-12-21.
