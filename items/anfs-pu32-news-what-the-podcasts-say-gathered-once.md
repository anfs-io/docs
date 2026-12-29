---
type: item
id: anfs-pu32
title: "News: what the podcasts say, gathered once, shown in the ui"
kind: idea
state: draft
unit_id: toolkit-api
name: almond
created_at: "2026-12-16T02:34:44+08:00"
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
  dsm's items). Done once, centrally; the person (or a rule) approves what's published.
- **A ui plugin pulls it:** a News page in anfs-ui that reads the repo (or a JSON feed the site
  builds), filters by tag, and marks what's read. A plugin, not core/ui: the ui would need a
  plugin seam first (pages from another package or source), which is useful anyway (the reports
  and hosts views, anfs-zj4i, could be the first internal case).
- **Links back to work:** "devvm: worth a look" → a button that files an idea item in the
  project (what we did by hand today: anfs-xvox).

Open: rights (summaries and links only, never full transcripts), which feeds, cost per episode,
and whether it's one shared feed or per-person interests.

**Addendum (the person, 2026-12-16): the wrapped tools too, categorized, shown as tiles.**
- **Sources beyond podcasts:** the projects anfs wraps (tailscale, 1Password, Bitwarden, Rails,
  Solana, podman, NATS, mise, Claude Code...): their blogs, release notes and changelogs (RSS/Atom
  where offered, GitHub releases otherwise). The list comes from the record, not by hand: each
  package can name its upstream's feeds (`meta: {news: [<url>...]}`, beside `url:`/`upstream:`),
  so `ppm list --all --meta news` is the watch list and a new package brings its feeds.
- **Categorized:** each entry gets a category (security, release, breaking change, deprecation,
  practice, tool to try) and the packages it concerns; a breaking change or a security notice for
  an installed package is the one kind that's also worth an inbox line or a notification.
- **In the ui:** a page of tiles, newest first, grouped or filtered by category (in the style of
  theregister.com's front page): a headline, a one-line summary, the source and date, and a link
  to the source for the full story. "Only what I have installed" as a filter.
- Same pipeline as the podcasts: gathered and summarized once centrally, published to the news
  repo (and anfs.io), the ui plugin pulls it.

**Decided (the person, 2026-12-16): the packages' feeds first, the podcasts second.** The first
cut is the wrapped tools' news: `meta.news` in package.yml, the gatherer over `ppm list --all
--meta news`, categorized entries in the news repo, the ui's tiles. Podcasts come after: they need
more than a declaration (transcripts or speech-to-text, longer summaries, rights).

**Agnostic (the person, 2026-12-16):** for anfs, cnfs and lgat alike: see anfs-oqlu.

**The person, 2026-12-16 (later):** each user rates each news item's relevance, over time; the
app stores the ratings and a decision model ("Jev or similar", as the person said: identified on
2026-12-20 as TypeSafe AI's Jev, below; a learning-to-rank or bandit model is the alternative) refines the feed per user. To design with
it: the rating's shape (thumbs, 1-5, or relevant/not plus why), where ratings live (per user,
private by default; the shared summaries stay the same for everyone), the model (start simple:
per-tag weights from ratings with decay, then a contextual bandit or a small ranker once there is
data), cold start (tags from the user's spaces and installed packages), and explaining a rank
("shown because you rated X tools up").

- 2026-12-17, the person: **follow goadesign/chorus** (Go, MIT, one main developer, 48 releases since late October 2026; close to our planned messages, anfs-basy; uses herdr): its releases belong in the news feed. Also re-read Chorus-AIDLC before anfs-basy's design is fixed (anfs-aq89).
- 2026-12-20, the person: **follow TypeSafe AI's Jev**, a "System One" decision model: text or JSON in,
  typed answers (yes/no, choice, score tiers) with calibrated probabilities out, no prose; hosted
  API only, versions pinned (https://typesafe.ai/blog/introducing-system-one-models-and-jev). Its
  releases and pricing belong in the news feed. Watch for independent calibration results (its
  own are self-reported), pricing after 2026-12-31, and whether the pinned version holds. It is
  the trial first-pass judge for reports (anfs-koj0a) and a candidate for ranking this feed.
- 2026-12-28, the person (lamb, anfs-gbdqc, y all): **follow Backlog.md** (MrLesk/Backlog.md, MIT) as
  the upstream of task backend 2 (spectrum, anfs-tm7x2): its CLI's JSON schema and data version on
  each release (the backend pins 2.1.x), and its terminal ui.
