---
type: item
id: anfs-zzmqe
title: "A second human co-creates: consultant by default, employee and trusted as presets"
kind: plan
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [security]
name: hinge
created_at: "2026-12-20T07:58:50+08:00"
generated: {by: claude-code, at: "2026-12-20T07:56:59+08:00"}
---

# A second human co-creates: consultant by default, employee and trusted as presets

**Needs the person:** answer the questions at the end; the level and the minimum list decide
whether this week's co-creator can start.

The use case (the person, 2026-12-20): a second human, with their own agents and machine, joins to
co-create on cnfs. Treat them as a possible third-party consultant. Secure by default (Gatekeeper:
safe, and easy and explicit to lower); lowering for an employee or a trusted person is a preset,
not a project. The evidence, file by file: [the research](anfs-zzmqe-a-second-human-co-creates-consultant-by.research.md).

## The finding in one line

Every shared surface anfs has today (the bus, the ui, the space source) gives whoever joins it the
person's full reach, across every space. Git and GitHub are the only surface that can be scoped.
So the default level is **GitHub only**; the bus and the ui are for higher levels, after the
gaps below close.

## The levels

`consultant` is the default. A level is a preset (anfs-ici0c's policy presets): one name that sets
every axis; any axis can be raised alone, explicitly, and is recorded.

| Axis | consultant (default) | employee | trusted |
|---|---|---|---|
| Identity | own git author, own `human:<handle>`, own harness; a people record (anfs-vbp1v) | same | same |
| Code | outside collaborator, Write on the named repos only; main by reviewed PR | org member, team Write on the space's repos; main by PR, may merge after CI and a review | may push main where the person does; may review the person's PRs |
| Space source (`cnfs-io/anfs`: space.yml, skills, rules) | none, or Read | Read; changes by PR, reviewed | Write by PR |
| Document store | commits by PR to the space's store only; answers Q&A addressed to them | commits to main; answers Q&A in the space | as the person, in the spaces granted |
| Bus | none | own NATS account; reads only the shared spaces' events; publishes only as itself into them; never wakes the person's agents | as employee, plus messages to the person's leads |
| ui | none; their own ui on their own host | read-only on the person's, as a tailnet user (Tailscale identity) | operator (`ANFS_UI_OPERATORS`), actions recorded as them |
| Tailnet | none | their user, or a share of the hub's leaf port only | a user with the person's dev hosts |
| Secrets | none, ever: their own vault for their own | none of the person's; a shared vault of named items if needed | same; never OpenBao root, cim, the leaf passwords |
| Approvals | only on their own host (their terminal) | same; may approve merges of others' PRs in the space | same |
| Audit | GitHub audit log, git history | + the event log, attested by account | same |

What never changes with level: nobody but the person reaches the person's 1Password vaults, fnox's
secrets, OpenBao, cim's credentials, `~/.local/state/nats/users/`, the Tailscale OAuth clients or
admin console. Raising a level never grants a secret; it grants a narrower copy or none.

## The gaps today

1. **The bus has no scope.** core/packages/nats `bus.sh` `anfs_bus_nats_conf`: one account (`$G`);
   a leaf's user on the hub has a password and no permissions; the `deny_imports`/`deny_exports:
   ["anfs.>"]` that keep events from crossing are in the *leaf's* config, which a second person's
   host controls. A joined host can publish anything into the hub, `$JS.API.>` included (delete
   the stream `ANFS`). The design exists, not built: anfs-ceeb (accounts per owner, `ANFS_NATS_ACCOUNTS`).
2. **A leaf sees every space.** runtime `internal/recorder` `HubConfig`: a leaf's recorder takes
   the hub's whole `ANFS` (every host's events, every space: anfs-dev, rws, lgat, rjayroach) into
   its own `.bus.jsonl`. No filter by space; subjects `anfs.<space id>.…` would allow one.
3. **A foreign event can wake the person's agents.** runtime `internal/cloudevent` `Foreign()`:
   an event with no `host`, or one claiming the hub's, is local, so the hub's dispatcher runs the
   rule. Origin must come from the stream source (the domain, later the account), not the
   envelope. Actor fields (`actor`, `actorrole`) are self-claimed.
4. **The ui trusts the tailnet.** core/containers/ui `app.rb:489` `may_act?`: with the default
   loopback bind every viewer through `tailscale serve` may act, and the answer panel runs
   `dsm answer` without `--by`, so a sharee answers as `human:<the person's user>`. Drafts:
   anfs-3u87v (Tailscale identity, `ANFS_UI_OPERATORS`), anfs-4ojg.
5. **A push to the space source is code on the person's hosts.** space.yml comes from
   `cnfs-io/anfs` (`spaces/partitia/space.yml`); anfsd reloads `rules:` and `access:` on
   `source.updated` with no acceptance (only `approvals:` needs the person at a terminal:
   runtime `internal/land/policy.go`). A rule with `tools: [Bash]` and an `access:` write path
   runs on the next matching event. `skills:` reach the person's agents the same way.
6. **"The person" is whoever is not an agent.** dsm (FORMAT.md's `asked_by`, `posted_by`):
   the actor is `human:$USER` (not unique across machines) or a free-text `--by`; the person-only
   commands (`agm skip`, `dsm verify`, report review) check only that `DSM_AGENT` is unset.
   No people records (anfs-vbp1v); `**Decided:** (the person, …)` is plain text anyone can write.
7. **space.yml has no members.** No key says who may work in a space or at what level; `access:`
   is paths for dispatched agents; `approvals:` is `person|auto` with no person named.
8. **cnfs is a one-human workflow.** partitia's AGENTS.md: "Commit to main; the person reviews and
   pushes". All 135 recent partitia commits are authored as the person (agents included; only
   trailers tell them apart). cnfs's document store (`cnfs-io/docs`, `doc/`) is not a dsm store
   (agm's session start prints nothing for it), and partitia's space.yml does not declare it.
9. **GitHub is unverified.** `gh` is not signed in on this Mac: branch protection, rulesets,
   org members and outside collaborators on cnfs-io are unknown.
10. **Only dispatched runs are boxed.** The sandbox (runtime `harness`, anfs-i7wc) covers anfsd's
    runs; the person's interactive sessions run with the full HOME. Running a co-creator's branch
    (`bundle exec rspec`, `bin/`, a Gemfile change) runs their code with the person's credentials.
11. **No invite or revoke.** Nothing lists who has what, or takes it back; the leaf password
    rotation is in anfs-ceeb, not built.

## Before this week's co-creator starts (consultant, smallest first)

1. **The person picks the level and the repos** (questions 1-2). Nothing else is shared.
2. **GitHub, by the person**: add them as an outside collaborator, Write on `cnfs-io/partitia` and
   `cnfs-io/docs` only (Read or nothing on `cnfs-io/anfs`); require 2FA. A ruleset on main of
   each: PR required, one approval from the person, CI green, no force-push or deletion. CODEOWNERS
   (the person) on `.github/`, `.claude/`, `.agents/`, `skills-lock.json`, `bin/`, `Gemfile*`,
   `*.gemspec`, `mise.toml`. Confirm no repo or org Actions secrets reach `pull_request` runs
   (partitia's ci.yml uses none today).
3. **cnfs's workflow says two humans** (a directive to cnfs's agents, not an edit here): PRs to
   main for the co-creator; the person's own flow unchanged or also by PR (question 5).
4. **Their identity, by convention until anfs-vbp1v**: their own git author; their agents'
   commits carry `Co-Authored-By` and a session trailer; dsm with `--by human:<handle>`; a
   short `people.md` in cnfs's document store naming the handle, level and repos.
5. **The person's side**: read a co-creator's PR before any agent of the person's runs it; run
   it, if needed before review, in a VM (pmm) or a dispatched, boxed run, never an interactive
   session with the person's HOME.
6. **Offboarding is one step**: remove the collaborator (and any deploy key). The audit is
   GitHub's log and git history.

Not shared at this level, on purpose: the tailnet, the bus, the ui, the space source's write, any
vault.

## Later (for employee and trusted)

1. People records and presets: `people/<handle>.yml` (anfs-vbp1v) with `level:`, and a `members:`
   key in space.yml (anfs-pvkbg's table: a resource read by one tool), presets shipped by anfs
   (anfs-ici0c): `consultant`, `employee`, `trusted`.
2. The bus by account: anfs-ceeb's accounts, an account per *person* (not only per owner), the
   hub exporting only `anfs.<shared space id>.>`; a filtered stream per account instead of the
   hub's whole `ANFS`; TLS on the leaf listener.
3. Attested origin: the hub stamps an event's account and domain; the dispatcher acts on a foreign
   account's event only under a rule that names that account (default never).
4. Acceptance of `rules:`, `access:` and `skills:` changes, as `approvals:` has today.
5. ui auth: Tailscale identity, `ANFS_UI_OPERATORS`, read-only for others; the answer panel passes
   `--by` the signed-in handle.
6. Person-only checks by identity, not by `DSM_AGENT`: a configured handle (`DSM_HUMAN`) and
   lint that a `**Decided:**` names a person who may decide there.
7. `anfs people invite|ls|revoke <handle> --level <preset> --space <spec>`: GitHub, the bus
   account, the tailnet grant and the people record in one step, each recorded as an event.
8. A boxed run for others' branches (anfs-i7wc) the person's agents use by default.

## Questions for the person

1. This week's co-creator at `consultant` (GitHub only: no tailnet, bus or ui)?
2. Their repos: Write on `cnfs-io/partitia` and `cnfs-io/docs`; `cnfs-io/anfs` Read, or nothing?
3. Who merges their PRs: only you, or cnfs's agents after your approval?
4. Do they run anfs (and agm) on their machine, or plain git and their own harness?
5. Does cnfs move to PRs for everyone, or only for the co-creator?
6. Should cnfs's document store become a dsm store now, so their items and Q&A follow FORMAT.md?
7. People and accounts per person, not only per owner (extend anfs-ceeb): agreed?
8. Where do people records live: the org's root store, or each owner's source?
9. Is the cnfs code itself confidential (an NDA, or Read for consultants only by PR review)?

Added (2026-12-21): a space's people are now designed in anfs-esvxe: `space.yml`'s `people:`
(seats: a role and a person, one `owner: true`) and a people directory file at the top of the
organisation. Permissions here may build on the seats and the directory; whether they do is open.

Added (2026-12-21): hrm (anfs-ox8dn) is the people design: `people/<handle>/person.yml` with `level:`, and `space.yml`'s `people:` seats in place of the `members:` key above; `anfs people invite|ls|revoke` becomes `hrm invite|ls|revoke`. Question 8 is answered there (the organisation's root source).
