---
type: item
id: anfs-h88yz
title: "Evaluate: changelog.md vs anfs's changelogs and release notes (incorporate, lift)"
kind: plan
state: draft
unit_id: rrj1q1u17g
needs: person
tags: [kiv]
name: gazette
created_at: "2026-12-28T11:30:12+08:00"
generated: {by: claude-code, at: "2026-12-28T11:28:17+08:00"}
---

# Evaluate: changelog.md vs anfs's changelogs and release notes (incorporate, lift)

## Spec

The person, 2026-12-28: changelog.md's FAQ calls it "a SaaS platform designed to help you collect,
analyze, and act on customer feedback to uncover valuable insights and make informed product
decisions", with feature-request prioritisation and roadmapping. "These guys aren't a standard;
they're just a service. However I've been with companies that use this as a tool and that is a
functionality that would be great to have." Not every organisation does changelogs, but it is a
document type anfs would produce: "we'd have a tool or a standard and our own internal store and
changelog.md would be one of those potential plugins, just like backlog.md for our tickets".

The frame: a changelog family with our own tool or convention and our own store (Quire,
placeholder); changelog.md as one possible plugin, as Backlog.md is for tasks (lamb, anfs-gbdqc);
under silver's rule (anfs-t11yo; kernel `docs/architecture/own-wrap-plug.md`). Focus: incorporate
(plug), lift. Which document families earn a tool of their own is the document families
evaluation's (another agent's, asked in lamb's log of 2026-12-28): not re-decided here.

## Plan

**Verdict.** Nothing to adopt and nothing to plug: changelog.md is a small, opaque hosted product
(a feedback board, a roadmap and a changelog page tied to the requests) with no stated API,
export, prices, self-hosting or owner beyond "Delaware", and terms silent on who owns the data;
silver's test 1 and 5 fail. The analogy with Backlog.md holds only halfway: Backlog.md stores
records, a changelog is derived from them (items done plus `Dsm-Item:` trailers), so the plug
point is at the publishing end (vrm's step plugins, lime anfs-s1gc3), and the open standards
there (Keep a Changelog for the page, Atom and JSON Feed for subscribers) come before any vendor.
The changelog itself is already ours: rsm writes it, vrm records and publishes it (magic,
anfs-xhvlj, settled how; relic, anfs-esvxe, holds its open questions). The real gap is ours, not
theirs: 0.51's published "What's new" is rsm's counted sections (Done, Added = items filed,
Waiting on the person, Findings), the store's internals shown to consumers, because no narrative
command is set. Feedback, prioritisation and roadmap are a product's workflow over items and the
ui, not a document family; one mechanism is worth lifting: tell the people who asked when it ships.
Research, every vendor and convention, sources:
[the research](anfs-h88yz-evaluate-changelog-md-vs-anfs-s.research.md).

| Area | They (changelog.md) | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| The changelog document | release notes on its page | rsm `release-notes`, vrm `notes.publish`, `releases/` record (report: relic; audit: lime; dsm: venture anfs-pfjaa) | none | own (ignore theirs) | derived from items and trailers, reconciled; they have only authored posts |
| Its format | unstated (Markdown not said) | the resource's own sections (Breaking, New, Changed, Fixed, Versions); runtime, events CHANGELOG.md by hand | small | plug by protocol: Keep a Changelog 1.1.0 | the one open convention; ours is close already |
| What consumers get | an authored post | kernel `docs/releases/0-51.md`: counted sections, internals, 148 "Added" | large | fix ours | `RSM_NARRATIVE` unset (relic open point 1); the resource's sections not followed |
| Subscribing | email to requesters; RSS unstated | none | medium | plug by protocol: Atom, JSON Feed | any reader, site or SaaS subscribes with no adapter |
| Publish targets | its own hosted page | `docs/releases/` in the notes' part only; vrm `steps:` plugins not built | medium | plug later | lime's contract, with its first adapter when one is named |
| Feedback capture, board, dedupe | portal, "Autopilot" from conversations | anfs's own: bug reports (report unit; `agm message --kind report`); a product's: none | large for a product, not a goal for anfs's toolkit | workflow, not a family | requests are items; a board is a task backend (lamb) |
| Prioritisation score | impact, effort, custom fields | `priority` only (wim) | small | watch | fields exist; a score waits on a product asking |
| Roadmap | public or private board | epics' order in the ui (shale anfs-n1et1; crag anfs-e1zqi; tapir anfs-0km6l) | small | ui, own | a view over epics; no open format exists |
| Close the loop | release note tied to requests, requesters notified | none | medium | lift | the requester is a ref on the item (hrm's people) |
| CSAT, bug alerts, status pages ("soon") | yes, partly announced | operations unit; none | not a goal | ignore | another product's job |

## Ideas to lift

1. **Close the loop.** When a release (or a weekly report) ships an item, the people its refs name
   as asking (a report's sender, hrm's people, anfs-ox8dn) are told, through the notifications the
   person chose. Lands: report (rsm's write step), after hrm.
2. **Keep a Changelog's sections** in `reports/release-notes/report.md`: Added, Changed,
   Deprecated, Removed, Fixed, Security, with Breaking changes first (ours, kept), an
   `Unreleased` head in a repo's CHANGELOG.md. Lands: kernel `reports/release-notes`, report unit.
3. **Feeds.** vrm's publish step writes `docs/releases/feed.xml` (Atom, RFC 4287) and
   `feed.json` (JSON Feed 1.1) beside the pages, an entry a release. Lands: vrm (audit unit), lime.
4. **Now, Next, Later** (ProdPad's convention, no format) as the roadmap view's columns over the
   epics' order and progress. Lands: ui, shale.
5. **Markdown as the source of the changelog site** (Openchangelog, AGPL-3.0: ideas only): the
   website renders `docs/releases/` as written, as Help does. Lands: leather (anfs-z8v5).

**Our distinct ground**: the changelog is reconciled against what shipped (every vendor posts what
someone typed); records and notes in git, no vendor's database; one process for release notes and
a department's weekly report. **Behind**: what consumers read (0.51), no feed, no requester told,
no public roadmap view yet.

**Risks.** A SaaS changelog holds the only copy of the text: lock-in, and changelog.md's terms give
no export and may end without notice; keep the store the record and any vendor a copy. Its feedback
portal would hold end users' personal data under a policy naming no subprocessors. Close-the-loop
notifications reach people: they wait on hrm's records and the person's notification choices.
Unsure: everything about changelog.md beyond its own pages (owner, prices, API, activity: its blog
is eight posts of one day, 2024-11-23).

**Needs the person:**

1. changelog.md neither adopted nor plugged, recorded as ignore: no stated API, export or prices,
   an unnamed owner, terms silent on data; silver's tests 1 and 5 fail. Rec: yes.
2. The changelog stays rsm's and vrm's (rsm writes it, vrm records and publishes it, a typed
   document in the store's `releases/` as venture places it); no changelog tool of its own, and
   the general rule left to the document families evaluation. Rec: yes.
3. The release notes' sections follow Keep a Changelog 1.1.0 (Added, Changed, Deprecated, Removed,
   Fixed, Security), Breaking changes kept first: plug by protocol, the resource's body changed
   (idea 2). Rec: yes.
4. What consumers read is never rsm's counted sections: until a narrative command is set (relic's
   open point 1), vrm's publish step writes nothing into `docs/releases/` and says why, and 0.51's
   page is rewritten for its readers by hand once. Rec: yes. (A rendition from items' own notes is
   magic Q2's, unanswered: not decided here.)
5. Atom and JSON Feed renditions of `docs/releases/` written by vrm's publish step, so any reader,
   the website or a changelog product subscribes with no adapter (idea 3). Rec: yes.
6. Publishing elsewhere (GitHub Releases, the website, a changelog SaaS: AnnounceKit, Beamer,
   LaunchNotes have APIs) is a plug of vrm's step plugins (lime's contract), written with its first
   adapter when one is named; none before. Rec: yes.
7. Feedback, prioritisation and roadmap are a product's workflow, not a document family: a request
   is an item, votes and a score are its fields, the roadmap the epics' view in the ui (shale, with
   Now, Next, Later: idea 4); no feedback tool now. Rec: yes.
8. Feedback boards with an API (Canny, Featurebase, Frill; Fider, AGPL, self-hosted) recorded as
   candidate task backends on lamb's contract, after Jira (anfs-1edxb), built when a product (LGAT,
   an RWS tenant) asks. Rec: yes.
9. Close the loop (idea 1): an item shipped tells the people who asked for it, filed as an idea in
   the report unit, after hrm (anfs-ox8dn). Rec: yes.

**Follow-ups proposed** (not filed): task, report: Keep a Changelog sections in the release-notes
resource (Q3); task, audit: vrm publishes nothing without a narrative, 0.51 rewritten (Q4); task,
audit: Atom and JSON Feed from vrm's publish step (Q5); a line on lime for publish plugins (Q6); a
line on lamb or anfs-1edxb for feedback boards (Q8); idea, report: close the loop (Q9); a line on
shale for Now, Next, Later (Q7).

**Follow**: none; changelog.md shows no activity since 2024 and the conventions are settled.

**Sources**: in [the research](anfs-h88yz-evaluate-changelog-md-vs-anfs-s.research.md), read 2026-12-28.

## Log

### 2026-12-28

- Kept in view (the person, 2026-12-28): the horizontal spread across document families waits; work goes down one vertical first, the ticketing system with several task backends (lamb, anfs-gbdqc). Its questions wait.
