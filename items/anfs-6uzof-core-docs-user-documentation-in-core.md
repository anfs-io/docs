---
type: item
id: anfs-6uzof
title: "core/docs: consumers' docs in core, always current; architecture, concepts, guides, reference"
kind: plan
state: ready
unit: docs-cleanup
created: 2026-12-18
repos: [core, stack]
generated: {by: claude-code, at: "2026-12-18T11:45:48+08:00"}
---

# core/docs: consumers' docs in core, always current; architecture, concepts, guides, reference

## Spec

The person, 2026-12-18: start anfs's user documentation in core's `docs/`.

- **core `docs/`** is for **consumers**, who use the toolkit (the person's correction, same day).
  It is always current. It answers "how does this work, what am I looking at, and
  how do I get it working?" for a person browsing GitHub. No history, no rationale of the past,
  no "we tried X", no item ids in the prose (a "Further reading" link to an item only where it
  truly helps; prefer none). Markdown with Mermaid. Categorized; core's README holds a table of
  contents into it.
- **anfs-dev/docs** (this source) is for **developers**, who build or extend anfs: conventions and
  standards (how to write a tool, a Roda app, a ui plugin), internals, and how it got here: plans,
  findings, decisions and why, the work in progress.
- **Tool reference stays in each package's README** (core's and stack's packages, containers,
  images); `docs/` links to them and never copies them.
- **Guides are consumers' use cases** ("I want a home lab", "I want chorus for my project"), not
  tool tours and never how to build. Architecture goes only as deep as a consumer needs.
- A change that alters how something works updates `docs/` in the same commit, or says why not
  (core's and stack's AGENTS.md say so; this source's README says the mirror).

Acceptance:
- When a person opens core on GitHub, the README's Documentation table leads to every page, and
  every relative link and Mermaid diagram renders.
- Every page states what the code does today; a page with something not built says so plainly.

## Plan

Layout (only real pages are in `docs/`; what is still to write is listed here, never as stubs):

```
docs/README.md                       the index, by category
docs/architecture/                   how the pieces fit; one Mermaid diagram a page at least
docs/concepts/                       the ideas the tools share
docs/guides/                         use cases
docs/reference/README.md             an index of every tool's README across core and stack
```

Written now (core@9ba80bb, core@518534e):

| Page | What |
|---|---|
| `docs/README.md` | the index |
| `docs/architecture/overview.md` | sources, kinds and tools, stacks, spaces, the event log and the bus, the toolkit API, agents, XDG |
| `docs/architecture/signals-events-work.md` | telemetry -> the bus -> dsm items; alerting as it is (none yet); who is the sensor. From anfs-37q5x's research, section 6 |
| `docs/concepts/sources-and-the-catalog.md` | the source lists, the lookup rule, layering, your repo, stacks (anfs-vkaq's vocabulary) |
| `docs/guides/home-lab.md` | `cim-lab`, a cim site, real metal or a pmm lab, the layers, pcm services |
| `docs/guides/chorus.md` | install, the docs repo in a space, `chorus project add`, items, the brief and the guard, the ui |
| `docs/reference/README.md` | every README in core and stack, the specs |

Still to write:

- [ ] T001 `docs/guides/new-machine.md`: a new machine from nothing to yours (install.sh,
  `anfs onboard`, your repo, `install.sh --repo` on the next one). The README's Quick Start and
  "A New Machine From Your Own Repo" are the material; move the long parts out of the README then.
- [ ] T002 `docs/guides/source-for-an-organization.md`: ship an organization's stack as one
  source (packages, containers, skills, spaces, stacks; layering over stack).
- [ ] T003 `docs/guides/services.md`: run services with pcm (the shared postgres and valkey,
  binding, ingress, upgrades).
- [ ] T004 `docs/guides/images-and-machines.md`: an image of your own (`from:`, provision steps,
  test), machines from it, a pmm.yml project, export, push and pull.
- [ ] T005 `docs/guides/agents.md`: agents working for you: core's `bus` and `ui` stacks,
  space roles, dispatch rules, approvals and `anfs inbox`, `anfs report`.
- [ ] T006 `docs/architecture/the-bus.md`: hosts, hub and leaves, the stream, the recorder,
  publishing from another layer (from core/nats's and core/anfsd's READMEs and AGENTS.md).
- [ ] T007 `docs/architecture/dashboard.md`: anfs-ui, the toolkit API, plugins.
- [ ] T008 `docs/concepts/`: spaces; records and claims ("who asked"); where files go (XDG) and
  settings (`<tool>.env`); events.
- [ ] T009 a README for core/pmm (today the reference is `pmm help` and core's AGENTS.md) and for
  core/psm (its AGENTS.md); then link them from the reference index.
- [ ] T010 the README's opening, once docs-cleanup's last plan states what anfs is (the unit's
  decision 2): the README then points at `docs/architecture/overview.md` for the rest.

Written for developers instead, here: `standards/roda-apps.md`, the Roda conventions (REST per
resource, hash_branches, symbol/class matchers, path, Phlex partials, typecast_params, all_verbs
and forms, route_csrf, type_routing/json, error handling, telemetry, auth), checked against Roda
3.111's docs. Proposed: a `standards/` directory here for developers' conventions (this page, the
tool standard now in core's AGENTS.md and the `anfs-tool` skill), when the person agrees; until
then `notes/`.

Related, not this item: anfs-n5llj (dsm's ui plugin's routes to the Roda conventions page);
anfs-772j and anfs-vg36 (the shared Roda base, the tenant console: they follow the same page);
the tutorial unit (one story through the toolkit: its home may be `docs/` when it is written);
anfs-3fgrt (a cim site's own README, generated: a different document).

## Log

### 2026-12-19

- core@457ce44: each guide opens with the reader's situation, what they will have and what they
  need, then the tools in plain words (the person, reading the Resource hub); the `chorus.md` guide
  (now `dsm.md`) rewritten for docs stores through spaces, next, search and the register;
  architecture and concepts openings in plain words; the voice recorded in core AGENTS.md's
  Documentation section.

### 2026-12-18

- Searched for earlier work: no item asks for core/docs (none filed 2026-12-15 to 12-18 found by
  title or body). Related and referenced above: docs-cleanup (this unit), tutorial, anfs-37q5x
  (its research's section 6 is the signals page), anfs-vkaq (the catalog's diagram and words),
  anfs-wcj6 (`CHORUS.md`, deleted 2026-12-24), anfs-3fgrt. The website's
  architecture pages (anfs-admin/website) are the public pitch: linked from `docs/README.md`, not
  copied. None is fulfilled by this work.
- core@9ba80bb: `docs/` with the eight pages above, the README's Documentation table (and pmm,
  nats and anfsd in its tables), AGENTS.md's "Documentation" section; `.gitignore` ignored
  `docs/` (ff8c4d0), taken out.
- stack@4b351b0: AGENTS.md's "Documentation" pointer.
- The person's correction: core/docs is for consumers, developers' material is here.
  core@518534e: the Roda page out of core (to `standards/roda-apps.md` here), AGENTS.md's split as
  consumers and developers, a developer-level line out of the overview; stack@68f2cb2 the same
  wording; this source's README says the mirror.
- Found while writing: core AGENTS.md says a running qemu machine is snapshotted running (pmm
  0.18), but since 0.18.1 that path is off unless `PMM_SNAPSHOT_LIVE=1` (snapshot.sh); the
  home-lab guide says what the code does. pmm and psm have no README.
