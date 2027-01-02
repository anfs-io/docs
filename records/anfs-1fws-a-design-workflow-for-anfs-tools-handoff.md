---
type: item
id: anfs-1fws
title: "A design workflow for ANFS: tools, handoff and the records"
kind: idea
state: ready
unit_id: uotja1xh2r
created_at: "2026-12-16T09:36:05+08:00"
tags: [design]
name: toolbox
generated: {by: claude-code, at: "2026-12-16T09:33:21+08:00"}
---

# A design workflow for ANFS: tools, handoff and the records

Read the recommendation, then answer the 12 questions at the end (reply with
the numbers you change; the rest stand as recommended).

## Summary

anfs-ui's last iterations (anfs-xhlj, anfs-6vcb) were built with our ux-design skill and Vercel's
guidelines and still felt basic. The skills are a floor, not a ceiling; the briefs said what to
build, not what it should feel like; you chose from 20 questions in text, never from pictures; and
nobody compared the result with a reference. Research (the attachment
`records/anfs-1fws-a-design-workflow-for-anfs-tools-handoff.research.md`) says the same: teams that
get good results from AI put the **design system in the repo as data**, choose **from pictures**,
and **check the build against the picture**. Teams that let a generator pick get the stock shadcn
look.

**Recommendation.** Commit to an open, tool-neutral **handoff layer** and let the tools plug into it:

1. **Tokens in git** in the W3C format (DTCG 2025.10), built into anfs-ui's CSS variables.
2. **The ruby_ui kit as the contract**, shown by a `/design` catalogue page in the app.
3. **Mockups as an item's attachment**: 2-3 directions, as pictures and HTML.
4. **Your choice through `needs: person`**, made on the phone in anfs-ui.
5. **Agents build against the chosen mockup** and attach a side-by-side check.

For drawing: **Stitch now** (you already use it; free; HTML/Tailwind, DESIGN.md and MCP out), with
Claude Design tried once in the pilot. **Penpot, self-hosted as a pcm container, as the designer's
canvas** when a designer is in sight (open source, SVG/JSON files, design tokens, and an MCP
server that reads and writes). Figma stays the fallback if the designer insists; the handoff does
not change. Start with a pilot: the anfs-ui Work › Items list (anfs-6vcb) taken through the workflow.

## The tools

The detail and every source are in the research attachment. As of 2026-12-16. "Agents" means
whether an agent (Claude Code) can read and write the tool's work.

| Tool | For | Design → code | Out (open?) | Agents | Designer collaboration | Self-host | Cost | Lock-in |
|---|---|---|---|---|---|---|---|---|
| **Google Stitch** | Fast ideas from a prompt, sketch, screenshot or voice | HTML with Tailwind (agent rewrites in Phlex) | HTML, PNG, DESIGN.md, Figma paste | MCP and SDK (API key; details 3P) | Share links; no real-time co-editing | No | Free (≈400 credits/day, no paid tier) | Canvas medium-high (Labs); outputs low |
| **Claude Design** | Visual work with Claude, from your codebase's system | Handoff bundle to Claude Code | HTML, PDF, folder, Canva | Claude Code (`/design`, 3P); no MCP | Org sharing, comments | No | In your Claude plan | Medium |
| **Penpot** | Product design; a designer's daily tool | Inspect (CSS, SVG, HTML of divs); agent reads frames | SVG, PNG, PDF; `.penpot` = ZIP of JSON; tokens JSON | Official MCP, read and write (`execute_code`) | Real-time, comments, view mode | **Yes** (compose: JVM backend, Postgres, Valkey) | Free self-hosted; hosted free or $7/editor | **Low** |
| **Figma** | Product design; the industry default | Dev Mode, MCP `get_design_context`; Make is React only | SVG/PNG/PDF per element; `.fig` closed | Best MCP: read, and write on the remote server (`use_figma`, `html_to_figma`) | Best in class | No | $16-55 Full, $12-25 Dev seat/month | High (variables API Enterprise only) |
| **Canva** | Brand, marketing, slides | Canva Code makes HTML pages, not product UI | PDF, PNG, Office | MCP server | Real-time | No | Free and paid | High |
| **v0, Lovable, Bolt** | Apps in React/Next | Their own React code | React (GitHub sync) | MCP/API (v0 beta) | Little | No | $25-30/month and usage | High; code thrown away here |
| **Magic Patterns, Subframe, UX Pilot, Framer, Uizard, Onlook** | Generators, site builders | React, or hosted | React, HTML (UX Pilot), Figma | Several have MCP | Varies | Onlook only (Next.js only) | Varies | High for us |
| **Excalidraw** | Wireframes and flows | None | JSON, SVG, PNG | MCP | Real-time | Yes | Free | None |

What that means for ANFS:

- **Every generator but Stitch writes React.** For Roda + Phlex + ruby_ui, a tool's code is a
  reference, never what ships. The agent writes the Phlex; the handoff has to carry intent
  (pictures, tokens, component names), not code.
- **Only Penpot fits every ANFS value**: open source, self-hostable, open files, tokens, an agent
  that can draw in it. What it lacks: maturity next to Figma, a shadcn/ruby_ui kit (we build it),
  and DTCG 2025.10 export (merged for 2.21, not yet released).
- **Stitch is the right first tool and the wrong system of record**: free, good, and agent-ready,
  but a Labs product with quotas that change without notice. Nothing canonical lives in it.
- **Canva** stays the tool for anfs.io's brand (anfs-jkim), not the ui.

## The handoff layer

What is committed, whichever tool drew the picture.

1. **Tokens.** `design/tokens/*.tokens.json` in the app's repo (for anfs-ui: core/containers/ui),
   DTCG 2025.10, with a resolver file for light and dark. A build (Terrazzo's CLI, or a small Ruby
   script if we would rather not add Node) writes the CSS variables anfs-ui already has
   (`--surface`, `--text`, `--accent`, `--good`...), which `@theme inline` maps to ruby_ui's names.
   Today those values are written by hand in `public/app.css`; this makes them data a design tool
   imports (Penpot, Figma via a plugin) and an agent edits. Google's DESIGN.md is exported for
   Stitch (light only: it has no modes), so Stitch draws in our colours and type.
2. **The kit.** ruby_ui's 54 components, named as shadcn's, are the contract. A development
   `/design` page in anfs-ui renders each component we use, with every variant and state, in our
   tokens, light and dark. It is the catalogue you and a designer look at, the reference an agent
   reads, and the screenshot target. A designer's kit (Penpot, later) mirrors it name for name; an
   agent can build that kit through Penpot's MCP.
3. **References.** A design brief names 2-3 products you admire for this page and why, with
   screenshots, before any mockup. This is the point of view the last iterations lacked.
4. **Mockups.** An item's attachment directory, `<id>-<slug>.mockups/` (in `items/`): `README.md` (the
   directions, the brief and prompt, the tool and its link, the date), and per direction a phone
   and a desktop PNG and the tool's HTML. Committed, small (a budget of about 2 MB per item).
5. **The check.** The built page screenshotted at the mockup's sizes, beside the chosen direction,
   critiqued by the agent (a vision comparison, the ux-design critique table) and attached as
   `<id>-<slug>.check.md`. A pixel diff against a mockup is noise (fonts, invented data);
   after you sign off, Playwright baselines in the code repo catch regressions.

## Three ways to run it

**A. Code-first mockups.** The agent builds 2-3 directions as real Phlex pages behind a
`/design/mockups/<item>` route, with our tokens and ruby_ui; you click through them over the
tailnet; the chosen one becomes the code. Nothing new to adopt and nothing thrown away; full
fidelity to what can be built. But it is the same model and the same kit that made the "basic"
pages, so the directions tend to look alike; slow to try a wild idea; nothing a designer can open.
Fits: small changes, and a fallback.

**B. Stitch to explore, open handoff to build.** The agent writes the brief and the references,
exports DESIGN.md from our tokens, and generates 2-3 directions in Stitch (through its MCP, or you
in Stitch's app by voice or sketch); the exports go into the item's mockups; you choose on the
phone; the agent builds in ruby_ui against the choice and attaches the check. Varied, fast and
free; your Stitch experience counts. But Stitch's HTML is rewritten, not used; a Labs product can
change its limits or close; a designer cannot really work in it.
Fits: now, with you as the designer.

**C. Penpot as the design system's home.** Penpot runs as a pcm container on a host of yours; the
ruby_ui kit and the tokens live in it (built by an agent from `/design` and the token files);
mockups are Penpot boards, drawn by a designer or by an agent through MCP; agents read the chosen
board (`export_shape`, `execute_code`) and implement it; the attachment keeps the PNGs. Open,
self-hosted, designer-grade, agents read and write. But it is the most to set up: a container with
a JVM and 4-8 GB, a kit to build, a young MCP, no generator of its own (Stitch or an agent still
makes first ideas).
Fits: when a designer is in sight, or when B's mockups need editing by hand.

**Recommended: B now, on the handoff layer, with C prepared as phase 3; A for small changes.** The
layer is what makes the tools swappable: if Stitch closes, B becomes A or C with nothing lost but
convenience; if the designer brings Figma, C runs with Figma's MCP in Penpot's place and the
tokens, kit, attachments and checks stay.

## What changes in dsm

- **No new kind or state.** A design is a step of a plan, not a kind of work: the plan item gets
  the tag `design`, a `.mockups/` attachment, and `needs: person` while you choose. FORMAT.md
  gains a short section: the `mockups` and `check` attachment parts, the tag, and an optional
  `## Design` section (between Spec and Plan: the brief, the references, the chosen direction and
  why). An optional lint warning: an attachment file over 1 MB.
- **The ui shows mockups.** The item page lists an item's attachments; a `.mockups/` directory
  renders as a gallery, phone pictures first, the HTML in a sandboxed frame; Waiting on you shows
  the gallery with the ask; you answer "B" there (anfs-xhlj's question 14, a `dsm reply` verb),
  or in chat until it exists.
- **A small helper**, `dsm attach <id> <part> <files...>`, copies files into the attachment's
  name, so an agent never invents the path.
- **The unit `design`** (new) holds this work and, as it settles, a feature catalog.

## What changes in the skills

- **ux-design**: mockup-first for any new screen or redesign: brief (the problem, the user, the
  feel; not the layout), references with screenshots, 2-3 directions as pictures attached to the
  item, `needs: person`, then build against the choice and attach the check. Ask with pictures, not
  20 text questions. A new reference, `references/mockups.md`: making directions with Stitch (MCP
  and manual), with code (A), later Penpot; the attachment layout; the check. The checklist stays
  as the floor.
- **ruby-ui**: tokens are data (`design/tokens`), never hex in a view; the `/design` catalogue is
  where a new component or variant is shown first; ruby_ui's MCP server and llms.txt as the
  component reference.
- **Later**: a `design-handoff` skill if the token build and the catalogue grow rules of their own;
  a `stack/stitch` package declaring the MCP key's fnox wrap; a `stack/containers/penpot` pcm
  container.

## Plan, in phases

1. **Pilot (one item, a week of work)**: the anfs-ui Work › Items list. anfs-6vcb's asks (a
   sortable table, no default grouping, breadcrumbs) are its constraints; the directions differ in
   look and feel. Steps: references (Linear, Plane, GitHub Projects), a brief, DESIGN.md from
   today's app.css by hand, three directions in Stitch and one code direction (A) for comparison,
   one tried in Claude Design; attach; you choose on the phone (by the PNGs in chat or a Stitch
   share link until the ui shows them); build; the check; a retrospective in the item (time, what
   was thrown away, how close it came, which tool earned its place).
2. **The handoff layer**: tokens as DTCG files and their build in core/ui; the `/design`
   catalogue; the attachment and gallery in dsm (FORMAT.md, `dsm attach`, the ui); the
   ux-design and ruby-ui updates; Playwright baselines for the pages you sign off.
3. **Designer-ready**: Penpot as a pcm container (on the host you choose), the ruby_ui kit in
   Penpot built through MCP from `/design`, tokens imported (2.21's DTCG import), one page designed
   in Penpot end to end. Done before a designer starts, not after.
4. **Spread**: the same workflow for cnfs's appwork (Rails, ruby_ui) and anfs.io (Astro); the brand
   (anfs-jkim) sets tokens through the same files.

## Decisions

**Decided:** (the person, 2026-12-16) 1: commit to the handoff layer; tools are replaceable.
**Decided:** (the person, 2026-12-16) 2 and 4: **Penpot first**, not Stitch: the self-hosted open
canvas is the tool the person learns now, so the pilot runs through it (phase 3's Penpot container
moves ahead of the pilot); Stitch and Claude Design stay optional for quick exploration. 3 (Stitch's
MCP key) is moot for now.
**Decided:** (the person, 2026-12-30, reversing 2 and 4's tool) **Google Stitch first**: the design tools' integration starts with Stitch (exploring directions, its MCP or export, into the handoff layer: DTCG tokens, DESIGN.md, mockups committed); Penpot later, maybe (the person: "Stitch first and then Penpot if maybe"), no longer ahead of the pilot. The precursor to topsoil (anfs-s6o0e), the home pages.
**Decided:** (the person, 2026-12-16) 6: mockups committed, as recommended.
**Decided:** (the person, 2026-12-16) 11: the references as suggested (Linear, Plane, GitHub
Projects, Vercel's dashboard); the person does not assess them further.
**Decided:** (the person, 2026-12-16, asked in chat) 5: Penpot runs on **Sapphire** (32 GB, usually
on), a pcm container served on the tailnet like the ui.
**Decided:** (the person, 2026-12-16) 7: no new kind or state: the tag `design`, the mockups
attachment, `needs: person` while choosing.
**Decided:** (the person, 2026-12-16) 8: W3C (DTCG) tokens JSON is the source of truth; anything
else is generated from it.
**Decided:** (the person, 2026-12-16) 9: until the ui shows a gallery (anfs-0cdi), mockups are
reviewed on the phone through **Penpot's share link** (on Sapphire, over the tailnet), posted in
chat.
**Decided:** (the person, 2026-12-16) 10: the pilot is the **Work › Items list**.
**Decided:** (the person, 2026-12-16) 12: the brand (anfs-jkim) after the pilot.
Every question is answered. Note for 10: anfs-6vcb
was built meanwhile (sortable table, optional grouping, breadcrumbs), so the pilot takes the
Items list as it is now, its look open.

## Needs the person (answered 2026-12-16)

Reply with the numbers you change; the rest stand as recommended.

**1. Commit to the handoff layer, tools replaceable?** Recommended: yes. Tokens, kit, mockups as
attachments, your choice by `needs: person`, the check: these are ANFS's; tools come and go.

**2. The exploration tool for now?** Recommended: Stitch, with Claude Design tried once in the
pilot beside it. Not Figma or v0 (React, paid seats, closed files).

**3. Stitch's MCP key?** Recommended: not for the pilot: you or the agent export by hand (ZIP or
copy). After the pilot, if it earns its place, you make a key in Stitch's settings and put it in
the vault (fnox), never in a file; `stack/stitch` declares the wrap.

**4. The designer's canvas?** Recommended: Penpot, self-hosted, prepared in phase 3 before a
designer starts; if the designer arrives with Figma and will not move, Figma with its MCP, the
handoff unchanged. Your call when it comes; this sets the default.

**5. Where Penpot would run?** Recommended: a pcm container on the always-on host that runs
anfs-ui over the tailnet (it needs 4-8 GB), reusing `stack/postgres` and `stack/valkey` if its
versions allow; not on the laptop.

**6. Mockups committed to the docs repo?** Recommended: yes, as `<id>-<slug>.mockups/` (in `items/`), PNGs
and the tool's HTML, about 2 MB per item; screenshots of the build are generated and not committed,
but the side-by-side check (two images and the critique) is.

**7. No new item kind or state for design?** Recommended: yes: the tag `design`, the attachment
parts `mockups` and `check`, an optional `## Design` section, and `needs: person` while you choose.

**8. The canonical token format?** Recommended: DTCG 2025.10 JSON with a resolver (light, dark),
in the app's repo; DESIGN.md generated from it for Stitch. Not DESIGN.md as the source: it is
alpha and has no dark mode.

**9. Reviewing on the phone?** Recommended: anfs-ui's item page and Waiting on you show the
gallery over the tailnet (phase 2); in the pilot, the PNGs in chat or Stitch's share link.

**10. The pilot page?** Recommended: the Work › Items list, taking anfs-6vcb through the workflow
(its asks as constraints, the look open), and anfs-6vcb waits for it. The alternative is Home,
which has more room for a point of view but no pending item.

**11. The references for anfs-ui?** Recommended: Linear (density, keyboard, the item page), Plane
(an open-source Linear), GitHub Projects (tables), Vercel's dashboard (calm status). Add the ones
you like; their screenshots go in the pilot's brief.

**12. The brand first or after?** Recommended: after the pilot: the pilot keeps today's palette
and accent; anfs-jkim's brand later sets the tokens through the same files, for the ui and
anfs.io alike.

## Log

### 2026-12-30

- gathered by anfs-s6o0e (the person, 2026-12-30): the organisation's and spaces' home pages redesigned for people after dill, with the design tools' integration (toolbox) as the precursor.
