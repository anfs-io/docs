---
type: item
id: anfs-bjxsp
title: "Automation never acts as the person: an app per organisation, trusted publishing, break-glass"
kind: plan
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [security, opening-night]
name: starling
created_at: "2026-12-21T11:18:34+08:00"
generated: {by: claude-code, at: "2026-12-21T11:18:27+08:00"}
---
# Automation never acts as the person: an app per organisation, trusted publishing, break-glass

The person and Claude, 2026-12-21. Today the person's one GitHub account owns every organisation
(anfs-io, rws-io and the rest) and anything automated would act as it.

**Decided:** (the person, 2026-12-21)

1. **Automation never uses the person's account.** Each organisation gets its own GitHub App with
   only the rights its jobs need (the consultant portal's app, anfs-zzmqe, is one of them);
   anything automated acts as the app.
2. **Registries are published to by CI with trusted publishing** (OIDC: no long-lived key held by
   anyone). The Ruby SDK is first: the sdk repo's workflow publishes `anfs-sdk` to RubyGems when
   a release tag lands; vrm cuts the tag and waits for the gem as it waits for runtime's sums (a
   `publishes:` line). Releases only, never `-dev.N`.
3. **The person owns the gem on RubyGems, with MFA on**, and never pushes by hand.
4. **A break-glass owner:** a second account of the person's, kept offline, is an owner of every
   organisation and of the gem, so no one account is a single point of failure.

**Needs the person:** create the break-glass account; reserve `anfs-sdk` on RubyGems and add the
sdk repo as its trusted publisher once anfs-io/sdk exists; create each organisation's app (or say
which first).

Open: which jobs need an app first and with what rights (hrm's invite, vrm's tags, the portal's
pull requests); where an app's private key lives (the secrets store, per organisation).

Signing, provenance and the tap under these rules: [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) (cosign keyless, no Apple keys in CI).

## Proposal: a standard app per organisation, declared in `<org>/.anfs` (Claude, 2026-12-22)

The person, 2026-12-22: review the app's purpose and how far it extends, now that every
organisation has a `.anfs` repo (anfs-pydub); standardize it so access is clean and crisp. Nothing
below is decided. GitHub facts to verify against GitHub's docs before building are marked (v).

**Purpose.** One identity per organisation for everything automated (agents' pushes and pulls,
vrm's tags and the tap, hrm's invites, the portal's pull requests), so nothing acts as the person,
every automated action is the app's bot, and access is granted and revoked in one place.

**What a GitHub App gives** (v):
- installation tokens that last an hour, minted from the app's private key, and narrowed per
  request to named repos and a subset of the app's permissions: one app, a narrow token per job;
- commits made through the API by an app are signed by GitHub (Verified), with no key of ours;
- an app can be a bypass actor on a ruleset (vrm's bump commit to a protected main) while people
  still go through review;
- the manifest flow: an app is created from a JSON manifest (name, permissions, events, webhook)
  with one click by an org owner, and GitHub returns its id and private key to us. Terraform's
  GitHub provider cannot create apps, but can manage which repos an installation covers (v).

**The standard:**
1. `<org>/.anfs` holds `github/app.yml`: the manifest (name `<org>-anfs`, no webhook at first,
   permissions as the union of the jobs below). The same file in every organisation; only the
   name and the job list differ.
2. Jobs are declared beside it (`github/jobs.yml`): each a name, the repos it touches and the
   permissions it may ask for (`push: contents write`, `release: contents write + bypass`,
   `invite: members write`, `portal: pull_requests write`). A token is minted only for a declared
   job, never wider: the crisp part.
3. One command creates the app from the manifest (opens the browser for the owner's click, stores
   the returned key) and one mints tokens (`... token <job>`), printing nothing secret to logs. A
   git credential helper hands git the token, so automation pushes over https with no SSH agent
   and no prompt (which also answers anfs-5sio4 for agents and the dev VM).
4. The private key lives in the organisation's secrets store (fnox now, OpenBao later), read only
   by the minting command; agents see only hour-long tokens.
5. Which repos the installation covers, the rulesets and teams are a blueprint in `.anfs` (the
   GitHub provider), so the organisation's GitHub setup is code like the rest of it.
6. Private apps, one per organisation, not one public anfs app installed everywhere: a public app
   would put every organisation's access behind anfs-io's key.

**How it extends:** other forges get the same contract (a job, a narrow short-lived credential):
GitLab's group access tokens or project bots, Gitea's tokens. Layering: core defines the contract
(jobs, a credential helper, a secrets command as tsm's `TSM_SECRETS_CMD`); the GitHub adapter is
stack's or core's (question 4).

Questions:
1. One app per organisation with jobs (above), or an app per job (release, agents, portal) so a
   leaked key reaches less? Recommended: one app with jobs, a second app only for the portal,
   which acts for people.
2. Agents' identity: all agents act as the one bot, told apart by commit trailers and logs, or a
   job per agent kind (dispatch, release)? Recommended: per job, trailers for the agent.
3. Remotes for automation move to https with the credential helper, while the person keeps SSH?
4. Core or stack for the GitHub adapter (core already defaults `anfs src add <owner>` to GitHub)?
5. Which organisation first? Recommended: anfs-io, with vrm's release job (the tap push).

**Decided:** the person, 2026-12-22, on the proposal's questions: (1) one app per organisation, as
simple as possible; a second app only when a use case needs one (the portal, perhaps). (3) Yes:
automation pushes and pulls over https with a credential helper handing git the app's token, so
the SSH prompts go. (4) To evaluate (an agent): git as a core tool, as pcm wraps podman or vsm
takes its backends as plugins, with GitHub and GitLab as plugins or configuration behind one
interface. (5) anfs-io first; the person creates its app in GitHub's web interface.

**Decided:** (the person, 2026-12-30) all five organisations' apps in one sitting (anfs-io, rws-io, roteoh, cnfs-io, lgat-io; rjayroach, the person's own account, has none: it is not automation's), superseding "anfs-io first"; then the credential helper, rws's nodes its first consumer (coast anfs-s4i38, yoga anfs-0mi2s). The recipe, each app the same:

1. In the organisation's Settings, Developer settings, GitHub Apps, New GitHub App: name `<org>-anfs` (e.g. `rws-io-anfs`), homepage the organisation's GitHub page; Webhook: Active unchecked; installable "Only on this account".
2. Repository permissions: Contents read and write (automation pulls and pushes over https), Metadata read (GitHub's required); nothing else until a job needs it.
3. Create, then: Generate a private key (a .pem download); note the App ID and Client ID.
4. Install it on the organisation: All repositories (its `.anfs`, `anfs-extensions`, docs and the rest); note the installation id (the number at the end of the installation's settings URL).
5. Into 1Password (the person's), one item per app, `<org>-anfs github app`: fields app_id, client_id, installation_id, and the .pem as private_key; then delete the downloaded .pem. Until sardine (anfs-ftkl4) gives each organisation its own store.

**Decided:** (the person, 2026-12-30, later) the apps wait for sardine (anfs-ftkl4): each app is created when its organisation has its own store, and its private key goes straight there, never through 1Password (the person's; headless nodes can't read it anyway). Step 5 above is replaced by that. The credential helper is built meanwhile against a fake GitHub API; sardine comes next after it, rws its first consumer.

Still open: question 2 (agents' identity); proposed, not decided: one bot, the agent named in
trailers, until a job needs more.
