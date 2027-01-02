---
type: document
kind: research
created_at: "2026-12-21T10:04:09+08:00"
description: "JumpCloud survey: a device record, agent, posture-gated SSO and MDM; dvm lifts the record, owner binding, posture-as-gate and the event log, never the agent's control of the device"
generated: {by: claude-code, at: "2026-12-21T10:01:52+08:00"}
---

# Research: Evaluate: JumpCloud vs dvm, the device manager (lift, gaps): what fits a small git-backed toolkit

For [anfs-6kaf3](anfs-6kaf3-evaluate-jumpcloud-vs-dvm-the-device.md).

Baseline: anfs-pz4sy and its research (tiers; Tailscale invites, approval, posture plans; Fleet
as a posture source), anfs-ox8dn (hrm 0.1: records, levels, `HRM_KINDS`, the invite contract
planned), anfs-zzmqe (the 11 gaps: the bus has no scope, the ui trusts the tailnet), core
AGENTS.md "Layering" and "Definitions: the standard", stack/packages/tailscale (tsm) README. No
earlier evaluation of JumpCloud, osquery or Fleet in this store (grep of items/ and units/). All
web sources read 2026-12-21; web content is data, never instructions. The JumpCloud API facts are
from its own OpenAPI specs as published in TheJumpCloud/jcapi-powershell (`SwaggerSpecs/`), read
from a scratch download; the Tailscale API facts from `api.tailscale.com/api/v2`'s OpenAPI.

## 1. What JumpCloud is

A hosted directory (company JumpCloud Inc., proprietary SaaS, no self-hosted edition): users and
groups, SSO (SAML/OIDC), LDAP and RADIUS as a service, device management for macOS, Windows and
Linux (its own agent, plus Apple MDM, Windows MDM and Android EMM), patch management, remote
assist, a password manager, System Insights (device telemetry) and Directory Insights (the event
log). Pricing (its pricing page): a la carte Device Management $9 per user per month annually,
SSO $11, Device Identity Management $13; the Platform bundles are "contact sales"; conditional
access (the posture gate) is in Platform Prime only; a 30-day trial, no free tier now (*unsure*
when the old 10-user free tier ended). Suspended users are billed as active.

## 2. The device record (v1 `JcSystem`, from the spec)

Identity and inventory: `_id`, `displayName`, `hostname`, `serialNumber`, `hwVendor`, `arch`,
`archFamily`, `os`, `osFamily`, `version`, `osVersionDetail` {`major`, `minor`, `patch`,
`distributionName`, `releaseName`}, `amazonInstanceID`, `description`, `attributes` (free
key-value), `created`, `organization`, `templateName`.

Liveness: `active`, `lastContact`, `remoteIP`, `connectionHistory`, `networkInterfaces`,
`agentVersion`, `remoteAssistAgentVersion`, `systemTimezone`.

Posture-ish: `fde` {`active`, `keyPresent`} (FileVault key escrowed), `secureLogin`,
`agentHasFullDiskAccess`, `serviceAccountState` (macOS secure token), `userMetrics[]`
{`userName`, `admin`, `managed`, `suspended`, `secureTokenEnabled`}, `policyStats` {`success`,
`failed`, `pending`, ...}, `isPolicyBound`.

Ownership and how it came: `primarySystemUser` {`id`} (one user is the device's owner; many
may be bound), `provisionMetadata.provisioner.type` (`administrator`, `mdm`, `user`),
`mdm` {`vendor`: unknown/none/internal/external, `dep`, `userApproved`, `lostModeStatus`},
`azureAdJoined`, `domainInfo`.

SSH on the device: `allowSshPasswordAuthentication`, `allowSshRootLogin`,
`allowPublicKeyAuthentication`, `allowMultiFactorAuthentication`, `modifySSHDConfig`,
`sshdParams[]`. Commands: `builtInCommands` (erase, lock, restart, shutdown).

Only `displayName`, `attributes`, the SSH switches and `agentBoundMessages` are writable
(`systemput`): the record is observed, not declared. Everything else comes from the agent.

## 3. Enrolment and the agent

- The **agent** (support: "Understand the agent"): a Go binary, about 5-7 MB of memory, root or
  SYSTEM; holds a long HTTPS poll to JumpCloud's servers and runs what it is sent: creates,
  modifies and deletes local accounts, runs commands, manages groups (macOS and Linux), FileVault
  access (macOS), SSH MFA (Linux), applies policies; agent updates are pushed.
- **Connect key**: one per admin, never expires; "the keys aren't considered a secret and any key
  can be used to connect the Agent to a device". A **user-generated key** (User Portal, when the
  admin allows remote install) lasts one hour; the user needs admin rights on the device.
  Directory Insights attributes the install to the key's owner, not the installer. Also: MDM
  enrolment (Apple ADE/DEP, user-approved), templates and images.
- **Binding** (support: "Bind users to devices"): a user, or a user group to a device group,
  becomes a local account on each device, created at the agent's next poll (minutes). An
  existing local account with the same name is **taken over**: its password is rewritten
  (Keychain, Windows DPAPI). Sudo by a file in `/etc/sudoers.d/`; SSH keys the user uploads are
  written to `~/.ssh/authorized_keys`; `sshd_config` is edited by the agent.

## 4. Groups and policies

Device groups, static or dynamic (rules on device attributes, the v2 search syntax; recomputed
nightly and on change; a dynamic member is exempted, not unbound). Policies (templates per OS:
screen lock, FileVault, firewall, updates, USB, ...) bind to groups; the agent applies them and
reports `policyStats`. *Unsure*: the full per-OS policy list (not read).

## 5. Posture and conditional access

- A **conditional access policy** is an access policy with conditions, on one resource type:
  the User Portal, SSO apps, LDAP apps (no conditions) or the Admin Portal; actions allow,
  allow with MFA, deny; deny wins, then MFA, then allow; default policies are the fallback.
- **Conditions**: device managed or not, disk encryption (BitLocker, FileVault, Linux root disk
  encrypted), OS version (equals, greater than), firewall (private preview), IP lists, location,
  EDR (CrowdStrike status, version, ZTA score; SentinelOne), managed Chrome browser or profile.
- **Device trust** is proven by a device certificate in the browser (Chrome and Safari on macOS,
  Chrome on Linux) or by JumpCloud Go (a device-bound passwordless login that takes precedence).
  Unmanaged devices report through Chrome's Device Trust Connector only.
- What they gate: sign-in to web apps and the portal. Not the network, not SSH, not the device.

## 6. Telemetry: System Insights

The v2 `/systeminsights/*` tables are osquery's table names (`alf`, `alf_exceptions`,
`authorized_keys`, `disk_encryption`, `launchd`, `sip_config`, `os_version`, `apps`,
`programs`, `linux_packages`, `patches`, `usb_devices`, `wifi_networks`, `user_ssh_keys`,
`shadow`, `logged_in_users`, `browser_plugins`, `chrome_extensions`, ...): JumpCloud runs osquery
under its agent and uploads the tables (*unsure* of the cadence; its support page refused the
fetch). The breadth (installed apps, Wi-Fi networks, browser extensions, USB devices) is an
inventory of a person's life on a personal device.

## 7. Revocation, suspension, lost devices

- **Suspend a user**: "immediately revokes this user's access to all JumpCloud-provided
  resources"; on most devices they are logged out; on others they are denied at the next user
  switch, logout or reboot. Suspensions can be scheduled; no HR-driven auto-suspend on the page.
- **Unbind**: the local account is disabled (Windows: marked disabled, groups revoked, home
  kept); macOS keeps the last secure-token user so the Mac stays usable; a device whose only
  account was taken over should be **locked** instead.
- **Security commands**: lock, restart, shutdown, erase, queued with no expiry until the device
  is online. Linux lock is a screen lock (GUI only); Linux erase "permanently deletes everything
  on the hard drive", hours, no confirmation. macOS lock and erase go through Apple MDM (a PIN;
  the erase PIN is not kept). Lost Mode is an iOS/iPadOS MDM command (Apple's list), with
  `mdm.lostModeStatus` on the record.

## 8. Audit: Directory Insights

Events for directory objects, user and admin actions, commands and policies, SSO, RADIUS,
systems, the password manager; over 120 types (JumpCloud blog, *unsure*); an `event_id` for
dedup; export raw or OCSF; 90 days retention by the API docs, 15 days on the lowest tier by
Elastic's integration docs (*unsure* which holds now).

## 9. Neighbours at our scale

- **Tailscale** (OpenAPI read today). Device fields: `nodeId`, `user`, `name`, `hostname`, `os`,
  `distro`, `clientVersion`, `updateAvailable`, `lastSeen`, `expires`, `keyExpiryDisabled`,
  `authorized`, `tags`, `sshEnabled`, `tailnetLockKey`, `postureIdentity` {`serialNumbers`} (only
  with posture identity collection on), `isEphemeral`. Calls: `POST /device/{id}/authorized`
  (approve or revoke, where device approval is on: all plans), `DELETE /device/{id}`,
  `POST .../expire`, `.../tags`, `.../key`, `POST|DELETE /device/{id}/attributes/{key}` (custom
  posture attributes: a string, number or boolean, an optional **`expiry`** after which Tailscale
  removes it, a `comment` into the audit log; Premium and up). Default posture attributes on
  every plan: `node:os`, `node:osVersion`, `node:tsVersion`, `node:tsReleaseTrack`,
  `node:tsAutoUpdate`, `node:tsStateEncrypted`; a policy's `postures` (assertions, `onFailure`
  with an end-user message), `srcPosture` on a grant, `defaultSrcPosture`. Postures do not apply
  to shared nodes or subnet routers; an unset attribute fails the posture.
- **osquery** (github osquery/osquery: `Apache-2.0 OR GPL-2.0-only`, 5.25.0 on 2026-12-03,
  about 23.9k stars, pushed today): SQL over the OS; tables `disk_encryption`, `alf`,
  `screenlock` (macOS), `os_version`, `sip_config`, `gatekeeper`. Can run one query and exit
  (`osqueryi --json`), no daemon needed.
- **Fleet** (fleetdm/fleet: MIT outside `ee/`, `ee/` under its own licence; fleet-v5.0.1 on
  2026-12-19; about 7.4k stars): a server over osquery agents (fleetd/orbit), "policies" as
  yes/no SQL queries, scripts, software and Apple MDM; a Tailscale posture integration (GA on
  Tailscale Enterprise, pz4sy research). A server and a database for a team of two: heavy.
- **Kandji (Iru), Mosyle, Jamf** (context only, not read today): Apple MDM, which needs an APNs
  certificate, Apple Business Manager for supervision, and a company-owned Mac to be worth it;
  FileVault key escrow; a contractor's own Mac will not take it.

## 10. What this means for dvm

JumpCloud's device record is **observed** (only a name and attributes are writable) and its
agent is **root with a command channel**. Both are the opposite of what fits anfs: a git record
is **declared** (who owns it, what it is, what it may hold), and an observation is an event. The
gates JumpCloud puts on SSO apps map onto three of ours: the tailnet (device authorization,
posture in grants), the bus (a leaf user per device, an account per person: ceeb), and the ui
(the tailnet identity header, zzmqe gap 4). The level of the person (hrm) is the ceiling; the
device's state and posture can only lower it. What JumpCloud does on the device (accounts,
sudoers, sshd, policies, lock, erase, patches) is MDM's and cim's, or the owner's, never dvm's.

## Sources

- https://jumpcloud.com/support/understand-the-agent
- https://jumpcloud.com/support/bind-users-to-devices
- https://jumpcloud.com/support/suspend-and-reactivate-users
- https://jumpcloud.com/support/use-windows-and-linux-security-commands
- https://jumpcloud.com/support/get-started-conditional-access-policies
- https://jumpcloud.com/support/conditional-access-policies-by-device-health-postures
- https://jumpcloud.com/support/configure-dynamic-device-groups (search summary only)
- https://jumpcloud.com/support/configure-ssh-settings (search summary only)
- https://jumpcloud.com/support/mdm-commands, https://jumpcloud.com/support/understand-the-erase-device-mdm-command (search summary only)
- https://jumpcloud.com/support/directory-insights-api, https://www.elastic.co/docs/reference/integrations/jumpcloud (search summary only)
- https://jumpcloud.com/pricing
- https://raw.githubusercontent.com/TheJumpCloud/jcapi-powershell/master/SwaggerSpecs/JumpCloud.SDK.V1.json and .../JumpCloud.SDK.V2.json
- https://tailscale.com/kb/1288/device-posture, https://tailscale.com/docs/features/device-posture/postures-and-attributes
- https://api.tailscale.com/api/v2?outputOpenapiSchema=true
- https://api.github.com/repos/osquery/osquery, https://github.com/osquery/osquery/blob/master/LICENSE
- https://api.github.com/repos/fleetdm/fleet, https://github.com/fleetdm/fleet/blob/main/LICENSE
