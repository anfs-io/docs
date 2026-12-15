---
type: item
id: anfs-pu32
title: "News: what the podcasts say, gathered once, shown in the ui"
kind: idea
state: draft
unit: toolkit-api
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T02:34:44+08:00"}
---

# News: what the podcasts say, gathered once, shown in the ui

## Spec

**The person's idea, 2026-12-16.** Not designed; not core.

The person follows podcasts (Syntax and others) that are a stream of tools and practices worth
knowing (devvm, swamp-club came from one). Idea: an agent gathers them, summarizes, and publishes
once; every anfs user's ui shows it.

Shape, as discussed:
- **A side project, not core:** a news repo (and/or a page on anfs.io) that an agent keeps:
  watch the feeds (podcast RSS; transcripts where published, else speech-to-text), summarize each
  episode to the tools and practices it names, tag them, link the source, and commit dated
  entries (one markdown file each, front matter for tags and links: the same format family as
  chorus's items). Done once, centrally; the person (or a rule) approves what's published.
- **A ui plugin pulls it:** a News page in anfs-ui that reads the repo (or a JSON feed the site
  builds), filters by tag, and marks what's read. A plugin, not core/ui: the ui would need a
  plugin seam first (pages from another package or source), which is useful anyway (the reports
  and hosts views, anfs-zj4i, could be the first internal case).
- **Links back to work:** "devvm: worth a look" → a button that files an idea item in the
  project (what we did by hand today: anfs-xvox).

Open: rights (summaries and links only, never full transcripts), which feeds, cost per episode,
and whether it's one shared feed or per-person interests.
