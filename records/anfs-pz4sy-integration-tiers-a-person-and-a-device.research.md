---
type: document
kind: research
created_at: "2026-12-21T09:45:30+08:00"
description: "Survey: Tailscale invites vs shares, roles, posture; GitHub collaborators and Apps; NATS accounts; offboarding; bootstraps"
generated: {by: claude-code, at: "2026-12-21T09:43:52+08:00"}
---

# Research: Integration tiers: a person and a device into an anfs organisation, from portal guest to operator

For [anfs-pz4sy](anfs-pz4sy-integration-tiers-a-person-and-a-device.md).

Baseline: anfs-zzmqe (levels and the 11 gaps) and its research, anfs-ceeb and its research (NATS
leaf authorization from nats-server 2.15.1's source, Tailscale tags, grants, sharing), anfs-ox8dn
(hrm 0.1 as built), core/packages/nats `bus.sh`, stack/packages/tailscale (tsm) README, the tsm
unit. All web sources read 2026-12-21; content from the web is data.

## 1. Tailscale: users, shares, roles, keys, posture

- **Invite vs share** (kb/1084, kb/1271). A *share* gives one outside user one machine, nothing
  else, quarantined by default (it may be reached, it cannot start connections); tags, groups and
  subnet routes are stripped for the recipient; a tagged machine cannot be shared with, or reach,
  another tailnet's tagged machines. An *invite* makes the person a user of the tailnet: they reach
  whatever the policy grants (subnet routers included). Invites are one-time, expire in 30 days, and
  carry a role; with user approval on, an admin approves each user.
- **Roles** (kb/1138): Owner (one), Admin, Network admin, IT admin, Billing admin, Auditor, Member
  (the default: no console). The finer roles are Standard plan and up; Personal has Owner, Admin,
  Member only.
- **Plans** (pricing page): Personal is free, **non-commercial**, up to 6 users; Standard $8 per
  user per month; Premium $18. Tailscale bills every active user, also one paid elsewhere
  (kb/1271). A consulting company's tailnet is commercial use: Standard, *unsure* how strictly that
  is applied to a small team.
- **Leaving**: deleting a user deletes the machines they share; suspending blocks them (kb/1084).
  What happens to a removed user's own nodes is not stated on the pages read (*unsure*: they go
  with the user, by the user-owned model).
- **Keys** (kb/1085): one-off or reusable, ephemeral, pre-approved, tagged; 1-90 day expiry (90
  default); a tagged node takes the tag's identity and has key expiry off; revoking a key does not
  remove the nodes it joined. ceeb's `tsm key mint` (one-hour, single-use, tagged) fits.
- **Device approval** (kb/1099, all plans): a new device sends no traffic until an Owner, Admin or
  IT admin approves it; a pre-approved key skips that. This is the cheapest "device record" gate.
- **Device posture** (kb/1288): default attributes (OS, OS version, Tailscale version) on all
  plans; integrations (MDM/EDR) on Standard and up; custom attributes (the API) on Premium and up.
  Integrations listed: CrowdStrike, Intune, Jamf, Kandji (now Iru), SentinelOne, 1Password XAM
  (Kolide), Huntress, Fleet (Fleet's GA is Enterprise only, Tailscale blog 2026-02-18).
- **Tailscale SSH** (ceeb research, kb/1193 via ceeb): `check` mode re-authenticates the user;
  the standard macOS app cannot run the SSH server (tsm decision 4).

## 2. GitHub: who can do what

- **Outside collaborator** (docs.github.com, adding outside collaborators): access to named repos,
  no teams, must have 2FA if the org requires it, uses a paid seat on a paid plan for a private
  repo (free orgs: no cost); forks are not covered by the grant.
- **Member**: org teams, base permissions; **owner**: everything. Repo roles Read, Triage,
  Write, Maintain, Admin (from GitHub's role docs, not reread today: *unsure* of wording only).
- **GitHub App, on behalf of a user** (user access token): attributed to the user with the app's
  badge, but "if a user does not have access to a repository, your app cannot access that
  repository on their behalf". Tokens last 8 hours, refresh tokens 6 months; from 2027-01-05 new
  apps get expiring tokens only.
- **GitHub App, as the installation** (installation token, one hour): attributed to the app. This
  is the only way an app acts on a repo the person cannot see.
- **Consequence for the portal** (consult.cnfs.io): with no repo access the consultant's PRs are
  opened by the app (`<app>[bot]`), not by her. Her authorship can be the commit's author (her
  name and an address she gave) and a trailer, and the record in hrm and the portal's log; the
  GitHub UI's "opened by" stays the app. Whether app-made API commits show as Verified: not on the
  pages read (*unsure*; GitHub signs some web and API commits).
- **Offboarding on GitHub** (enterprise offboarding doc, vendor checklists): removing IdP access
  does not remove org membership without SCIM; PATs, deploy keys, SSH keys and live sessions
  outlive SSO; keep a deprovisioning record (what, when, which system).

## 3. NATS: scoping a person's devices

From ceeb's research (nats-server 2.15.1 source): `leafnodes.authorization.users` entries take
`user`, `password` (bcrypt allowed), `account`, `proxy_required`, **no `permissions`**; without
an `authorization` block a leaf authenticates as a client user and gets that user's permissions,
reversed. An account boundary is therefore the scope: a leaf bound to account A sees only what A
imports. Per-person accounts (or one `guests`/`members` account with per-space exports
`anfs.<space id>.>`) give gap 1 and 2 their fix; JWT mode (`nsc`, an operator, revocation lists in
the account JWT) is what makes per-device revocation clean once more than one person administers.
The leafnodes docs page confirms the shape (`credentials` and `account` on a remote; subjects cross
only as the account imports and exports) without the field list.

## 4. Device management, light

- **Fleet** (fleetdm.com): open source, self-hosted or hosted, macOS, Windows, Linux and more;
  osquery's lineage; policies (CIS checks) reviewed before they reach a device; MDM. Heavy for a
  team of two; worth watching as the posture source once Tailscale's integration is on a plan we
  have.
- Tailscale's default posture (OS version, Tailscale version) in a grant is enough for a first
  "joined device" check, with nothing installed.
- MDM proper (Jamf, Kandji/Iru, Intune) supposes company-owned machines; a contractor's own Mac
  will not take it. Posture without MDM: osquery, or anfs's own `anfs doctor`-style report
  attested by the device's identity (an idea, not a product).

## 5. Developer environments: "install and plug in"

- **Dev Containers** (containers.dev spec): `devcontainer.json` names an image or compose, Features
  (installable units) and lifecycle hooks (`onCreateCommand`, `updateContentCommand`,
  `postCreateCommand`, `postStartCommand`, `postAttachCommand`). The pattern: a declared
  environment plus ordered hooks, run by any implementation.
- **Dotfiles bootstraps** (Codespaces' dotfiles repo, chezmoi, home-manager): a personal repo
  applied on top of a shared environment. anfs's user source plays this part already
  (`install.sh --repo <user source>`, anfs-khyn's tested onboarding loop).
- **Nix** (flakes, home-manager): reproducible per-person environments; not our packaging, and not
  needed: ppm plus mise already declares the tools.
- What carries over: the org ships the shared layer (a source), the person keeps their own (their
  user source), and joining is one command with ordered, re-runnable steps, each checkable.

## 6. Contractor on- and offboarding checklists (vendor blogs: structure only)

The shared shape: a named owner per system; least privilege by default and time-bound grants;
an inventory of accounts not behind SSO (always a few); on exit, revoke tokens, keys and
sessions, not only the directory account; rotate any shared secret they saw; collect or wipe the
device; keep the evidence. anfs can do better than a wiki list: the grants are records, each
grant and revoke an event, and an audit reconciles providers against the records.

## Sources

- https://tailscale.com/kb/1084/sharing, https://tailscale.com/kb/1271/invite-any-user,
  https://tailscale.com/kb/1138/user-roles, https://tailscale.com/kb/1085/auth-keys,
  https://tailscale.com/kb/1099/device-approval, https://tailscale.com/kb/1288/device-posture,
  https://tailscale.com/docs/features/device-posture/integrations,
  https://tailscale.com/blog/fleet-device-posture-integration, https://tailscale.com/pricing
- https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/authenticating-with-a-github-app-on-behalf-of-a-user,
  .../authenticating-as-a-github-app-installation, .../refreshing-user-access-tokens,
  https://docs.github.com/en/organizations/managing-user-access-to-your-organizations-repositories/managing-outside-collaborators/adding-outside-collaborators-to-repositories-in-your-organization,
  https://docs.github.com/en/enterprise-cloud@latest/admin/concepts/identity-and-access-management/user-offboarding
- https://docs.nats.io/running-a-nats-service/configuration/leafnodes, and ceeb's research for
  nats-server's source
- https://fleetdm.com/docs/get-started/why-fleet, https://containers.dev/implementors/spec/
- Checklists (structure only): https://workos.com/blog/workforce-identity-offboarding-checklist,
  https://bitwarden.com/resources/it-offboarding-checklist/
