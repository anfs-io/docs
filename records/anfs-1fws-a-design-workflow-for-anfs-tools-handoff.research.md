---
type: document
kind: research
created_at: "2026-12-16T09:36:05+08:00"
---

# anfs-1fws research: design tools, the handoff layer, and how teams work (2026-12-16)

The research behind [anfs-1fws](anfs-1fws-a-design-workflow-for-anfs-tools-handoff.md). Web search and
fetches on 2026-12-16; nothing installed, no account made. Each claim carries its source and the
source's date ("read 2026-12-16" when the page has none). **(vendor)** marks a vendor's own claim,
**(3P)** a third party's report, **[unverified]** what could not be confirmed from a primary source.
Several key claims were fetched twice (Stitch Loop, the LogRocket review, DESIGN.md, Claude Design,
Penpot's MCP page, ruby_ui's llms.txt, Lost Pixel); the rest rest on one fetch or a search snippet.

## 1. Tools

### Google Stitch (Google Labs)

- **What**: an "AI-native infinite canvas". Launched at I/O, May 2025; Gemini 3 from 2025-12-10
  ([Google](https://blog.google/innovation-and-ai/models-and-research/google-labs/stitch-gemini-3/)).
  March 2026: a design agent, an agent manager exploring directions in parallel, voice critique,
  design-system extraction from a URL, up to 5 screens per generation
  ([Google, 2026-03-18](https://blog.google/innovation-and-ai/models-and-research/google-labs/stitch-ai-ui-design/)).
  I/O 2026: "vibe design" from a prompt, voice, a codebase or design files
  ([Google, 2026-05-19](https://blog.google/innovation-and-ai/models-and-research/google-labs/stitch-updates/)).
  Still labelled a Labs experiment; the docs now redirect to `stitch.google.com`.
- **Inputs**: text, sketches and images, screenshots, a URL, code, voice.
- **Outputs**: HTML with its styling (Tailwind, per 3P) to the clipboard or a ZIP (HTML, images and
  a `design.md`); Copy to Figma (auto layout, named layers; historically not from every mode, and
  forum reports of failures into 2026); send to AI Studio; Netlify publish; a PRD-like project
  brief (it invents an audience and objectives); MCP
  ([LogRocket hands-on, 2026-12-02](https://blog.logrocket.com/ux-design/google-stitch-hands-on-review/) (3P);
  [Google AI forum](https://discuss.ai.google.dev/t/exporting-stitch-to-figma/104903)).
  Claims that it exports React, Vue, Flutter or SwiftUI appear only in 3P articles **[unverified]**.
- **Agents**: an official SDK and MCP proxy, `@google/stitch-sdk`
  ([github.com/google-labs-code/stitch-sdk](https://github.com/google-labs-code/stitch-sdk)), a CLI
  (`@google/stitch` 0.13, "commands may change"), and a remote MCP server authenticated by an API key
  made in Stitch's settings (some sources say OAuth; the SDK takes either). Google's own codelab
  pairs it with Antigravity
  ([codelab](https://codelabs.developers.google.com/design-to-code-with-antigravity-stitch)); 3P
  guides with Claude Code ([pasqualepillitteri.it](https://pasqualepillitteri.it/en/news/647/google-stitch-mcp-export-claude-code-design-to-code)).
  The endpoint and the tool names come from 3P sources **[unverified]**.
- **Cost and limits**: free; no paid tier. 2025: 350 standard + 50 experimental generations a
  month (forum). November 2026: 400 credits a day, reset 00:00 UTC (LogRocket). No official quota
  page.
- **Quality (LogRocket, 2026-12-02)**: much better than 2025, "far more polished"; screens can be
  crowded; switching design system on a finished design breaks layout and contrast; a website
  import drifts in colour and type; prototype links to ungenerated screens do nothing; code quality
  and accessibility not assessed.
- **Collaboration**: share links; no evidence of real-time multi-user editing.
- **Direction**: Stitch Loop (2026-11-18), a long-running "product agent" that connects to a repo
  and metrics and opens pull requests for review; waitlist, Ultra first
  ([Google](https://blog.google/innovation-and-ai/models-and-research/google-labs/stitch-loop/)).
  Stitch is growing, not being sunset; but Google's Firebase Studio closes 2027-03-22
  ([Firebase](https://firebase.google.com/docs/studio/migrating-project)), a reminder of how Labs
  products end.
- **DESIGN.md**: Google open-sourced the format Stitch uses, 2026-04-21
  ([Google](https://blog.google/innovation-and-ai/models-and-research/google-labs/stitch-design-md/);
  [github.com/google-labs-code/design.md](https://github.com/google-labs-code/design.md), read
  2026-12-16). Apache-2.0, version `alpha` ("expect changes"). YAML tokens (colors, typography,
  rounded, spacing, components and their variants) in front matter, Markdown rationale in fixed
  sections. CLI `npx @google/design.md lint` (structure, broken references, WCAG contrast), `diff`,
  `export --format css-tailwind` (a Tailwind 4 `@theme`), `json-tailwind`, `dtcg`, `spec`. **No
  modes**: one value per token, so light and dark are not expressed (groups could fake it; the spec
  does not say).
- **Lock-in**: medium-high for the canvas (Labs, no SLA, quotas change without notice), low for
  what it gives out (HTML, PNG, DESIGN.md).

### Claude Design (Anthropic Labs)

- Launched 2026-04-17, research preview
  ([Anthropic](https://www.anthropic.com/news/claude-design-anthropic-labs)). Starts from a prompt,
  images, documents, a codebase or a web capture; builds a design system from the codebase at
  onboarding ("every project after that uses your colors, typography, and components"); refined by
  inline comments and direct controls; exports to an organisation URL, a folder, Canva, PDF, PPTX or
  standalone HTML; "packages everything into a handoff bundle that you can pass to Claude Code".
  Included in Pro, Max, Team and Enterprise, using the subscription's limits.
- Reported later: `/design-sync` and `/design` in Claude Code, design systems imported from a
  GitHub repo, export to Lovable, Vercel and others
  ([claude.com](https://claude.com/blog/claude-design-stays-on-brand-for-daily-work);
  [VentureBeat](https://venturebeat.com/ai/anthropic-ships-major-claude-design-overhaul-with-design-system-imports-code-round-trips-and-a-fix-for-its-token-burning-problem/), 2026-06) (3P);
  available inside Claude conversations from September 2026 **[unverified]**. No documented MCP
  server. Whether it reads a Phlex/ruby_ui codebase as a design system is untested **[unverified]**.
- Fit: the person already pays for Claude; it is the most agent-native of the hosted tools; not
  self-hostable; its files live in Anthropic's service.

### Figma

- **MCP server** ([developers.figma.com](https://developers.figma.com/docs/figma-mcp-server/), read
  2026-12-16): a local desktop server (read-only) and a remote one, `mcp.figma.com/mcp`. Read tools
  include `get_design_context`, `get_metadata`, `get_screenshot`, `get_variable_defs`,
  `get_code_connect_map`; remote only `search_design_system`, `get_comments`, `download_assets`.
  Write tools, remote only: `use_figma` (create, edit, inspect), `create_new_file`,
  `html_to_figma` (an HTML document to layers), `generate_figma_design` (live web UI to layers),
  `create_branch` (Organization and up), `generate_diagram` (Mermaid to FigJam). Code-to-canvas
  from February 2026, `use_figma` from March 2026
  ([growthmethod](https://growthmethod.com/figma-mcp-server/) (3P)). Needs a Dev or Full seat on a
  paid plan; no read-only switch ([trustedmcp.io](https://trustedmcp.io/guides/figma-mcp-server)
  (3P)); the future price of writes is unstated.
- **Figma's own skill** for implementing a design: take `get_screenshot` first and treat it as "the
  source of truth for visual validation"
  ([implement-design](https://developers.figma.com/docs/figma-mcp-server/skill-figma-implement-design)).
  A model judges the match; there is no pixel loop.
- **Code Connect**: React, React Native, HTML (web components, Angular, Vue), SwiftUI, Compose;
  template files (`.figma.ts`) are the framework-neutral route, so a Phlex snippet is possible in
  principle (no Ruby support). Plan gating conflicts between the Help Center (Professional, one
  library) and the developer docs (Organization) **[unverified]**.
- **Variables**: the REST endpoints are Enterprise only
  ([docs](https://developers.figma.com/docs/rest-api/variables-endpoints)). Native DTCG export was
  announced at Schema 2025 and rolled out partially (composite tokens and descriptions missing,
  per the forum, Dec 2025 to Feb 2026) **[unverified as GA]**; plugins (TokensBrücke) fill the gap.
- **Figma Make**: React + TypeScript (Tailwind, Vite); ZIP download; GitHub push. No non-React
  output. **Figma Sites**: no code export (Help Center).
- **Price** (3P, autumn 2026): Professional $16 Full / $12 Dev / $3 Collab per month (annual);
  Organization $55 / $25 / $5; Enterprise $90 / $35 / $5. `.fig` is proprietary; the exit is
  per-element SVG/PNG/PDF and the REST API.
- **Practice**: OpenAI partnered with Figma for Codex (2026-02-26,
  [OpenAI](https://openai.com/index/figma-partnership)); Lost Pixel's team joined Figma and archived
  the project (2026-04-22, [GitHub](https://github.com/lost-pixel/lost-pixel)).

### Penpot

- **Open**: MPL-2.0; Kaleidos (Madrid) raised about €6.9M in July 2026, about €2M of it from Spain's
  SETT ([Spanish ministry, 2026-07-17](https://digital.gob.es/comunicacion/notas-prensa/mtdfp/2026/07/la-sett-invierte-2-millones-de-euros-en-la-herramienta-espanola-)).
- **Self-hosting** ([Docker guide](https://help.penpot.app/technical-guide/getting-started/docker/),
  2.20): compose with frontend (9001), backend (JVM), exporter, PostgreSQL, Valkey, optional
  mailcatcher; an admin console since 2.18. Official sizing 1-2 CPUs, 4 GiB; 3P guides say 8 GB.
  Podman is not mentioned; a plain compose file should run under pcm **[unverified]**. anfs already
  has `stack/postgres` and `stack/valkey` containers.
- **Features**: flex and CSS grid layout, components, variants (2.6), native design tokens (2.6,
  with Tokens Studio's help), WebGL/WASM renderer out of beta in 2.20 (2026-12-03,
  [release notes](https://penpot.app/release-notes)).
- **Tokens**: today's export is Tokens Studio's multi-set format, not DTCG 2025.10
  ([forum, 2026-05-04](https://community.penpot.app/t/token-export-is-tokens-studio-format-not-dtcg-2025-10/10544));
  DTCG 2025.10 import and an opt-in DTCG export were merged 2026-11-17 for 2.21, unreleased
  ([PR #12481](https://github.com/penpot/penpot/pull/12481)). 2.20 lets a file's tokens be read by
  the API "to feed a CI pipeline"; a token sync with GitHub is a roadmap candidate.
- **MCP** (official, in `penpot/penpot/mcp`; [help.penpot.app/mcp](https://help.penpot.app/mcp/),
  read 2026-12-16): remote at `https://<your penpot>/mcp/stream` (self-hosted works when sign-in is
  enabled), or local `npx @penpot/mcp@stable`. Tools: `execute_code` (JavaScript against the Plugin
  API: full read and write: shapes, styles, tokens, components), `high_level_overview`,
  `penpot_api_info`, `export_shape`, `import_image`. 2.20's notes say it works across files, with
  OAuth, and no longer needs an open browser tab; the help page still warns that a suspended tab
  makes MCP unavailable: the two disagree **[unverified which holds]**. Penpot calls it an
  experiment ([Smashing, 2026-01](https://www.smashingmagazine.com/2026/01/penpot-experimenting-mcp-servers-ai-powered-design-workflows/));
  "unlimited MCP calls, no AI credits" is marketing for bring-your-own-model. No built-in
  generative AI, on purpose.
- **Files**: `.penpot` v3 is a ZIP of JSON (pages, shapes, `tokens.json`) and media: open and
  readable, versioned schema, not merge-friendly
  ([format](https://help.penpot.app/technical-guide/developer/data-model/penpot-file-format/)).
  Inspect gives SVG, CSS and HTML ("a cluster of divs" per a user). Exports SVG, PNG, JPG, PDF.
  From Figma: a one-way exporter plugin, "WIP for complex files".
- **Kits**: no mature shadcn kit; community attempts are work in progress
  ([forum](https://community.penpot.app/t/shadcn-ui-penpot-version/8479)). A ruby_ui kit would be
  ours to build.
- **Maturity**: 3P comparisons (often affiliate sites) agree it lags Figma on very large files,
  plugins and real-time collaboration; no rigorous benchmark.
- **Hosted price** ([penpot.app/pricing](https://penpot.app/pricing), read 2026-12-16): Professional
  free; Unlimited $7 per editor a month, capped at $175; Enterprise $25 per member.

### Canva

- Canva Code 2.0 (2026-07) generates interactive HTML (sites, dashboards), imports HTML, adds
  real-time collaboration ([9to5Mac, 2026-07-14](https://9to5mac.com/2026/07/14/canva-code-2-0-adds-visual-editing-html-imports-and-real-time-collaboration/)).
  A remote MCP server (create, edit, export, brand kits) ([canva.dev/docs/mcp](https://canva.dev/docs/mcp/)).
  Exports PDF, PNG, MP4 and Office formats; a clean HTML export of Canva Code is **[unverified]**.
  Proprietary, not self-hostable. Fit: brand, marketing, slides, social; the daughter's tool, and
  right for anfs.io's brand work (anfs-jkim), not product UI.

### v0, Lovable, Bolt, and other generators

- **v0** (Vercel): React, Next.js, shadcn/ui, Tailwind; two-way GitHub sync; "Open in v0" from a
  shadcn registry (no `cssVars`) ([shadcn docs](https://ui.shadcn.com/docs/registry/open-in-v0)); a
  remote MCP over the v2 API, which its docs still call beta. Free 7 messages a day; Plus $30 a
  month ([v0.app/pricing](https://v0.app/pricing), read 2026-12-16).
- **Lovable**: React, Vite, TypeScript, shadcn, Supabase; GitHub sync, but cannot link an existing
  repo ([docs](https://docs.lovable.dev/integrations/github)). **Bolt.new**: JavaScript frameworks
  in a WebContainer; token-billed. Both are app builders; for Roda/Rails their code is thrown away.
- **Magic Patterns** (React, MCP), **Subframe** (deterministic React/Tailwind codegen, MCP), **UX
  Pilot** (HTML/React/Figma export, MCP; vendor), **Relume** (marketing-site wireframes),
  **Framer** (hosted sites, MCP plugin), **Uizard** (Miro's since 2024-25; no 2026 news),
  **Onlook** (Apache-2.0, edits Next.js in place; Next only). None fits a Phlex stack beyond
  pictures.
- **OpenAI**: no design tool of its own; Codex works with Figma's MCP.

### Open canvases for sketches

- **Excalidraw**: JSON files, an official MCP server (`mcp.excalidraw.com`) and community ones:
  good for flows and wireframes in git, not for product UI.
- **tldraw**: SDK 5.6 (2026-10-28), an MCP app "letting your agents draw"
  ([tldraw.dev/blog](https://tldraw.dev/blog)); its SDK needs a commercial licence in production
  **[unverified]**. Sketches, not a design system.

## 2. The handoff layer

### Design tokens

- **DTCG 2025.10**, the W3C Design Tokens Community Group's first stable version, 2025-10-28:
  three Final Reports, Format, Color and Resolver
  ([W3C](https://www.w3.org/community/design-tokens/2025/10/28/design-tokens-specification-reaches-first-stable-version/);
  [designtokens.org/tr/2025.10](https://www.designtokens.org/tr/2025.10/)). A Community Group
  report, not on the W3C Recommendation track; "stable for production" per its FAQ. `$value`,
  `$type`, aliases, groups; colour as structured objects (oklch first-class); composites
  (typography, shadow, border, transition, gradient); the **Resolver** combines sets and modifiers
  (light/dark, brand) and replaces ad-hoc themes.
- **Tools**: **Terrazzo** (formerly Cobalt UI; its author edits the Resolver spec) has
  `@terrazzo/plugin-tailwind`, a Tailwind 4 theme from DTCG, as a CLI
  ([npm](https://www.npmjs.com/package/@terrazzo/plugin-tailwind)); the most direct DTCG →
  `@theme` path. **Style Dictionary** v5 is DTCG-based; its 2025.10 support was "in progress" in
  late 2025 ([W3C list](https://lists.w3.org/Archives/Public/public-design-tokens-log/2025Nov/0006.html))
  **[verify]**; no first-party Tailwind 4 format. **Tokens Studio** defaults to DTCG since
  February 2025, but its legacy JSON is not 2025.10.
- **Conclusion**: no design tool round-trips clean, complete DTCG 2025.10 today (Figma partial,
  Penpot from 2.21, Stitch via DESIGN.md's export). Tokens are canonical in git and pushed into a
  tool, not pulled from one.

### The component kit as the contract

- **shadcn/ui**: CSS variables `--background`, `--foreground`, `--card`, `--popover`, `--primary`,
  `--secondary`, `--muted`, `--accent`, `--destructive`, `--border`, `--input`, `--ring`,
  `--chart-1..5`, `--sidebar-*`, `--radius`, in `:root` and `.dark`, mapped by
  `@theme inline` ([theming](https://ui.shadcn.com/docs/theming)). Registry and CLI 3 with an MCP
  server for any registry (2025-08); GitHub registries (2026-06); "universal" registry items can
  carry any file ([changelog](https://ui.shadcn.com/docs/changelog)). Theme editors (tweakcn) emit
  plain CSS variables. **No official shadcn Figma kit**: shadcn lists third-party ones (Obra
  Studio, free and most complete; shadcnblocks) ([ui.shadcn.com/docs/figma](https://ui.shadcn.com/docs/figma)).
- **ruby_ui** ([rubyui.com](https://rubyui.com/docs/changelog)): PhlexUI → RBUI → RubyUI 1.0
  (2025-03-31: generator-only, Phlex 2, Tailwind 4); AGENTS.md (1.2.0, 2026-04-29); 1.6.0
  (2026-08-05). 54 components named as shadcn's. Agents: `llms.txt`, `llms-full.txt`, and an MCP
  server (components, source, examples, install commands) ([llms.txt](https://www.rubyui.com/llms.txt),
  read 2026-12-16). Theming: "shadcn/ui-compatible theme tokens", oklch, `@theme inline`; its
  documented variables are a subset of shadcn's (no card, popover, chart, sidebar) **[audit before
  claiming parity]**.
- **No shadcn ↔ ruby_ui mapping exists** as a file; the shared vocabulary (names, variants, CSS
  variables) is the contract. A designer kit built on shadcn's variables, limited to ruby_ui's 54
  components, targets ruby_ui well enough.
- **anfs-ui today** (core/containers/ui): `public/app.css` defines the palette as `light-dark()`
  variables (`--surface`, `--text`, `--muted`, `--line`, `--accent`, `--accent-soft`, `--good`,
  `--warn`, `--bad`), and `assets/app.tailwind.css` maps them onto ruby_ui's names in
  `@theme inline`. The token layer exists in CSS; it is not yet a file a design tool can read.

### Component catalogues for server-rendered Ruby

- **Lookbook**: 2.3.17 (2026-11-19); ViewComponent, Phlex and partials; Rails only
  ([rubygems](https://rubygems.org/gems/lookbook/versions)). **Showcase** (Bullet Train): Rails
  only. **Storybook** `@storybook/server`: heavy, Node-centred.
- **Roda**: no preview tool. The pattern that fits: a development `/design` route in the app, one
  Phlex page per component with every variant and state from a Ruby data file. It is the catalogue
  a person and a designer browse, the agent's reference, and the screenshot target. No prior art
  found; it is the recommendation.

### Visual checks

- **Playwright** `toHaveScreenshot` (pixelmatch; baselines in git;
  [docs](https://playwright.dev/docs/test-snapshots)): the git-native, CLI, agent-runnable check.
  Pin the browser and fonts (a container) or baselines drift. anfs-xhlj already used Playwright
  from the npx cache.
- **odiff** (fast native diff), **BackstopJS** (self-hosted, HTML report). **Lost Pixel** archived
  (2026-04-22). **Argos**: MIT, self-hosting undocumented **[unverified]**. **Chromatic**,
  **Percy**: SaaS.
- **Against a mockup**: a pixel diff is noise (fonts, real data, a mockup's invented content).
  What works is a vision model comparing the two side by side (Figma's own skill does this), then
  the person's eye; a community tool pixel-diffs HTML against a Figma export at 1% tolerance
  ([dev.to](https://dev.to/mrwick/stop-trusting-looks-about-right-i-gave-my-ai-agent-a-way-to-verify-its-ui-against-figma-3ppl)),
  workable only when the mockup uses real data.

## 3. How teams work, 2025-2026

- **Surveys** (Figma's, so canvas-favourable): 2025, developers more positive than designers about
  AI's effect on quality ([figma.com/reports/ai-2025](https://figma.com/reports/ai-2025/));
  2026-06-24, designers doing development work doubled to 41%, developers doing design work rose
  to 60%, 90% say design matters at least as much as before
  ([figma.com/blog/2026-ai-report](https://www.figma.com/blog/2026-ai-report/)).
- **What breaks**:
  - Agents without the design system as context hardcode colours and sizes, pick the wrong
    primitive, and write raw HTML that passes tests ([1Password, 2026-05-19](https://1password.com/blog/agent-driven-design-system);
    [BILL, 2026-08-17](https://www.bill.com/engineering/how-we-made-our-design-system-bilingual)).
  - Sameness: generators default to stock shadcn looks (rounded cards, soft shadows, the default
    type scale) ([Creative Bloq](https://www.creativebloq.com/ai/everything-looks-the-same-now-what);
    Shin et al., "Interrogating Design Homogenization in Web Vibe Coding", arXiv 2603.13036,
    2026-03-13). This is anfs-ui's "basic" feeling: no references, no point of view.
  - Generated prototype code thrown away (every generator but Stitch's HTML is React); separate
    AI-facing docs that go stale; tokens that drift between the design tool and code.
- **What works**:
  - The design system in the repo as the agent's context: tokens as data, a catalogue, an MCP
    server or llms.txt, narrow skills that enforce tokens and escalate gaps (BILL: 45% fewer input
    tokens and correct components first time; n=1, self-judged). 1Password: measure the rewrite
    rate of agent PRs, not speed; naming components beats describing visuals.
  - Code as the source of truth, the design tool as a mirror; prototypes built against the real
    components ([uxdesign.cc](https://uxdesign.cc/building-an-ai-ready-design-system-library-code-figma-with-mcp-ec5d9e8c90d2)).
    A reported field study: 20 of 21 open-source design systems ship an MCP server; 3 use Figma
    Code Connect ([uxdesign.cc](https://uxdesign.cc/what-ai-has-changed-in-design-systems-and-what-is-still-up-to-us-d4e8e8f4ceb2)) (3P).
  - Custom tokens, references and written intent fed to the generator are the counter to
    sameness: the brief carries the point of view, not the tool.

## 4. What could not be verified

Stitch's MCP endpoint, tool names and auth (3P only), its model names and quota page; whether
Claude Design reads a non-React codebase and when it reached Claude Code; Figma's DTCG export
status and Code Connect's plan gating; Penpot 2.21's date, whether its MCP still needs an open tab,
and Penpot under Podman; Style Dictionary's 2025.10 status; Argos self-hosting; tldraw's licence.
