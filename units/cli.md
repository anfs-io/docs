---
type: unit
id: cli
objective: "Every tool's command line reads the same — the same groups, and every list in one shape"
state: idea
---

The tools grew one at a time, and their command lines show it. psm puts its main kind in a
`skills` group where every other tool has it at the top. wsm lists repositories with an option
(`list -r`) where psm has a `repo` group. Lists disagree on the first column (pcm's `NAME` and a
separate `SOURCE`, ppm's `PACKAGE` as `source/name`) and on the word for state (`STATUS`,
`STATE`, `NOTE`).

After this unit, a person or an agent who knows one tool's lists can read every tool's, and
`anfs <kind> list` (from `../items/anfs-rshe-work.md`) looks the same for every kind.

Depends on: nothing. Runs as its own job beside `../items/anfs-ps91-move.md`, once `anfs work` exists.

## Decisions

- **No aliases for the old forms.** As with pim, no backwards compatibility.
- **A list's JSON keys change with it.** CLAUDE.md says a renamed key breaks its readers; that is
  the cost, paid once, with every reader changed in the same commit series.

## Plans

1. `01-one-shape` — psm's groups, `wsm repo`, and the list convention in every tool
2. `02-ppm-status`
3. **`03-help-and-color`** (to write; asked by the person 2026-12-12, before onboarding is redone):
   cim's help (`CLI_HELP_STYLE=sections`: help in sections, coloured on a terminal; `NO_COLOR` off,
   `ANFS_COLOR=1` forces) is the model; cim is the only tool using it. Decide: sections and colour
   as every tool's default, or per tool; one colour rule for all output (help, lists, `anfs_info`/
   `anfs_warn`, prompts), and whether a `--color=auto|always|never` option joins `NO_COLOR` and
   `ANFS_COLOR`; `-h` short and `--help` long everywhere. Measure that help stays fast.
4. **`04-summary-and-next`** (to write): cim's `status` shape (each row's STATUS, a one-line summary
   of the counts, the NEXT command that takes a row on, then the one next thing overall) as a
   shared convention in cli.sh/table.sh, adopted by the tools with a `status` (vsm, ppm,
   pcm, wsm …), so every `status` reads the same and tells you what to run.
5. **`05-interactive`** (to write): `-i, --interactive` is built (setup/01: cli.sh asks for missing
   arguments, then options; exit 77 without a terminal; 64 with `-y`), but its by-hand checks were
   never done and no tool's flows were reviewed with it. Try it at a terminal across the tools,
   fix what reads badly (prompts, candidates, defaults, colour from 03). The letter stays `-i`
   (confirmed by the person, 2026-12-12).
6. **`06-ux-review`** (reviewed 2026-12-14, `../items/anfs-p295-ux-review.md`, transcripts beside it):
   what a person sees from each tool, measured; a MUST/SHOULD/MAY standard for help levels, action
   output, lists, errors and colour; the tools ranked; library vs per-tool work; decisions D1–D8
   for the person.

Order (with the person, 2026-12-12): 03, 04, 05 before onboarding is looked at again
(`units/setup.md`, plan 06).

8. `07-tool-generator` (done 2026-12-14) — `anfs tool new`, `anfs tool validate`, the anfs-tool skill.
9. `08-detail-views` (findings 2026-12-14; plan draft, not started) — `show`/`info`/one-object
   `status` through one library (`lib/anfs/detail.sh`) by `ppm show`'s rules, `--json` from the same
   calls; the generator and `anfs tool validate` hold new tools to it. Open questions in its plan.

## Decided (the person, 2026-12-14)

- **ppm is the reference tool** for what a person sees (help, lists, colour, messages), being in
  core and always installed; not cim or ventoy (stack). Not a code template: it is too large.
- **03: sectioned, coloured help is every tool's default** (`CLI_HELP_STYLE=sections` becomes
  cli.sh's default; ppm checked first). A tool does not opt in.
- **04 shrinks:** cim's `status` shape (STATUS, NEXT, the summary line) stays cim's own; it is
  lifted into the library when a second tool needs it (YAGNI). The tool skill lists it as a MAY.
- **A tool generator and a validator, in core/anfs** (the person, 2026-12-14: not the dev package,
  which brings Go and the rest of toolkit development): `anfs tool new <name> [--source S]`
  writes a conforming package (package.yml that parses, the tool on cli.sh/table.sh, config and
  `<tool>.env`, completion, `tests/<tool>.bats` with the temp HOME, README) that installs and passes
  its tests at once; core/anfs's own tests generate one and run it, so the template cannot
  go stale. `anfs tool validate <pkg>` tests the mechanical MUSTs. The skill
  (`core/skills/anfs-tool`, RFC 2119 levels: MUST, SHOULD, MAY, MUST NOT) is: generate, check,
  and the rules that need judgment; the anfs-dev space asks for it. Being core's, anyone writing a
  tool in their own source (a user source, lgat) has it.
- **06: what a person sees, reviewed** (asked 2026-12-14): tools are too verbose; bare
  invocation, `-h` and `--help` must differ; output should let a person see what the command did.

- **06's decisions** (the person, 2026-12-14): D1-D7 as recommended (bare is a short overview;
  pcm's and pmm's manuals into `help <topic>`; on success a line per thing and a summary; `-v`
  global, `ppm path -v` becomes `--all`; `ppm list` shows installed and outdated, `--all` the
  rest; colour only for states needing attention, no `--color`; child output into a log per run).
  D8 too: `next: <command>` on its own line after an error or an action when an obvious step
  follows (only that line of cim's shape; replaces the four wordings of a hint).
- **Colour and quiet, as the industry does** (the person, 2026-12-14; replaces D6's "no
  `--color`"): a tool colours only on a terminal; `NO_COLOR` (any value) and `CLICOLOR=0` turn it
  off; `CLICOLOR_FORCE=1` and `FORCE_COLOR` turn it on through a pipe; a global
  `--color=auto|always|never` beats them all. **`ANFS_COLOR` is removed** (no alias: the standard
  names replace it). Only the 16 basic ANSI colours, so the terminal's theme decides the shades.
  A global **`-q, --quiet`** silences per-item lines, summaries, `next:` and notes; errors still go
  to stderr, data (`list`, `show`, `--json`) still prints, and `-q` answers no question (`-y` does).
- **03 becomes "help, colour and output"**: 06's standard, ppm first.

Order now: records (resources/05) lands; `03-help-and-color` (ppm first); `06-ux-review` decided;
`07-tool-generator` (new and check, the skill); `05-interactive`.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-p295](../items/anfs-p295-ux-review.md) plan, ready: Review — cli/06: what a person sees
- [anfs-o1xj](../items/anfs-o1xj-the-tools-command-lines-alike-psm-groups.md) task, draft: The tools' command lines alike (psm groups, `wsm repo`, one list shape)
- [anfs-05xr](../items/anfs-05xr-anfs-tool-check-s-detail-json-and-detail.md) idea, draft: anfs tool validate's detail-json and detail-text always skip
- [anfs-a173](../items/anfs-a173-stack-ventoy-bats-3-and-4-fail-on-main.md) idea, draft: stack ventoy.bats 3 and 4 fail on main
- [anfs-kepb](../items/anfs-kepb-anfs-tool-check-over-today-s-tools.md) idea, draft: anfs tool validate over today's tools
- [anfs-o6te](../items/anfs-o6te-help-rows-one-column-too-wide.md) idea, draft: Help rows one column too wide
- [anfs-nbk1](../items/anfs-nbk1-actions-that-print-their-own-lines-under.md) idea, draft: Actions that print their own lines under --json
- [anfs-wkrn](../items/anfs-wkrn-anfs-ui-s-rpc-spec-not-run-for-cli-09.md) idea, draft: anfs-ui's rpc_spec not run for cli/09
- [anfs-eo6s](../items/anfs-eo6s-catalog-vocabulary-f-the-ui-s-catalog.md) plan, draft: Catalog vocabulary (f): the catalog as a surface: a Catalog page and anfs catalog ls|search
- [anfs-djhbn](../items/anfs-djhbn-anfs-log-s-start-line-records-a-secret.md) bug, draft: anfs.log's start line records a secret given as an option
- [anfs-uu8aj](../items/anfs-uu8aj-tsm-fails-anfs-tool-check-four.md) task, draft: tsm fails anfs tool validate: four undocumented settings, serve list wider than 80
- [anfs-0zvi6](../items/anfs-0zvi6-one-rule-for-the-active-space-in-every.md) plan, draft: One rule for the active space in every tool: --space, then ANFS_SPACE, then the directory
- [anfs-8ypbp](../items/anfs-8ypbp-units-and-env-i-tests-run-with-no-locale.md) bug, draft: Units and env -i tests run with no locale: bash 5.3 segfaults unwinding local LC_ALL=C
- [anfs-2fev4](../items/anfs-2fev4-org-names-everything-of-an-organisation.md) task, draft: An action selects as its list does: <org>/, filters on any field and metadata, negation, plan first
- [anfs-gizn](../items/anfs-gizn-one-shape.md) plan, done: One shape: the same groups, and every list alike
- [anfs-y84e](../items/anfs-y84e-ppm-status.md) plan, done: Log — cli/02-ppm-status
- [anfs-ys52](../items/anfs-ys52-help-and-color.md) plan, done: Help, colour and output
- [anfs-buwx](../items/anfs-buwx-tool-generator.md) plan, done: The tool generator, the checker and the skill
- [anfs-guka](../items/anfs-guka-detail-views.md) plan, done: Detail views
- [anfs-z56v](../items/anfs-z56v-actions-json-and-tool-kit.md) plan, done: actions speak JSON; the tool kit catches up
- [anfs-lgqc](../items/anfs-lgqc-cim-s-json-after-cli-09.md) task, done: cim's --json after cli/09
- [anfs-m0ga](../items/anfs-m0ga-cim-s-detail-views.md) task, done: cim's detail views
- [anfs-mrw5](../items/anfs-mrw5-failing-on-main-found-during-cli-09.md) bug, done: Failing on main, found during cli/09
- [anfs-o4z0](../items/anfs-o4z0-pcm-8-13-fail-on-main.md) task, done: pcm `edges.bats` 8-13 fail on main
- [anfs-xx2m](../items/anfs-xx2m-core-main-fails-at-73fe8e0-packages-anfs.md) bug, done: core main fails at 73fe8e0: packages/anfs/tests/shell-lib.bats (14 tests)
- [anfs-5if9](../items/anfs-5if9-anfs-install-says-stack-yml-is-not-a-map.md) bug, done: anfs install says 'stack.yml is not a map' when yq is not on PATH
- [anfs-zpbb](../items/anfs-zpbb-anfs-src-update-a-git-failure-doesn-t.md) bug, done: anfs src update: a git failure doesn't name its source
- [anfs-9690](../items/anfs-9690-registry-bats-test-69-completion-gives.md) bug, done: registry.bats test 69 (completion gives up after 2 s) flakes under load
- [anfs-avjd](../items/anfs-avjd-psm-install-without-y-says-only-failed.md) bug, done: psm install without -y says only failed when it cannot prompt (r-20261025-1)
- [anfs-2uq4](../items/anfs-2uq4-core-main-green-for-post-merge-stale.md) task, done: Core main green for post-merge: stale tests and what fails only under anfsd's run
- [anfs-x5mg](../items/anfs-x5mg-anfs-work-new-takes-the-shared-anfs-lock.md) bug, done: anfs work new takes the shared anfs_lock, not its own
- [anfs-atrus](../items/anfs-atrus-anfs-mask-one-way-for-every-tool-to-keep.md) plan, done: anfs_mask: one way for every tool to keep a secret out of what it prints
- [anfs-0bw53](../items/anfs-0bw53-completion-of-catalog-resources-one.md) plan, done: Completion of catalog resources: one kernel walk (anfs_complete_kind) for every tool
- [anfs-zv09d](../items/anfs-zv09d-the-updater-service-anfs-updater-made-a.md) task, done: The updater service: ~/anfs-updater made a service, run by anfs upgrade and its timer
- [anfs-r161v](../items/anfs-r161v-anfs-service-down-all-save-and-up-saved.md) task, done: anfs service down --all --save and up --saved: services and agents' sessions round an upgrade
- [anfs-363i6](../items/anfs-363i6-anfs-validate-warns-on-the-run-s-own.md) bug, done: anfs validate warns on the run's own variables (ANFS_SCOPE_RUN, ANFS_ACTOR) as unknown settings
- [anfs-glxb9](../items/anfs-glxb9-one-cd-for-every-place-anfs-names.md) plan, done: One cd for every place anfs names: wrappers generated from the declarations, the gaps filled
- [anfs-3zpg1](../items/anfs-3zpg1-the-updater-in-every-install-the-system.md) plan, done: The updater in every install: the system stack, linger, a place migrate never moves, arm64 Linux
- [anfs-0dy7o](../items/anfs-0dy7o-a-default-sort-and-columns-for-every.md) task, done: A default sort and columns for every list command: <TOOL>_<COMMAND>_SORT and _COLUMNS settings
- [anfs-05orl](../items/anfs-05orl-the-updater-as-a-homebrew-formula.md) plan, dropped: The updater as a Homebrew formula: release notifications offered, drain then install
<!-- /dsm:items -->
