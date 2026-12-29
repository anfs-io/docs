---
type: item
id: anfs-rrmp
title: "Skills search in the ui: skills.sh's registry as a searchable list, installed through psm"
kind: idea
state: draft
unit_id: toolkit-api
name: sigma
created_at: "2026-12-17T11:09:00+08:00"
generated: {by: claude-code, at: "2026-12-17T11:07:25+08:00"}
---

# Skills search in the ui: skills.sh's registry as a searchable list, installed through psm

The person, 2026-12-17: "Wrap `npx skills` search with our own skills search in the UI: a
searchable list as if you were on Vercel's skills.sh, but in the app."

The search half of [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md)'s T003 (the
skills picker), which links here.

## What it means today

psm (core `packages/psm`) installs skills: a source's skill as a live link, anything else
(`owner/repo`, `owner/repo:<skill>`, a URL) through `npx skills add`, with a record of who asked
and the scope (the user, or a space through `wsm skill` and `space.yml`'s `skills:`). Nothing
searches.

What the skills CLI offers (`skills` 1.11.0, read 2026-12-17):

- `npx skills find [query]` is interactive only ("Search for skills interactively"), with
  `--owner <github-owner>`; no `--json`. Not something to wrap.
- Under it is a plain HTTP API, no key: `GET https://skills.sh/api/search?q=<query>[&owner=<owner>]`
  returns `{"query", "searchType", "searchVersion", "skills": [{"id", "source", "skillId", "name",
  "installs"}]}` (`id` is `<owner>/<repo>/<skill>`, `source` the `owner/repo` that `skills add`
  takes). The CLI merges sub-queries when a multi-word query has fewer than 10 hits (at most 25).
  `SKILLS_API_URL` points the CLI elsewhere. The result has no description: a skill's details are
  its `SKILL.md` (`npx skills add <source> -l` lists a repo's skills; the GitHub raw file gives the
  description), or skills.sh's page for it.
- The CLI sends telemetry to skills.sh (`DISABLE_TELEMETRY` or `DO_NOT_TRACK` turn it off), and
  checks installs against `skills.sh/api/v1/skills/audit`.

So: a psm command, `psm search <query> [--owner] --json` (psm owns skills; the ui shows its
output, the terminal gets the same list), calling the search API directly (not the interactive
CLI), and the ui's page over it:

- a search box, results as rows (name, `source`, installs), ranked as the API ranks them, with
  which are installed already (psm's record) marked;
- a skill's details on selection: its `SKILL.md` front matter and body (fetched on demand, read
  only), the repo, the other skills of the repo;
- Install: to the user (`psm install <source>:<skill>`) or a space (`wsm skill`, `space.yml`'s
  `skills:`), run as a ui job; the scope choice is anfs-2ywq's question 2.
- Cache and offline: results cached per query for a short time (an hour) under psm's cache dir,
  details per `id`; offline, the page searches only the cache and the skills there are locally
  (sources' `skills/`, psm's record), and says it is offline rather than showing nothing.
- Privacy: a query carries only what the person typed; nothing about them (no user, host or
  space name) goes in a query or a header; psm runs npx with `DISABLE_TELEMETRY=1` (to decide:
  question 2).

## Depends on

- the picker it serves: [anfs-2ywq](anfs-2ywq-ui-dashboard-create-a-space-add-skills.md) T003; forms: its T001
- skills and psm: [anfs-6jk9](anfs-6jk9-skills.md) (done), [anfs-y6hz](anfs-y6hz-psm.md), space skills [anfs-w4gw](anfs-w4gw-skills-and-links.md)

## Open questions

1. skills.sh's search API is undocumented (what the CLI calls, not a published contract): depend on
   it with the CLI's version pinned and a test that notices a change, or ask Vercel whether it is
   public?
2. Telemetry: psm turns the skills CLI's telemetry off for every install, or leaves it as the
   person has it (it is how skills.sh counts installs, which the ranking shows)?
