---
type: item
id: anfs-oqlu
title: "Publishing and news, project-agnostic: anfs, cnfs and lgat as the first three"
kind: idea
state: draft
unit_id: rrj1q1u17g
name: jockey
created_at: "2026-12-16T03:08:46+08:00"
generated: {by: claude-code, at: "2026-12-16T03:08:46+08:00"}
---

# Publishing and news, project-agnostic: anfs, cnfs and lgat as the first three

## Spec

**The person, 2026-12-16 (for the record):** the news gathering (anfs-pu32) and the site publishing
(anfs-z8v5) must be agnostic: at least three targets. **anfs** and **cnfs** are technical (their
readers want features, releases, how-tos); **lgat**'s readers are prospective students of personal
development training: what's new for them is not technical (upcoming training dates, programmes,
what the platform lets them do), though the platform's features support it. Open question: is
dsm's format more than software work, is the publisher configurable, or are they different
toolchains?

**Proposed shape (to discuss): one pipeline, three replaceable layers.**
1. **Collectors** (per kind of source, a project picks its set): dsm items and releases (done
   plans → features), packages' feeds (`meta.news`), podcasts, and for lgat its own data (a
   training calendar, programmes, testimonials: from its app's API or a file).
2. **One content format**: dated markdown entries with front matter (`type: feature | release |
   news | event`, audience, tags, links, `generated:`/`verified:` from OKF): the same family as
   dsm's files, but content, not work items. Format 2 stays about work; it is not
   stretched to hold marketing copy. (Format 2 is already domain-neutral enough that lgat's
   non-software work could be tracked in it; that's a separate question.)
3. **Publishers** (per site, configured): the site's repo and framework (Astro for anfs.io), its
   audience and voice, what may go public, which entry types it shows, and the approval rule (PR
   reviewed, or auto). The agent's skill is generic; the per-site config carries the differences.

This is what `rsm run` already does on a small scale: the same facts written for three
audiences (tech, summary, direction). anfs/cnfs share a configuration nearly whole; lgat shares the
pipeline and the format, not the collectors or the voice. A "feature" for lgat is a benefit
("book a session from your phone"), written from the same done items a technical site would list.
