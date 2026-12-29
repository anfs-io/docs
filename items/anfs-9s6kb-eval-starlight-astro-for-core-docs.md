---
type: item
id: anfs-9s6kb
title: "Eval: Starlight (Astro) for core/docs, published at docs.anfs.io and served in the ui under /help"
kind: idea
state: draft
unit_id: docs-cleanup
needs: person
tags: [opening-night]
name: bison
created_at: "2026-12-22T15:12:08+08:00"
generated: {by: claude-code, at: "2026-12-22T15:12:00+08:00"}
---

# Eval: Starlight (Astro) for core/docs, published at docs.anfs.io and served in the ui under /help

The person, 2026-12-22, after herdr's docs (https://herdr.dev/tui/docs/agents/: Starlight 0.36 on
Astro 5, Pagefind search; a sidebar of sections, "On this page", a version picker): the same copy
published at docs.anfs.io and deployed inside the ui. Our website repo is already Astro 5.

**Decided:** (the person, 2026-12-22)
1. One source: core/docs's Markdown in the kernel. Two builds of it: the public site, and the ui's
   copy, served from the ui's container under `/help` (static HTML and a Pagefind index: offline on
   the tailnet, no docs code in the ui).
2. Help is split by who reads it: newcomers see Start here (getting started), Guides, Concepts,
   What's new; the admin mode adds Architecture and Reference (anfs-ky0g6's admin mode).
3. A Getting started tutorial, built on `anfs organization new` and its ui form (anfs-fdmwe).
4. Action links: a page links into the ui where the reader does the thing. One that needs the
   current organisation uses `/~/<kind>/...`; the ui resolves `~` to the current organisation (the
   cookie that remembers it, anfs-ky0g6) and redirects; none selected: the switcher first, then on.
   The ui build keeps them live; the public build renders them as "In your anfs ui: ..." with the
   command beside it, never a dead link. Every action link shows its CLI equivalent.

The eval (project-eval): Starlight against VitePress, Docusaurus, MkDocs Material, Fumadocs, on:
Mermaid; versioned docs per release; building from kernel/docs without copying into the website
repo; two builds from one source (action links); being served by the ui (Roda) under `/help` and
matching its look; the newcomer and admin split; Pagefind offline; build time and toolchain
(declared software, mise); the docs skill's shape (anfs-6j6jt). Numbered recommendations for the
person.

**Decided:** the website and the docs standardise on one framework (the person, 2026-12-22): the
eval also judges each candidate for the website (landing pages, a blog, our own design), and whether
the two are one project or two sharing the framework and a theme.

Scope added by the person, 2026-12-22: the website and the docs should standardise on one framework;
judge each candidate for the marketing website too (landing pages, blog, custom design), and whether
docs and website are one project or two sharing a framework and a theme.

## Eval

Evaluated 2026-12-22. Our side: the docs (kernel/docs: thirteen Markdown pages, no front matter, H1 as
title, relative `.md` links, a Mermaid block in eight of them, README.md the contents), the ui's
Help (lib/anfs/help.rb: a Ruby renderer reading the mounted docs, offline, README's `##` sections as
the rail), the website (Astro 5.17, Tailwind 4, static, zinc-950 custom design, a landing page and
seven architecture pages, no blog yet), compose.yml (docs mounted read-only; the ui image is Ruby
plus a Debian `nodejs`).

### Verdict

Starlight is the right framework, and the proof shows the Decided points work with it as they are:
one source read in place, two builds from one environment variable, live and public action links,
Mermaid, Pagefind offline, about 3 s per build. It needs about 70 lines of our own glue (a remark
plugin and a loader tweak), none of it fragile. VitePress is a close second for docs alone but puts
a Vue toolchain beside an Astro website. Docusaurus is heavy (React, a snapshot-copying version
system) for ten pages. MkDocs Material is out: feature development ended (fixes until 2027-05-05) and
it is Python. Fumadocs is React and Next-centred: right only if the website were Next. For the
website, the same framework (Astro) is the answer, as a second project sharing a theme package.
The costs: Starlight 0.43 needs Astro 7 (our website is on 5), and Starlight's author-facing
features (asides, tabs, cards) are not plain Markdown, so the docs skill must not use them.

### Candidates against the criteria

| Criterion | Starlight | VitePress | Docusaurus | MkDocs Material | Fumadocs |
|---|---|---|---|---|---|
| Stack | Astro (Node), MIT | Vue/Vite (Node), MIT | React (Node), MIT | Python | React, Next first; Astro, React Router, TanStack guides |
| Mermaid | community integration (astro-mermaid 2.2.2): proved, client-side | community plugin (unsure) | built in (`@docusaurus/theme-mermaid`) | via superfences config (unsure) | component or plugin (unsure) |
| Versioned docs | `starlight-versions` 0.10.2, "early development", needs Starlight 0.39+; or build each tag ourselves | none built in (unsure) | built in, snapshots copied into `versioned_docs` | `mike` (unsure) | none built in (unsure) |
| Source outside the project | proved: a loader `base` at an absolute path, nothing copied | `srcDir` (outside the root: unsure) | docs plugin `path` (unsure) | `docs_dir` (unsure) | content-source API (unsure) |
| Two builds, one source | proved: env var read by the config and the remark plugin | config reads env: yes (unsure) | yes (unsure) | yes (unsure) | yes (unsure) |
| Served by Roda under /help | static dir plus `base: /help`: proved | same | same | same | static export only on some frameworks |
| Offline search | Pagefind, built in, 760 KB here | MiniSearch, built in (unsure) | needs a community plugin (unsure) | lunr, built in (unsure) | Orama static (unsure) |
| Match the ui's look | CSS custom properties (`--sl-*`) plus a CSS file; Tailwind 4 supported | CSS variables | Infima variables | palette settings | Tailwind, shadcn-style |
| Website fit | the same Astro; splash landing template; blog by a community plugin or our own collection | home layout only; blog by hand | pages and blog built in; custom design means React components | docs only; overrides | strong if the site is Next |
| Maintenance (npm, 2026-12-22) | 0.43.4 on 2026-12-21, 9.8k stars (GitHub API), weekly releases | 1.6.4; 2.0 alpha | 3.10.2 on 2026-12-22 | maintenance mode | 17.0.3 on 2026-12-20 |

Figures for the four others are from their own sites in part (Material's end of feature development:
its Zensical post; Docusaurus's Mermaid page) and otherwise marked unsure: no proof was built for
them, and the verdict does not hinge on the unsure cells (Starlight already meets every criterion).

### The proof

In `/private/tmp/claude-501/s/890545998482/scratchpad/starlight-proof` (Astro 7.5.3, Starlight
0.43.4, astro-mermaid 2.2.2; npm in that folder only; nothing in any repo or the live ui).
- Content: all thirteen kernel/docs pages straight from `~/.local/share/anfs/sources/anfs/kernel/docs`
  (a loader `base`, no copy) plus one scratch page with a Mermaid block and an action link.
- Mermaid renders (headless Chrome shows the SVG, light and dark themes follow the site).
- Action link written `[Containers](/~/containers "anfs container list")`. Build `ui`:
  `<a href="/~/containers">Containers</a> (anfs container list)`. Build `public`: "In your anfs ui:
  Containers (anfs container list)", no link. Relative `.md` links become routes, with `/help` in the
  ui build.
- Build time: 2.4 s (public) and 3.4 s (ui), 15 pages with the search index; install 13 s, 392 MB
  of node_modules. Output 6.9 MB, 151 files each: 5.6 MB of it is Mermaid's chunks, fetched only by a
  page that has a diagram; Pagefind 760 KB; the HTML 556 KB.
- What it took, so the real thing budgets for it: (1) docs have no front matter and Starlight
  requires `title`: a one-function wrapper of the loader's `parseData` reads the H1, and a remark
  plugin drops the H1 from the body; (2) `README.md` needs an id rule (index); (3) Astro 7's default
  Markdown processor ignores remark plugins unless `@astrojs/markdown-remark` is installed; (4)
  sidebar `autogenerate` is alphabetical, not README order, and has a new syntax since 0.39; (5)
  two content loaders in one collection delete each other's entries (a store workaround), so every
  page has to live in kernel/docs; (6) not tried: the sidebar built from README, the newcomer/admin
  split, a Starlight theme matching the ui, Roda serving it, the version picker.

### Ideas to lift

1. Contents from README.md: the sidebar is built from README's `##` sections and their links, in
   its order, as the ui's Help does today. Lands in the docs-site config.
2. The `unreached` lint: a build that fails when a page is not linked from README (Help does this
   now). Lands in the same build step.
3. A link checker (`starlight-links-validator` 0.27.2) so a dead action or page link fails the build.

### Where we are behind

Nothing on the docs side that Starlight lacks; what we lose is the ui's own rail and chrome around a
doc (Help renders inside the ui), unless Help is an iframe or the theme is made to match.

### Risks

- Astro 7 and Starlight 0.43 are new majors (Sätteri default processor; sidebar syntax changed at
  0.39): pin both, commit the lockfile. herdr runs 0.36.3 on Astro 5.
- `astro-mermaid` and `starlight-versions` are community packages with small maintenance.
- The ui build needs Node at build time (declared with mise), not at run time: the static folder is
  what ships. A release image must carry the built folder.
- Action links are dead on GitHub's rendering of the source (no ui there), and Starlight-only
  syntax would break the ui's present renderer and GitHub.
- Unsure: whether Pagefind's index works from a `base` of `/help` behind the tailnet's Serve proxy
  (not exercised: only the HTML and the static server were).

**Needs the person:** answer the numbered recommendations (yes to all is a valid answer).

1. Adopt Starlight for core/docs (public and in the ui)? Recommendation: yes.
2. Where does the project live? A. `kernel/docs-site/` (config, plugins, lockfile; content is
   `../docs`, not copied; the ui image takes its build). B. The website repo. Recommendation: A:
   docs and the thing that renders them change together, and the ui build needs no website checkout.
3. Starlight version: A. current (0.43, Astro 7). B. pin 0.36 (Astro 5, as the website is now).
   Recommendation: A for docs-site, and the website upgrades to Astro 7 under its own item so both
   share a version.
4. Website and docs: one framework, two projects (Astro; the website stays its custom Tailwind site,
   with a blog as an Astro content collection; docs-site is Starlight), sharing a small theme package
   (colour tokens, fonts, logo) that both import; the website links to docs.anfs.io. The alternative,
   one Astro project, makes the website's build need the kernel checkout and every docs release,
   and couples their deploys. None of the other four suits both jobs: VitePress and Docusaurus
   would need a second framework (Vue or React) beside a custom Astro site, Material is docs only,
   Fumadocs suits a Next site. Recommendation: two Astro projects, one shared theme.
5. The shape of core/docs pages for the docs skill (anfs-6j6jt): plain Markdown only (H1 title, no
   front matter, relative `.md` links, Mermaid fences), no Starlight asides, tabs or MDX, so the
   same files read on GitHub and in any viewer. Recommendation: yes; a build lint rejects the rest.
6. The action-link syntax: `[text](/~/kind/path "the CLI command")`, the title required (the build
   fails without it). Recommendation: yes.
7. The newcomer/admin split (Decided 2): the static output cannot know the mode. A. Roda serves one
   of two builds (`ui` with Start here, Guides, Concepts, What's new; `ui-admin` with everything), the
   build is 3 s each. B. One build, the admin sections hidden by CSS the ui switches (cosmetic; the
   pages are public anyway). Recommendation: A.
8. Mermaid: client-side through `astro-mermaid` (proved; 5.6 MB of lazy chunks, no network needed in
   the ui) rather than diagrams prerendered to SVG at build (needs a headless browser in the
   toolchain). Recommendation: client-side.
9. Versions: not at first (a ui serves only its installed version; releases/ already has the "What's
   new" pages). On the public site later, build each release tag's docs into `/<version>/` from git
   and add a picker, rather than adopt `starlight-versions` (early development). Recommendation:
   defer, then that.
10. The ui's Help: serve the built folder at `/help` from Roda (static files; its rail entry opens
    it), theme Starlight to the ui's colours, and retire the Ruby renderer (lib/anfs/help.rb,
    Views::Markdown for docs) in the same change, no both-ways period. Recommendation: yes.
11. Toolchain: Node declared with mise in docs-site, `npm ci` from the lockfile, the build run by a
    task in the release (and a `pcm` bind hook for the dev ui). Recommendation: yes.

Follow-ups proposed (not filed):
- plan, docs-cleanup: build `kernel/docs-site/` (loader, plugin, README-driven sidebar, the two
  builds, link and unreached checks, theme).
- task, ui: serve the built docs at `/help` and retire the Ruby Help renderer (after the first).
- plan, website: upgrade to Astro 7; extract the shared theme package; add the blog.
- task, docs-cleanup: the docs skill's page rules (5, 6) in anfs-6j6jt.

Follow: add to anfs-pu32, "follow Starlight and astro-mermaid: Astro 7 majors, the Sätteri
processor, the sidebar and versions plugins' stability".

### Sources (read 2026-12-22)

- https://herdr.dev/tui/docs/agents/ (sidebar, search, version picker, edit-page link).
- https://starlight.astro.build/guides/i18n/ (guide list; loader setup); npm and GitHub API for
  Starlight, astro, astro-mermaid, starlight-versions, starlight-links-validator, pagefind, vitepress,
  @docusaurus/core, fumadocs-core, fumadocs-mdx (versions, dates, licences, peer dependencies).
- https://squidfunk.github.io/mkdocs-material/blog/2025/11/05/zensical/ (maintenance mode).
- https://github.com/HiDeoo/starlight-versions ("early development").
- https://docusaurus.io/docs/markdown-features/diagrams; https://vitepress.dev/guide/markdown;
  https://www.fumadocs.dev/docs.
- Ours: kernel/docs, kernel/containers/ui (compose.yml, Containerfile, lib/anfs/help.rb),
  ~/spaces/anfs/website (package.json, astro.config.mjs, layouts, global.css).

**Decided:** the person's answers (2026-12-22):
1. Adopt Starlight, for core/docs public and in the ui.
2. No Node anywhere in the kernel: core/docs stays plain Markdown in the kernel; the Starlight
   project (config, plugins, lockfile, the glue) lives in the website repo and reads kernel/docs
   from a checkout; the ui's image takes the built folder (the ui build), it does not build it.
3. Current Starlight on current Astro: the website moves from Astro 5 to Astro 7 (move fast).
4. The newcomer and admin split, simply: one build; the ui (Roda) serves or hides the admin
   sections (Architecture, Reference) by its mode.
5. The rest as recommended: the sidebar from README.md, the `unreached` check and the link checker
   failing the build, Mermaid client-side, no versions at first, the action-link syntax with the
   CLI command required, Roda serving the folder at `/help`, Node declared with mise in the website
   repo.

Order: the website side (Astro 7, the Starlight project, both builds, docs.anfs.io) can start now;
the ui side (`/help` from the built folder, the `~` redirect, the split) after anfs-2l8z9, which is
changing the ui.

## Website build

Built 2026-12-22 on the website repo's branch `9s6kb` (worktree `~/work/9s6kb-website`, commit
a719519; not merged, not pushed). What is there:
- The website on Astro 7.5.3 and Tailwind 4.3.5: the same eight pages, pixel-identical in headless
  Chrome before and after.
- One npm workspace, one lockfile, Node 26 from `.mise.toml`: the website at the root,
  `theme/` (`@anfs/theme`: the colours and fonts as CSS custom properties, mapped into Tailwind's
  theme by the website and into Starlight's by the docs) and `docs-site/` (Starlight 0.43.4,
  astro-mermaid 2.2.2, starlight-links-validator 0.27.2). Two projects sharing a theme, as
  recommended in 4.
- `docs-site` reads core/docs in place from `ANFS_DOCS_DIR` (default: the installed kernel
  checkout); nothing is copied into the website repo and nothing goes into the kernel. Links out of
  docs/ (a package's README) go to the file on GitHub, from the checkout's origin or
  `ANFS_DOCS_WEB`.
- `ANFS_DOCS_BUILD=public` and `=ui` (`npm run docs:build:public`, `docs:build:ui`; previews on
  4331 and 4332/help). The sidebar is README.md's sections in its order. The build fails on a page
  README does not reach, a dead link or anchor (the links validator), front matter, a `:::`
  directive, and an action link without its CLI command; `npm run docs:test` builds a fixture and
  each failure (7 tests).
- Measured on core/docs (14 pages): 2.9 s (public) and 2.7 s (ui) per build, website 1.0 s;
  `npm ci` 4 s with a warm cache, 401 MB of node_modules. Each build 6.9 MB in about 150 files:
  Mermaid's lazy chunks most of it, Pagefind 752 KB, the HTML 557 KB.
- Proved in headless Chrome on both previews: Mermaid renders, search finds pages (under `/help`
  in the ui build), and an action link is live in `ui` and "In your anfs ui: Containers
  (`anfs container list`)" in `public` (on a scratch copy of core/docs with one test page: core/docs
  has no action link yet).

Found on the way, for core/docs (not changed here): two links to `http://localhost:9292`
(architecture/overview.md, guides/dsm.md) are action links in all but syntax; the link checker is
told to allow local links until they are converted. The newcomer and admin split (Decided 4) is
the ui's, not this build's.

What deploying docs.anfs.io needs, for the person:
1. Hosting: Cloudflare Pages (or Workers static assets) beside anfs.io, as anfs-mu2l plans for the
   website; any static host serves it (no server code, no redirects needed).
2. DNS: a `docs` record in the anfs.io zone (anfs-io/infra) pointing at that project, with its
   certificate.
3. The build in CI: the website repo's workflow checks out the kernel (anfs-io/system, at main or
   at a release tag) beside it, with a read token if that repo is private, and runs
   `ANFS_DOCS_DIR=<checkout>/docs npm run docs:build:public` after `npm ci`; it deploys
   `docs-site/dist-public/` on merge to main. A change to core/docs should also trigger it (a
   dispatch from anfs-io/system, or a schedule).
4. The ui build for the ui's image: CI builds `docs:build:ui` against the same kernel ref the image
   is built from and publishes `docs-site/dist-ui/` as a release asset (or an artifact) the ui's
   Containerfile fetches into the folder Roda serves at `/help`; the image never builds it. For the
   dev ui, a pcm bind hook runs the same build from the local checkouts.

## Log

### 2026-12-27

- Its unmerged branch (a719519) moved from work/ to ~/.local/share/anfs/jobs/9s6kb/website (navy's cleanup, 2026-12-27): kept for this item, not merged.
