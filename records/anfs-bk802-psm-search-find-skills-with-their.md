---
type: item
id: anfs-bk802
title: "psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [security, opening-night]
name: herring
created_at: "2026-12-22T19:02:17+08:00"
generated: {by: claude-code, at: "2026-12-22T19:02:08+08:00"}
---

# psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin

From anfs-ccw7p (2026-12-22): psm has no search (`psm search` is an unknown command); the
evaluation ran `npx skills find` by hand. The person (2026-12-22): psm search, and a psm plugin
for the ui with a search box, to start with.

## The command

1. `psm search <words>`: `npx skills find` non-interactive, `--json`.
2. Each result with its description (the SKILL.md front matter).
3. Each result with its repo's stars, last push and licence.
4. Each result with skills.sh's audit verdicts, when listed.
5. Copies collapsed: one row per SKILL.md content, its copies counted.
6. Install-count anomalies flagged (a new owner, identical counts across a repo's skills).
7. The cut at 100 results said.
8. Results checked against the repo's HEAD: a skill gone is said, not offered.
9. `psm show <address>` for a skill not installed: its SKILL.md and file list, read only.
10. The person's sources and the spaces' skills searched too.

## The ui plugin (first: search)

- A Skills page (as dsm's plugin, the anfs-ui-page skill): a search box over `psm search` through
  RPC (`--grant read`), the results as a list (name, repo, description, stars, licence, audits,
  installed?), a result's page showing its SKILL.md read only, as untrusted text.
- Installing from the ui, in this item (the person, 2026-12-22): the ui is always inside an
  organisation (anfs-ky0g6), so a skill goes into one of that organisation's spaces. Install asks
  which space (the organisation's spaces, from `wsm list` scoped to it, the root space first; the
  active space preselected when the page was reached from one), then shows what will change: the
  `space.yml` entry to add (`repo:` and `skills:`), the skill's SKILL.md and file list, its
  scripts and the tools it asks for. The person confirms; the ui adds the declaration (a write
  method over RPC, `--grant` write, through wsm, which commits it in the space's source) and runs
  `wsm skill install` as a job, its progress shown. Never a bare `npx skills add`.
- Already declared in that space: said, with a link to it; declared in another of the
  organisation's spaces: said too.
- Later: installed skills per space, their state, updates, remove.

**Decided:** (the person, 2026-12-22) installing from the ui is in this item: into a space of the current organisation, the person choosing which.

## Log

### 2027-01-02

- point 9 built: psm show for a skill a search found (its SKILL.md's description)
  psm show <owner/repo:skill> (or its id) for a row of skills_sh nobody installed: Status not installed, name, description, source, installs, audit, url, listed, described. Description from the SKILL.md front matter by anonymous GETs of raw.githubusercontent.com (the row's skill_path, else skills/<skill>/SKILL.md, <skill>/SKILL.md, SKILL.md), else one api.github.com tree GET and at most 3 SKILL.md; the one whose name is the skill's. Kept in the row (anfs/skill-listing 1.1.0: description, skill_path, described_at) a week. RPC: psm.skill.show (read, unchanged method; its help text changed). Not built: the SKILL.md body and file list (point 9's rest). Job herring-desc, kernel 89799e48, not merged. search.bats 11/11; skills.bats 47/48 (37 fails on main too).
- psm search landed
  - psm search landed 2027-01-02: kernel a57b7bf1 (anfs_feed_upsert, schema skill-listing), a5805423 (psm search <words> [--owner] [--audit] [--cached] [--json]; RPC psm.skill.search read), pushed. search.bats 7/7, feed.bats 15/15; live: 100 rows in 1.7 s into feeds.sqlite3 skills_sh. Not built: point 9 (a SKILL.md description for a skill not installed). anfs feed list does not show skills-sh (Q2).
- skills.sh as a feed: the whole catalog is not fetchable anonymously; no feed built
  Researched 2027-01-02 (anonymous GETs only), from the skills npm package 1.12.2 (MIT, github.com/vercel-labs/skills; dist/_chunks/search.mjs, audit.mjs) and skills.sh's pages.
  - `npx skills find` calls `https://skills.sh/api/search?q=<words>[&owner=<owner>]` (SKILLS_API_URL overrides the base): anonymous JSON, up to 200 rows a query (100 by default), fields id (source/skill), source, skillId, name, installs, isDuplicate when true; no description, no ETag, `cache-control: max-age=0`. Audits: `https://skills.sh/api/v1/skills/audit/<source>/<skill>`, anonymous (per provider: status, summary, riskLevel, auditedAt, categories).
  - The whole catalog (`GET /api/v1/skills`, paginated, per_page up to 500, a 100,000-row window, `source=owner/repo` for one repo) answers 401 without a Vercel OIDC token: https://skills.sh/docs/api (a Vercel project's token; each request logged with its team and project; 600/min). That is a key and sends who we are, so not used.
  - https://skills.sh/terms: "Use of the public API is rate-limited per IP ... Reasonable use, including caching results on your own infrastructure, is encouraged and not restricted"; scraping that bypasses the rate limit is abuse. https://skills.sh/robots.txt disallows /api/ and /search for crawlers, so enumerating the catalog through /api/search is out.
  - Anonymous and allowed: https://www.skills.sh/sitemap.xml: sitemap-skills-1.xml and -2.xml list 20,000 skill pages (ids only, about 0.9 MB each, no ETag), sitemap-owners.xml 15,213 owners.
  Options for the person: (a) a feed of the sitemaps' 20,000 ids, each row's name, installs and audits filled from the searches psm runs and its description from the repo's SKILL.md; (b) the full v1 listing with a Vercel OIDC token (a Vercel project, a 12-hour token, the person's credentials); (c) no catalog feed: psm search calls /api/search directly (no npx) and caches each search's rows in feeds.sqlite3 (the terms encourage it). Rec: (c), with (a) later if a local browse without a query is wanted.
