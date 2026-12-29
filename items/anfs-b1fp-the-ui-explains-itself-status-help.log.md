---
plan: agents/03-ui (help)
job: ui-help
created_at: "2026-10-25T14:00:00+08:00"
---

# Log: ui-help (status help, package descriptions, packages by source)

The ui explains its statuses, every package says what it is for, and the Packages page groups packages by source. Branch `ui-help` in core, stack and anfs-dev (docs: this log), nothing pushed.

## Commits

- core: `12c71e9` ppm description (show, list --json), `f26c74a` the 13 descriptions, `1d91b11` anfs list's null status, `331efe7` the ui, `05f4364` AGENTS.md and the ui README.
- stack: `18aedc4` the 39 descriptions, `7a0dea9` AGENTS.md.
- anfs-dev: `d09fb64` the 1 description, `832d41a` the pre-commit check of `description:`.

## What the person will see

**Every kind's page (Sources, Stacks, Packages, Containers, Images, Machines, Spaces, Repositories, Skills) and Activity.** The Status header has a small `?` in a circle beside its label. Clicking it (or Tab to it and Enter) opens a popover titled "Images: Status" with each status as its coloured badge and one line of what it means and what to do, e.g. `stale`: "Built, but what it was built from changed since: its image.yml, answer file, steps or files/, its ISO, the image it builds on (rebuilt), or which source defines it. Build makes it again. A plain name has no definition left: pmm image prune." It opens under the `?` (kept inside the window), closes on a click outside or Esc, and is light and dark with the page's colours. On a phone (headers hidden) the same `?` is under the Sort select.

**Spaces' Note column** has its own `?`: `N missing`, `N wrong`, `N in the way`, `N leftover(s)`, `coordinator outdated`, `no id`, `invalid id`, `duplicate id (also <space>)` and "anything else" (an invalid space.yml's first error), each with what to run.

**Packages.** One row per source, in the sources' order: a chevron, the source's name, "39 packages", and its tally in colour ("12 installed  1 outdated  26 available"). Every group starts closed; clicking a row opens it (the chevron turns down) to its packages; the open ones are remembered by the browser across updates and visits. The search box still filters: `source:stack`, `status:outdated` and the new `category:pde` open the groups with matches and hide the rest, and the count says "3 of 53"; clearing it brings the groups back as they were. A Categories column shows each package's `categories:` as small rounded tags. A package's name with a description is dotted-underlined; hovering or focusing it shows the description in a tooltip at once (no JS: the browser's title). Sorting by a column sorts inside each group.

**Terminal.** `ppm show <pkg>` prints the description on the line under `package: <repo>/<pkg>`. `ppm list` is unchanged; `ppm list --json` adds `description` and `categories`.

## What was built

1. **Status help, one place per kind.** `Kind#statuses` in `lib/anfs/kinds.rb` holds every status the kind's list can show, by tone (good, warn, bad, mute), each with its meaning. `Anfs.tone` is derived from them (the old `TONES` list is gone), so a badge's colour and its help cannot disagree; Activity's are `Anfs::Jobs::STATUSES`, beside where jobs.rb sets a status (`RUNNING`, `FINISHED`, `FAILED`). `Kind#help` holds another column's (Spaces' Note).
    - The tools compute the values, so the meanings were taken from their code (a read of each list's status: `repo.sh`, `stacks.sh`, ppm's `packages.sh`, pcm's and pmm's `sources.sh`, `registry.sh`, `machine.sh`, wsm, psm).
    - Specs: every status core AGENTS.md's keys table lists for a kind's command (and a clone's state for Sources and Repositories) has a meaning, and so does each kind's name for null; a word has one tone everywhere; every status a job can get has a meaning.
    - `Views::Help` is a `popover` div outside the table (so the phone's `?` and the header's open the same one); `Views::Sortable#sort_header(label, help:)` writes the `?`. `public/controllers/help_controller.js` places it with `public/place.js` (pure, tested under node).
2. **`description:` in package.yml.** A key ppm owns (`PPM_CORE_KEYS`), documented in core AGENTS.md (package.yml's keys, ppm list's JSON keys) and stack's. `ppm list --json` reads every package's description and categories in one yq call (`_list_about`), not one per row. anfs-dev's pre-commit refuses a description that is not one line of text (a list, a number, a block). 53 written: core 13, stack 39, anfs-dev 1; none in the person's user repo.
3. **Packages by source.** `Kind#grouped`, `#tags` (`categories` => `category`), `#tip` (`description`). `Views::Panel#groups` writes a `<tbody>` per source with the `accordion` controller; `filter` knows groups; `sort` sorts each tbody and keeps its header row (`data-sort-fixed`) first; `tip` moves the title into one tooltip element on the body (a table's scroll box would clip a CSS one).

## ruby_ui

ruby_ui 1.6.0's Accordion (read from the gem) is `Accordion`, `AccordionItem` (`data-controller="ruby-ui--accordion"`, open and rotate-icon values), `AccordionTrigger` (a button, `click->…#toggle`), `AccordionContent` (target `content`, `data-state`, hidden), `AccordionIcon` (a chevron SVG) and a Stimulus controller. It can't be used as is: every component carries Tailwind classes and its `Base` requires `tailwind_merge`; the controller imports `motion` (an npm package) and `@hotwired/stimulus` by bare name (an importmap); and its content is one `div`, which can't hold table rows. So no gem was added. The ui takes its pattern into its own code: the item is a source's `<tbody>` with an open value, the trigger is the group's header-row button (with `aria-expanded`), the content is the rows (hidden by CSS on `data-state="closed"`), and the icon is ruby_ui's chevron path, turned by CSS. Not taken: the height animation (rows have no height to animate) and the rotate-icon value. Kept as one table so sorting, the filter, the phone card layout and the event stream's re-render work as on every other page.

## Also fixed

- `anfs list --json` gave the string `"-"` for a stack not installed, where AGENTS.md says null (the ui read it as a status named `-`): it is null now (`stacks.bats`).
- AGENTS.md's `wsm list` row now names the `invalid` status and the note's `wrong`, `in the way` and `coordinator outdated`, which the code gives and the doc did not.

## Tests

Run as `anfs work run ui-help <repo> -- <iso> <cmd> </dev/null`, `<iso>` being `env -i` with HOME, every `XDG_*` and TMPDIR under the job's TMPDIR, gems in `$TMPDIR/bundle` (`BUNDLE_PATH`), PATH only a no-op `mise` stub, mise's ruby and node, system dirs, and (for bats) links to bash, bats and yq alone. No podman, no ui container, no bus.

- ui `bundle exec rspec`: **127 examples, 0 failures, 6 pending** (114 before; 13 new; the 6 pending are the nats-server ones, none on the PATH), node 16/16 (11 before; 5 for `place.js`) inside it. `bundle exec rubocop`: 40 files, no offenses.
- A jsdom run of the real controllers on the rendered Packages page (not committed: a check, jsdom in the job's TMPDIR): groups closed at first; a click opens one and stores it; `category:pde` opens the matching group and hides the other ("1 of 3"); clearing restores; a descending sort reorders within each group, headers first; a replaced panel keeps the open group; the tip removes the title and shows and hides the tooltip.
- ppm: `list.bats` (3 new), `categories.bats`, `manifest.bats`, `callbacks.bats` pass. anfs: `stacks.bats` 26/26. anfs-dev: `packages/dev/tests` 51/51 (1 new). Stack has no suite that checks manifests: all 53 package.yml pass the hook's check and are under 80 characters.
- core's full `packages/anfs/tests/all`, once: `905 passed, 0 failed, 64 files (pmm and pcm off), 8 at a time, 85s` (slow tests left out, as by default).

## By hand, after merge

1. `anfs src update core stack anfs-dev`: brings ppm's `description`/`categories` in `ppm list --json` (the ui's container reads the host's ppm through the toolkit API) and the descriptions.
2. `pcm down ui && pcm up ui`: `lib/` and `public/` changed (views alone would reload).
3. Hard-reload the browser once so the new `app.js` and controllers load.

## Decisions needed

- The meanings are the ui's reading of the tools' statuses, held by a spec to core AGENTS.md's keys table, not taken from the tools. If the tools should own them (say, each list's `--json` saying what its statuses mean), that is a change to every list tool; not done here.
- Descriptions to check: `stack/herdr`, `stack/hermes`, `stack/omlx`, `stack/antigravity` were written from little more than their brew or cask names; `stack/solana`'s install hooks are `x`-prefixed (off), so it says the CLI and Anchor installs are off.
- `wsm list` counts neither a link whose source is missing nor an invalid `links:` entry, so such a space reads `ok`: found while reading wsm, not changed.
- Groups start closed (the plan's "first shows one row per source"); the browser remembers which the person opened.

## Open questions

- None.
