---
type: item
id: anfs-a4jut
title: "The resource hub in the rail: its README sections as its child entries, like Items has"
kind: plan
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T13:23:20+08:00"
closed_at: "2026-12-19T20:28:08+08:00"
generated: {by: claude-code, at: "2026-12-19T13:23:19+08:00"}
---

# The resource hub in the rail: its README sections as entries with their pages as children

The person (2026-12-19) replaced the Kindle-style drawer (this item's first version) with the rail's
own pattern: the resource hub's sections are the rail's dropdowns, as Items, Documents and Register
are. Hover the rail, open Resource hub's arrow: Architecture, Concepts, Guides, Reference. Open a
section's arrow: its pages (Architecture: Overview; Signals, events and work). Click a section
itself: that section's home page. Guides is the case this matters for most; it will grow.

The list is not a second thing to keep: core/docs/README.md already is the index, curated and in
reading order. Its `##` sections are the entries, their links the children, their order the order.

1. `Anfs::Resources` builds the tree from README.md: each `##` section (its heading, intro
   paragraph, links in order, the link text as the label, not the file name). Cached by mtime.
   "Elsewhere" (links that leave the hub) is not a rail entry: it stays on the hub's home page.
   A section whose only link is its own index (Reference -> reference/README.md) has that index's
   links as its children.
2. The rail: the Resource hub entry gets `children:` read per page (the plugin API already has it),
   two levels: sections, then pages. The current page and its section open and highlighted, as the
   rail does for other entries.
3. A section's home page at `/resources/<section>`: the section's own `README.md` when the folder
   has one (reference/ does), else rendered from README.md's section: its heading, intro and the
   pages as a list with each link's description. No new files needed in core/docs.
4. lint (core's docs check, or a spec): a page in core/docs that README.md does not reach is
   reported, so the rail never silently misses one.
5. Follow the anfs-ui-page skill: specs, and a headless Chrome check at desktop and phone widths,
   light and dark (the rail's dropdowns on the phone's menu too).

**Simplified by the person (2026-12-19), replacing points 1-2 above:** one level only, as Items has Board, Waiting on you, Questions and Search: Resource hub's children are its sections (Architecture, Concepts, Guides, Reference). No pages in the rail; a section's home page (point 3) lists its pages.

## Built (core/ui 0.32.0, core 228b971)

- `Anfs::Resources#contents` (`lib/anfs/resources.rb`): docs/README.md's `##` sections that link a
  document of docs/, in order, as `Section(key, title, text, docs)`; read again when README.md's
  mtime changes. Elsewhere (no link into docs/) is not one. A section's key is the one directory its
  pages are in (architecture, guides, reference), else its heading's words.
- The rail: Resource hub's children are the sections, one level (`Rail::Menu` `hub:`, passed by the
  layout); the section a page is under is `aria-current`, the foot's tree open. Other entries
  unchanged. On a phone, System's Resource hub section lists the sections as links.
- `/resources/<section>`: the directory's own README.md when it has one (reference), else
  `Views::Resources::SectionPage`: the heading, crumbs, and the section's text from README.md (intro
  and pages with their descriptions, links rewritten). A document's crumbs go through its section.
- The lint: `Anfs::Resources#unreached` (documents no link from README.md reaches, through the
  documents it links; fenced code ignored). `spec/resources_spec.rb` runs it on core's docs/ (on the
  host, and in the dev image with docs/ mounted, as the ui README's Test now says); clean today.
- Docs: core AGENTS.md "Documentation" says README.md's sections are the hub's and every page must
  be reached; the ui README's Resource hub paragraph.

## Log

### 2026-12-19

- state: ready → done (claude-code)

- 2026-12-19: built as above. Specs 339 examples, 0 failures; RuboCop clean. Deployed with
  `pcm down ui && pcm up ui`. Headless Chrome (Playwright, channel chrome) at 1440x900 and 390x844,
  light and dark: the rail's Resource hub opens to Architecture, Concepts, Guides, Reference; Guides
  opens its home page (three pages listed); on /resources/guides/chorus Guides is current and the
  crumbs are Resource hub > Guides > the page; /resources/architecture and /resources/reference
  render; the other rail entries are the same list; on the phone System lists the sections and a
  section's page renders; no console errors, no horizontal overflow.
