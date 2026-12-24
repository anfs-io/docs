# website: the foundation tier (anfs-io/website's own plans, before format 2)

Moved from anfs-io/website's `docs/` on 2026-12-16 (anfs-h0i9), kept as written. The plans were
copied from cnfs-web and still say CNFS in places. Their `state.yml` said every plan was pending;
the repo shows otherwise:

| Plan | What the repo has | Commits |
| --- | --- | --- |
| 01 Astro scaffold | built: Astro 5, Tailwind 4, static output | website@f069854 |
| 02 Landing page | built, the early "ANS and primitives" story (rewritten by anfs-j9ru) | website@f069854, website@c3d335c |
| 03 Architecture pages | built: six pages under `src/pages/architecture/` (rewritten by anfs-j9ru) | website@f069854 |
| 04 GitHub Actions | build and artifact only, no deploy (deploy: anfs-mu2l) | website@f069854 |

Hosting changed: the plans' "origin on PCS behind Cloudflare" is now Cloudflare itself
(anfs-mu2l). `log.yml` had no entries.

The backlog's open entries became ideas in unit `website` where they still apply (blog, analytics,
brand, dark mode); the rest describe the early vision (lead capture into the CRM primitive through
the ANS, an interactive architecture explorer, a contributor portal for primitives, a dogfood
dashboard) and are kept here only, superseded by anfs-j9ru's rewrite and by anfs-z8v5 and
anfs-oqlu for what is published. Preview deployments are part of anfs-mu2l.

---

## `docs/foundation/README.md`

### Foundation Tier — cnfs-web

#### Objective

Get cnfs.io live with a sharp, static Astro site that communicates the CNFS vision and links to the architecture docs. The site should look professional, load fast, and be trivially deployable to a PCS origin behind Cloudflare.

#### Plans

| Plan | Name | Description | Dependencies |
|------|------|-------------|--------------|
| 01 | Astro Scaffold | Initialize Astro project with Tailwind, configure for static output | None |
| 02 | Landing Page | Build the main landing page with hero, layer overview, and CTAs | Plan 01 |
| 03 | Architecture Pages | Add architecture drill-down pages sourced from markdown content | Plan 02 |
| 04 | GitHub Actions | CI pipeline: build on push, artifact for deployment | Plan 01 |

#### Completion Criteria

- [ ] `npm run build` produces a static site in `dist/`
- [ ] Landing page communicates: what CNFS is, who it's for, the layer diagram, Day 1 CRM story, get involved CTA
- [ ] Architecture section has pages for each layer (infrastructure, platform, ANS, agents, primitives, catalog)
- [ ] GitHub Actions builds on push to main and produces a deployable artifact
- [ ] Lighthouse performance score ≥ 90
- [ ] Site renders correctly with no JS (progressive enhancement)

#### Design Constraints

- **No brand guidelines yet** — use a clean, minimal dark theme. Monospace headings, sans-serif body. The content is the brand for now.
- **Static only** — no server-side rendering, no API calls, no dynamic features in this tier
- **Content from cnfs-infra** — the architecture page content mirrors what's in `cnfs-infra/docs/architecture/`. For now, copy the content into Astro markdown files. Later (production tier) we can automate sync.
- **Mobile responsive** — must work well on phone screens, many founders will first see this on mobile

---

## `docs/foundation/plan-01-astro-scaffold.md`

### Plan 01 — Astro Scaffold

#### Context

Files to read before starting:
- `CLAUDE.md` (project overview)
- `docs/foundation/README.md` (tier objectives)

#### Objective

Initialize a clean Astro project with Tailwind CSS, configured for static site generation. This is the foundation everything else builds on.

#### Implementation Spec

##### 1. Initialize Astro Project

```bash
npm create astro@latest . -- --template minimal --no-install
npm install
```

Use the minimal template — we don't want starter content, just the bare framework.

##### 2. Add Tailwind CSS

```bash
npx astro add tailwind
```

Configure Tailwind with a sensible base:
- Dark theme as default (slate/zinc palette)
- Monospace font for headings (`font-mono`)
- Sans-serif for body text (`font-sans`)
- Custom colors for the CNFS layer palette:
  - `catalog`: `#4a9eff` (blue)
  - `primitives`: `#7c4dff` (purple)
  - `agents`: `#ff6d00` (orange)
  - `ans`: `#00c853` (green)
  - `platform`: `#546e7a` (blue-grey)
  - `infra`: `#37474f` (dark blue-grey)

##### 3. Configure Astro for Static Output

In `astro.config.mjs`:
- Set `output: 'static'`
- Set `site: 'https://cnfs.io'`
- Enable Markdown support (built-in)

##### 4. Create Base Layout

Create `src/layouts/Base.astro`:
- HTML boilerplate with proper meta tags
- Open Graph tags (title, description, image placeholder)
- Favicon placeholder
- Global styles (Tailwind base)
- Slot for page content
- Responsive viewport meta tag

##### 5. Create Placeholder Index Page

Create `src/pages/index.astro`:
- Uses Base layout
- Simple "CNFS — Coming Soon" centered on page
- Confirms the full pipeline works

##### 6. Verify Build

```bash
npm run build
```

Confirm `dist/` contains the static output with `index.html`.

#### Test Spec

##### Manual Verification
- [ ] `npm run dev` starts dev server without errors
- [ ] `npm run build` completes without errors
- [ ] `dist/index.html` exists and contains the placeholder content
- [ ] Tailwind classes are being applied (inspect the output CSS)
- [ ] Page is responsive (check at 320px, 768px, 1280px widths)

##### Automated (in CI later)
- Build succeeds with exit code 0

#### Verification

```bash
npm run build && test -f dist/index.html && echo "PASS" || echo "FAIL"
```

---

## `docs/foundation/plan-02-landing-page.md`

### Plan 02 — Landing Page

#### Context

Files to read before starting:
- `CLAUDE.md` (project overview)
- `docs/foundation/README.md` (tier objectives and design constraints)
- `src/layouts/Base.astro` (base layout from plan-01)
- Reference: `~/spaces/cnfs/repos/cnfs-infra/README.md` (content source)

#### Objective

Build the main landing page for cnfs.io. This is the "Day 1 call to arms" — it needs to communicate what CNFS is, who it's for, and why it matters, in a way that makes developers and founders want to dig deeper.

#### Implementation Spec

##### 1. Page Structure

The landing page (`src/pages/index.astro`) should have these sections, in order:

**Hero**
- CNFS logo/wordmark (text-based for now, no image asset needed)
- Tagline: "Build your business like an organism, not an org chart."
- 2-3 sentence description of what CNFS is
- Two CTAs: "Read the Architecture" (→ /architecture) and "View on GitHub" (→ GitHub org)

**The Problem**
- Brief section on SaaS sprawl: silos, integrations, vendor dependency
- Keep it punchy — 3-4 sentences max

**The ANS**
- Introduce the Autonomous Nervous System concept
- The biological metaphor: "In your body, the autonomic nervous system handles everything you don't want to think about..."
- This is the emotional hook — make it land

**The Layer Diagram**
- Visual representation of the six layers (catalog → primitives → agents → ANS → platform → infrastructure)
- Each layer is a styled card/block with the layer color, name, one-line description
- Each links to its architecture page
- This is NOT a Mermaid diagram — build it as styled HTML/Tailwind components so it looks native to the site

**Who This Is For**
- Three audience cards: Founders, Developers, Teams
- Each with a one-line pitch

**Day 1**
- The dogfood story: cnfs.io → CRM → ANS → agents
- "We're the first customer"

**Get Involved**
- Links to architecture docs, GitHub, and a future community channel placeholder
- "This is Day 1" energy

**Footer**
- "CNFS is open source. The nervous system belongs to everyone."
- Links: GitHub, Architecture, (placeholder for community)

##### 2. Components

Create reusable Astro components in `src/components/`:

- `Hero.astro` — hero section
- `LayerCard.astro` — individual layer in the diagram (props: name, description, color, href)
- `LayerStack.astro` — the full layer diagram composed of LayerCards
- `AudienceCard.astro` — "who this is for" card (props: title, description, icon/emoji)
- `Footer.astro` — site footer

##### 3. Content

Pull the content from the cnfs-infra README but adapt it for a website audience:
- Shorter paragraphs
- More whitespace
- Punchier language (it's a landing page, not a README)
- No markdown-style formatting — this is a designed page

##### 4. Responsive Design

- Mobile-first layout
- Layer stack goes vertical on mobile, can be horizontal or staggered on desktop
- All text is readable at 320px width
- No horizontal scrolling at any breakpoint

#### Test Spec

##### Manual Verification
- [ ] Page loads with all sections visible
- [ ] Layer cards link to `/architecture/{layer}` pages (will 404 until plan-03, that's OK)
- [ ] GitHub link goes to the correct org/repo
- [ ] Page is readable and attractive at 320px, 768px, 1280px
- [ ] No layout shifts or overflow issues
- [ ] Lighthouse performance ≥ 90 (static page, should be easy)
- [ ] Page renders fully with JavaScript disabled

##### Content Verification
- [ ] Tagline is present
- [ ] ANS concept is explained with biological metaphor
- [ ] All six layers are represented with correct colors
- [ ] "Day 1" dogfood story is present
- [ ] Footer contains open source message

#### Verification

```bash
npm run build && grep -q "Autonomous Nervous System" dist/index.html && echo "PASS" || echo "FAIL"
```

---

## `docs/foundation/plan-03-architecture-pages.md`

### Plan 03 — Architecture Pages

#### Context

Files to read before starting:
- `CLAUDE.md` (project overview)
- `docs/foundation/README.md` (tier objectives)
- `src/layouts/Base.astro` (base layout)
- `src/pages/index.astro` (landing page for navigation consistency)
- `src/components/LayerCard.astro` (reuse layer colors/styling)
- Reference content in `~/spaces/cnfs/repos/cnfs-infra/docs/architecture/`:
  - `overview.md`
  - `infrastructure.md`
  - `platform.md`
  - `nervous-system.md`
  - `agents.md`
  - `primitives.md`
  - `catalog.md`

#### Objective

Add architecture drill-down pages so visitors can explore each layer of the CNFS stack. Content is adapted from the cnfs-infra architecture docs but rendered as proper web pages with consistent navigation.

#### Implementation Spec

##### 1. Architecture Layout

Create `src/layouts/Architecture.astro`:
- Extends Base layout
- Adds a sidebar or top navigation showing all six layers (with layer colors)
- Highlights the current page
- "← Back to Home" link
- Previous/Next navigation between layers
- Main content area for the page body

##### 2. Content Pages

Create architecture pages using Astro's content collections or plain markdown pages:

```
src/pages/architecture/
  index.astro          ← Overview (links to all layers)
  infrastructure.md    ← Adapted from cnfs-infra
  platform.md
  nervous-system.md
  agents.md
  primitives.md
  catalog.md
```

For each markdown page:
- Use the Architecture layout
- Adapt the content from cnfs-infra docs — same substance, but:
  - Remove Mermaid diagrams (replace with styled HTML components or skip for now)
  - Adjust internal links to use site paths (`/architecture/agents` not `agents.md`)
  - Add frontmatter: title, description, layer color, order

##### 3. Architecture Index

`src/pages/architecture/index.astro`:
- Reuse the LayerStack component from the landing page
- Brief intro paragraph
- Each layer links to its detail page
- Design principles section (from overview.md)

##### 4. Navigation Component

Create `src/components/ArchitectureNav.astro`:
- Lists all six layers in order with their colors
- Highlights current page
- Used in the Architecture layout

##### 5. Link Integration

Update the landing page layer cards to link to the correct architecture pages. Confirm all links resolve.

#### Test Spec

##### Manual Verification
- [ ] `/architecture` shows the overview with links to all layers
- [ ] Each layer page loads with correct content
- [ ] Navigation between layers works (previous/next)
- [ ] "Back to Home" returns to landing page
- [ ] Current page is highlighted in navigation
- [ ] All internal links resolve (no 404s within the architecture section)
- [ ] Pages are readable on mobile (320px)
- [ ] Landing page layer cards now link to correct architecture pages

##### Content Verification
- [ ] Each page has: title, description, main content, layer-specific details
- [ ] Infrastructure page explains PCS and the Personal → Private → Public journey
- [ ] ANS page includes the biological metaphor
- [ ] Primitives page explains the contract and composition model
- [ ] Catalog page includes the SaaS replacement table

#### Verification

```bash
npm run build && \
  test -f dist/architecture/index.html && \
  test -f dist/architecture/infrastructure/index.html && \
  test -f dist/architecture/nervous-system/index.html && \
  test -f dist/architecture/agents/index.html && \
  test -f dist/architecture/primitives/index.html && \
  test -f dist/architecture/platform/index.html && \
  test -f dist/architecture/catalog/index.html && \
  echo "PASS" || echo "FAIL"
```

---

## `docs/foundation/plan-04-github-actions.md`

### Plan 04 — GitHub Actions

#### Context

Files to read before starting:
- `CLAUDE.md` (project overview)
- `docs/foundation/README.md` (tier objectives)
- `package.json` (for build commands)

#### Objective

Set up a GitHub Actions CI pipeline that builds the site on every push to main and produces a deployable artifact. This is the foundation for automated deployment — the actual deployment to the PCS origin will be configured separately when the server is ready.

#### Implementation Spec

##### 1. Build Workflow

Create `.github/workflows/build.yml`:

```yaml
name: Build

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: actions/setup-node@v4
        with:
          node-version: 22
          cache: npm

      - run: npm ci
      - run: npm run build

      - uses: actions/upload-artifact@v4
        if: github.ref == 'refs/heads/main'
        with:
          name: site
          path: dist/
          retention-days: 30
```

##### 2. Key Decisions

- **Node 22** — current LTS, matches what we'll use locally
- **npm ci** — clean install from lockfile, reproducible
- **Artifact on main only** — PRs validate the build but don't store artifacts
- **30 day retention** — enough to roll back if needed
- **No deployment step yet** — the PCS origin server isn't ready. When it is, we'll add a deploy job that rsync's or scp's the artifact to the origin. For now, the artifact is downloadable from the Actions UI.

##### 3. Branch Protection (Manual)

Document in the README that the repo should have:
- Require PR reviews before merging to main (when team grows)
- Require build to pass before merging

This is a manual GitHub setting, not something CI configures.

#### Test Spec

##### Manual Verification
- [ ] Push to main triggers the workflow
- [ ] Workflow completes successfully
- [ ] Artifact named "site" is available in the workflow run
- [ ] PR to main triggers the workflow (build only, no artifact)
- [ ] Build failure is surfaced in the PR checks

##### Verification on CI
- [ ] `npm ci` installs without errors
- [ ] `npm run build` completes with exit code 0
- [ ] `dist/` directory is non-empty

#### Verification

Push to main and confirm the workflow passes in the GitHub Actions UI. Download the artifact and verify it contains `index.html` and the architecture pages.

---

## `docs/backlog.md`

### Backlog

#### Content & Features

##### Blog / Articles Section
Add a blog for thought leadership content, project updates, ecosystem news. Defer until there's content to publish and a cadence established.

##### ANS-Connected Lead Capture
Contact form or CTA that pushes leads into the CRM primitive via the ANS. Blocked on: ANS and CRM primitive being operational.

##### Interactive Architecture Explorer
Replace static Mermaid diagrams with an interactive visualization — click to zoom, animated data flow, live telemetry demo. Nice-to-have, not Day 1.

##### Contributor Portal
Dedicated section for primitive contributors: SDK docs, submission process, showcase of community primitives. Needs: primitive SDK and catalog format to be defined first.

##### Case Studies / Dogfood Dashboard
Live dashboard showing CNFS running its own business — real telemetry, real agent actions, real metrics. The ultimate proof point. Blocked on: everything actually running.

#### Design & Brand

##### Brand Guidelines
Logo, color palette, typography, tone of voice. Defer to a dedicated branding exercise.

##### Dark Mode
Support dark/light theme toggle. Add after base design is solid.

#### Infrastructure

##### Staging Environment
Preview deployments for PRs. Add when the team grows beyond one person or when builder agents start making changes.

##### Analytics
Privacy-respecting analytics (Plausible, Umami, or similar). Add once there's traffic to measure.

