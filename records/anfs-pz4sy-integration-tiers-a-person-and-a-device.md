---
type: item
id: anfs-pz4sy
title: "Integration tiers: a person and a host into an anfs organisation, from portal guest to operator"
kind: idea
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [fleet, security]
name: collie
created_at: "2026-12-21T09:45:30+08:00"
generated: {by: claude-code, at: "2026-12-21T09:43:48+08:00"}
---

# Integration tiers: a person and a host into an anfs organisation, from portal guest to operator

The person, 2026-12-21: define the tiers by which an individual, and separately their host, is
brought into an anfs organisation, from a non-technical consultant using only a web app to a
developer whose laptop runs anfs and joins the organisation's tailnet, bus and spaces. Two axes,
kept apart: the **person** (identity, accounts, level) and the **host** (anfs or not, Tailscale,
a bus leaf, hooks, sources). Fits anfs-ox8dn (hrm), anfs-zzmqe (levels, the 11 gaps), anfs-3ykjw,
anfs-g61vs, anfs-esvxe, anfs-ceeb. Everything below is a proposal (Claude, 2026-12-21); nothing is
decided. The survey: [the research](anfs-pz4sy-integration-tiers-a-person-and-a-device.research.md).

## The finding in four lines

1. Only the top three tiers run anfs; the two lowest need nothing installed, and **no tier needs
   cnfs installed**: cnfs is apps (the portal) and a framework in repos, not a host tool.
2. zzmqe's `consultant/employee/trusted` mixes the engagement (consultant or employee) with
   access. A marketing consultant on the portal and a contracted senior developer are both
   "consultants" with nothing else in common. Keep the engagement as a field; the level is access.
3. A person's hosts get their own records: the host is what holds a tailnet node, a leaf
   password and hooks, and what offboarding must find. A person can have none, or three.
4. The portal design has a catch: a GitHub App can act *as her* only on repos she can access
   (user access tokens). With no repo access, the PR is opened by the app's bot, and her authorship
   is the commit author, a trailer and the hrm record (research section 2).

## The tiers

Person level (P) and host tier (D) are separate; a named tier is the usual pair. "Gaps" are
anfs-zzmqe's numbers that must close before the tier is offered.

| Tier | For | Person grants (P) | Host (D) | Runs anfs? | Set up by | Recorded | Offboarding removes | Gaps first |
|---|---|---|---|---|---|---|---|---|
| 1 portal guest | the marketing consultant; any non-technical person answering requests | P `guest`: hrm record (`identities.email`), a portal account (passkey or email link, later authentik OIDC), seats; requests `to:` her | none: any browser | no | `hrm add --level guest`, `hrm seat`; the portal (cnfs) creates the account through hrm (toolkit API, g61vs) | person.yml, seats, portal account id, each answer and PR as an event with `answered_by: <handle>` | portal account and sessions, passkeys; unseat; record kept with `left:` | 6 (who answered: hrm slice 2's `resolve` in dsm) |
| 2 contributor | a developer or writer working by PR, their own tools | P `contributor`: GitHub outside collaborator, Write on named repos, rulesets on main; 2FA | own machine, not joined; nothing of ours on it | no (plain git and their harness) | `hrm invite --level contributor --repos ...` through stack's GitHub adapter | + github login, repos and role per grant, the invite event | collaborator access, deploy keys, pending invites; check PATs and forks | 8, 9, 10 (the person's side: review before run, boxed run) |
| 3 standalone anfs user | a developer who wants anfs's workflow but is not on our network | P `contributor` (or `member`) | D `standalone`: anfs installed with their own user source, their own hub, bus and ui | yes, theirs | `install.sh --repo <their source>`; `anfs src add` of the org's readable source (skills, rules) | + a host record `tier: standalone` (optional: nothing of ours on it) | as tier 2; their host keeps their own state | 5 (reversed: our space source's rules run on their host on their say) |
| 4 joined host | a member whose laptop joins the tailnet, the bus and shared spaces | P `member`: org member and team, IdP account (authentik), tailnet user (Member role), a bus account per person, ui read-only | D `joined`: tailnet node approved (host approval), basic posture, a leaf user bound to the person's account, the org's source, agm's guard hook | yes | `hrm invite --level member`; `hrm device add`; `tsm join` with the org's invite; `anfs bus leaf` creds; `anfs src add` | + host record (node id, leaf user, hooks), tailnet and bus grants as events | tailnet user (or the host only), leaf user and its hash on the hub, IdP account, GitHub team; rotate any shared item they saw | 1, 2, 3, 4, 7, 11 |
| 5 team developer | the second developer: merges, answers in spaces, operates the ui | P `trusted`: as member, plus merge after review, document store main, ui operator, messages to leads | D `joined` (one or more) | yes | as 4, `--level trusted` | as 4 | as 4 | as 4, plus 5 (acceptance of `rules:`, `access:`, `skills:`) and 6 by identity, not `DSM_AGENT` |
| 6 operator | a second person who runs the infrastructure | P `operator`: Tailscale Admin, NATS SYS, OpenBao, cim, vault items by name | D `managed`: a tagged host (`tag:<org>`), or their laptop with break-glass | yes, with stack's operator tools | by hand, by the person, with a checklist | as 4, every grant named | everything, and rotation of every secret they held | all 11, and a second-admin design (JWT accounts, ceeb Needs 5) |

Tiers 1 and 2 are offered now (tier 2 is zzmqe's "before this week"); 3 needs nothing from us; 4
and up wait on the gaps. The host tier can lag the person: a `member` may work at tier 2's
host until gap 1-4 close.

## Ideas lifted from practice

1. **Host approval and default posture as the join gate** (Tailscale, all plans): a joined
   host sends nothing until approved, and a grant may require a minimum OS and Tailscale
   version. Lands: tsm (anfs-4y7p), the host record.
2. **Grants as records, providers reconciled** (SCIM's idea without SCIM): `hrm audit` lists drift
   per provider (a GitHub collaborator with no record, a tailnet user whose record `left:`).
   Lands: hrm slice 3.
3. **Offboarding beyond the directory**: tokens, keys, sessions and shared secrets per tier, each
   revoke an event, the list printed by `hrm revoke --dry-run`. Lands: hrm slice 3.
4. **Shares for one machine, invites for a member** (kb/1084): a guest or contributor who needs one
   service gets a share of that node, never a tailnet seat. Lands: tsm.
5. **One join command with ordered, re-runnable hooks** (Dev Containers' lifecycle hooks, dotfiles
   bootstraps): `anfs join <invite>` runs install, org source, tsm join, leaf creds, hooks, doctor.
   Lands: core onboard (anfs-5993), stack adapters.

## Risks

- Tailscale's Personal plan is non-commercial (6 users): an organisation at tier 4 is likely on
  Standard ($8 per user per month), and finer roles and posture integrations need it too.
- GitHub seats: an outside collaborator on a private repo takes a paid seat on a paid plan.
- Tier 3's reversed risk: our space source's `rules:` and `skills:` run on someone else's host.
- A host record is another thing to keep true; without audit it rots (idea 2 is the answer).
- *Unsure*: what Tailscale does with a removed user's own nodes; whether app-made API commits are
  Verified.

**Needs the person:** the recommendations below; "yes to all" is a valid answer.

1. **Levels**: **Decided:** (the person, 2026-12-21) the access levels are `guest contributor member
   trusted operator` (`HRM_LEVELS`, lowest first), replacing `consultant employee trusted` outright:
   no aliases for the old names, since anfs is still building its foundation. An optional
   `engagement:` (consultant, employee, partner) grants nothing.
2. **Hosts**: **Decided:** (the person, 2026-12-21) a core tool of their own, **dvm** (host
   manager), whose resource is `devices/` (`devices/<name>/device.yml`), not hrm's: people and
   hosts are different things, as people and agents are. A host names its owner's handle (a
   person, or the organisation for its own hosts). dvm's scope (Claude, proposed): inventory,
   identity (tailscale node, leaf user, ssh host key), enrolment from the host, posture,
   revocation and a lost-device report; not building VMs (pmm) or configuring hosts (cim's hosts
   layer, stack), which may point at a host record. Open: offboarding spans hrm and dvm, and
   dvm depends on hrm for owners; proposed (Claude): `anfs leave`, the counterpart of `anfs join`,
   calls hrm then dvm in order, publishing the events as it goes; the alternative is dvm reacting
   to `person.revoked`. A JumpCloud evaluation (filed separately) looks for ideas to lift.
3. **The portal's authorship**: PRs opened by the GitHub App's installation, her name as commit
   author with a trailer, the record in hrm; no repo access for guests. Options: this; make her a
   Read collaborator so user tokens attribute the PR to her. Recommendation: this.
4. **Build order**, each dogfooded: (a) hrm levels, `identities.email`, `left:`; slice 2's
   `answered_by` (gap 6); (b) tier 1 with the marketing consultant on the portal; (c) tier 2's
   `hrm invite|revoke` with stack's GitHub adapter and `hrm audit github`; (d) host records,
   tsm's invite, approval and posture; (e) ceeb's accounts per person, the recorder's space filter,
   attested origin, ui auth (gaps 1-4); (f) the second developer at tier 5 by `anfs join`;
   (g) operator last, by checklist. Recommendation: this order.
5. **Layering**: core holds the records (people, hosts, seats), the invite contract (a provider
   step: grant, revoke, list for audit; each step an event), bus accounts (core/nats) and the ui's
   identity contract; stack ships adapters for GitHub, Tailscale (tsm) and the identity provider
   (authentik); cnfs's portal is a client through the toolkit API and owns its own accounts.
   Recommendation: agreed as written.
6. **Bus scope**: an account per person (not per owner only, zzmqe Q7), exporting only the shared
   spaces' subjects; JWT mode when a second operator exists. Recommendation: yes.
7. **zzmqe's question 4** ("do they run anfs?") answered by tier: no at 1-2, their own at 3, ours
   at 4-6. Recommendation: write that back into zzmqe.

## Follow-ups proposed (not filed)

- plan, catalog: hrm slice 3: levels renamed, `left:`, `devices/`, `invite`, `revoke`, `audit`.
- plan, tsm: invite a user, host approval, default posture in the policy, a share for one node.
- plan, remote-agents: ceeb extended to an account per person and a space-filtered recorder.
- task, agents: write tiers back into anfs-zzmqe (its levels table, question 4).
- idea, setup: `anfs join <invite>`, one bootstrap for tiers 4 and 5.

## Follow

Proposed for anfs-pu32: "follow Fleet's Tailscale posture integration: on a plan below
Enterprise, it would be our posture source without MDM".

Added (2026-12-21): dvm 0.1 is planned in anfs-u8krt (invite, join, approve; spaces per join; git and public keys only).
