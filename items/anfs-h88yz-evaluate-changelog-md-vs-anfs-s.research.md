---
type: document
kind: research
created_at: "2026-12-28T11:30:12+08:00"
description: "changelog.md is a small opaque feedback-and-changelog SaaS with no stated API or export: ignore it; own the changelog (rsm, vrm), follow Keep a Changelog, publish feeds, plug publishers later"
generated: {by: claude-code, at: "2026-12-28T11:28:25+08:00"}
---

# Research: Evaluate: changelog.md vs anfs's changelogs and release notes (incorporate, lift)

For [anfs-h88yz](anfs-h88yz-evaluate-changelog-md-vs-anfs-s.md).

Baseline: [anfs-xhvlj](anfs-xhvlj-evaluate-changelog-release-notes-and.md) (magic: changelog and
release-notes practice, the conventions surveyed on 2026-12-20; folded into anfs-esvxe, its six
questions open there as relic's open point 4). This evaluation adds the hosted changelog and
feedback products and the publishing standards; it does not repeat magic's per-tool detail.

## 1. changelog.md, from its own pages

- **What**: https://changelog.md, titled a "Realease notes & Feedback Management Tool" (sic). The
  FAQ: "CHANGELOG.md is a SaaS platform designed to help you collect, analyze, and act on
  customer feedback" (read twice, 2026-12-28). No other product of the name found; not
  changelog.com (a podcast) nor the CHANGELOG.md file name.
- **Features, as marketed**: a feedback board and portal; "Autopilot" capture of feedback from
  conversations, with duplicates found and merged; a public or private roadmap; prioritisation by
  a score ("impact and effort", custom fields); a changelog whose notes are tied to the requests
  and "notify users who requested those features automatically"; CSAT, bug-report alerts; uptime
  monitoring and status pages "Soon". Integrations with "popular customer support and project
  management tools", none named.
- **Not stated anywhere read**: an API, webhooks, RSS or Atom, widgets, an export (Markdown, JSON,
  CSV), whether entries are Markdown, docs, self-hosting.
- **Prices**: no page (`/pricing` 404); "free trial", "Sign up. It's Free!".
- **Who**: the terms and privacy policy name only "changelog.md", Delaware law; no address,
  people or funding; support@changelog.md. A "G.G" logo links to guessing.games (a word game):
  a common owner *unsure*.
- **Terms** (updated 2024-11-25): silent on who owns customer content, on export and on deletion
  after termination; the service may end at any time without notice; liability capped at fees
  paid or USD 100. The privacy policy names no subprocessors, hosting place or retention.
- **Maturity**: eight blog posts, all 2024-11-23, generic, no authors; no changelog, roadmap or
  board of its own (`/feedback` is a contact form); no independent reviews found; the Wayback
  Machine could not be read. *unsure* whether it is still developed.

Silver's tests: 1 (a second implementation real and named) fails: no project or partner names
it; 2 (code, not settings) and 3 (a contract in our words) would hold for any changelog API; 5
(testable without it) fails for want of a documented API to fake. Verdict: ignore.

## 2. The peers

| Product | What | Hosting, licence | API, export | From |
|---|---|---|---|---|
| Canny | feedback boards, roadmap, changelog | SaaS | API, webhooks | free (25 tracked users); Pro $79/mo yearly |
| Productboard | product management: insights, roadmaps, portals | SaaS | API | by sales |
| Featurebase | feedback, roadmap, changelog, help desk, surveys | SaaS (EU data) | API, webhooks, an MCP server, CSV from Growth | free (1 seat); $29/seat/mo |
| Beamer | in-app changelog, feedback, NPS | SaaS | API (quota by tier), webhooks | free (1k MAU); $49/mo |
| LaunchNotes | release communication, roadmap, feedback | SaaS | GraphQL API, webhooks, RSS (private too) | $799/mo yearly |
| Headway | changelog page and widget | SaaS | not stated | free; $29/mo |
| ReleaseNotes.io | changelog site, widgets, email | SaaS | API (Teams), MCP | free; $39/project/mo |
| Released | Jira apps: release notes from tickets, roadmap, feedback | Atlassian Marketplace | not stated | not stated |
| AnnounceKit | changelog, requests, roadmap, NPS | SaaS | GraphQL API, 11 signed webhooks, RSS and JSON feeds | $49/mo yearly |
| Frill | ideas, roadmap, announcements | SaaS | API, webhooks, CSV import and export | $25/mo |

Open source (GitHub API, 2026-12-28): **Fider** (feedback, voting; AGPL-3.0; v0.42.0
2026-12-02; active); **Astuto** (AGPL-3.0; archived, v1.1.2 2025-03-03); **LogChimp** (AGPL-3.0
outside `ee/`: open core; v0.9.4 2026-11-02); **ClearFlask** (feedback, roadmap, announcements;
Apache-2.0; 2.7.11 2026-12-27); **Openchangelog** (a site with RSS from Markdown changelog files;
AGPL-3.0; v0.8.2 2026-08-12: the closest to ours); **ShipShipShip** (changelog, roadmap, voting;
Apache-2.0; last push 2026-02-18). Prices are from the vendors' pricing pages; which tier holds
the API or export is *unsure* for Canny, Frill and LaunchNotes.

What they share: a changelog post is written by hand in the vendor's editor; a request is a
record in the vendor's database with votes; "closing the loop" (requesters told when it ships) is
the common selling point. None derives the changelog from what shipped.

## 3. The conventions

- **Keep a Changelog 1.1.0** (MIT): `CHANGELOG.md`, newest first, `## [x.y.z] - YYYY-MM-DD`;
  Added, Changed, Deprecated, Removed, Fixed, Security; `Unreleased` at the top; `[YANKED]`;
  compare links at the foot; "for humans, not machines", no machine format.
- **Conventional Commits 1.0.0**, **semantic-release**, **release-please**, **git-cliff**
  (`--context` gives a JSON intermediate), **changesets**, **towncrier**, GitHub's
  `.github/release.yml` categories: commit- or fragment-driven inputs, all assessed in magic's
  research (ignore or lift there); nothing new since 2026-12-20 bears on this item.
- **Publishing standards**: Atom (RFC 4287), RSS 2.0 (neither fetched for this), JSON Feed 1.1
  (2020-08-07: `version`, `title`, `items[]` with `id`, `content_html` or `content_text`, RFC
  3339 dates). AnnounceKit, LaunchNotes and Openchangelog say they serve feeds.
- **Roadmaps and feedback**: no open standard found. Now, Next, Later is a product-management
  convention (ProdPad's), with no file format; `ROADMAP.md` is only a file name. Each feedback
  product has its own data model; CSV and vendor APIs are the only common ground.

## 4. Our side, read 2026-12-28

- **rsm** (kernel `packages/rsm/README.md`): claim, evidence, reconcile, write over a window; the
  `release-notes` resource (`reports/release-notes/report.md`): reader "uses what the space
  ships", sections Breaking changes, New, Changed, Fixed, Versions; with no `RSM_NARRATIVE` rsm
  writes the counted sections (relic's proposal 3, its open point 1: nothing sets it).
- **vrm** (kernel `packages/vrm/README.md`): cut, gate (rsm reconciles the window; blocking
  findings stop it), freeze (publishes the notes at `notes.publish/<major>-<minor>.md` in the
  notes' part), record (`releases/<release>-<version>.md`). `steps:` plugins by stage: "not yet",
  the contract in lime's next slice. No GitHub Release, feed or website step.
- **kernel `docs/releases/`**: `0-50.md`, hand-written "What's new" for users; `0-51.md`, vrm's
  publish of rsm's counted sections: Done (29), Dropped, Added (148 items filed in the window,
  bugs and evaluations among them), Waiting on the person, Findings (4 blocking). The store's
  internals on a consumers' page; the resource's own sections not used.
- **CHANGELOG.md**: runtime and events keep one by hand (Unreleased, then versions, Keep a
  Changelog's shape without its section names); core packages none (magic: derive per-package
  sections from trailers and paths).
- **The store's places** (venture, anfs-pfjaa): a release written once in each audience's place:
  vrm's record, its notes as the record's attachment, consumers' "What's new" in the product's
  `docs/releases/`; renditions per audience (a changelog for developers, a manual for users,
  marketing for the website, notes for agents).
- **wim**: the item is the claim (magic's verdict: "the item is the fragment"); `priority` the only
  ranking field; epics and their order (crag anfs-e1zqi, tapir anfs-0km6l), the roadmap view in
  the ui (shale anfs-n1et1). Task backends (lamb anfs-gbdqc; Linear anfs-z5jx6; Jira and the rest
  anfs-1edxb).
- **Intake**: anfs's own bug reports (report unit; `agm message send --kind report`, the bug-fix
  skill). People who ask: hrm (singer, anfs-ox8dn).
- **The website**: leather (anfs-z8v5), features from the reports, Astro content collections
  "for features and the changelog".

## 5. Which part is which

- **A document family**: the changelog and release notes (the record's notes, "What's new", a
  repo's CHANGELOG.md, feeds): rsm writes, vrm records and publishes. Whether a family earns its
  own tool is the document families evaluation's.
- **A product's workflow**: feedback intake and dedupe, votes, a score, a request linked to the
  items that answer it, the requesters told on release. Records are items (wim, its backends) and
  people (hrm); the telling is rsm's or vrm's write step through the notifications.
- **The ui**: the board, the roadmap view (shale), a public portal or widget (a product's own ui,
  cnfs or LGAT, not anfs's toolkit), the changelog page (Help reads `docs/releases/`).

## Sources (read 2026-12-28)

- https://changelog.md, /faq, /blog, /signup, /feedback, /page/terms-conditions, /page/privacy,
  /pricing (404); https://guessing.games
- https://canny.io/pricing, https://www.featurebase.app/pricing, https://www.getbeamer.com/pricing,
  https://www.productboard.com/pricing/, https://frill.co/pricing, https://announcekit.app/pricing,
  https://www.launchnotes.com/pricing, https://headwayapp.co/, https://releasenotes.io/ and
  /pricing, https://www.released.so/
- GitHub API (repo, latest release): getfider/fider, astuto/astuto, logchimp/logchimp (LICENSE),
  clearflask/clearflask, JonasHiltl/openchangelog, GauthierNelkinsky/ShipShipShip
- https://keepachangelog.com/en/1.1.0/, https://www.conventionalcommits.org/en/v1.0.0/,
  https://semantic-release.gitbook.io/semantic-release/, https://github.com/googleapis/release-please,
  https://git-cliff.org/docs/, https://github.com/changesets/changesets,
  https://towncrier.readthedocs.io/en/stable/tutorial.html,
  https://docs.github.com/en/repositories/releasing-projects-on-github/automatically-generated-release-notes,
  https://www.jsonfeed.org/version/1.1/
- Searches only (no page opened): Now, Next, Later (prodpad.com, aha.io); open-source changelog
  tools (openalternative.co, alternativeto.net)
- Ours: kernel `packages/rsm/README.md`, `reports/release-notes/report.md`,
  `packages/vrm/README.md`, `packages/vrm/home/.local/lib/vrm/freeze.sh`, `docs/releases/0-50.md`,
  `0-51.md`, `docs/architecture/own-wrap-plug.md`; runtime and events `CHANGELOG.md`; the store's
  anfs-xhvlj (and its research), anfs-esvxe, anfs-pfjaa, anfs-gbdqc, anfs-s1gc3, anfs-z8v5,
  anfs-n1et1, `reports/anfs-86cxh-release-notes-2026-12-23.md`
