---
type: item
id: anfs-01amm
title: "Space sections: wsm new calls each tool's contributor for its section of space.yml (-i asks)"
kind: task
state: draft
name: rudder
created_at: "2026-12-23T07:45:14+08:00"
generated: {by: claude-code, at: "2026-12-23T07:45:14+08:00"}
---

# Space sections: wsm new calls each tool's contributor for its section of space.yml (-i asks)

Proposed by Claude and agreed by the person (2026-12-22/23, in conversation; the person said yes
to points 2 to 6, and on 2026-12-23: "have it written up and built"):
1. A contract, "space sections": a tool that owns a section of space.yml registers a contributor
   (dsm: stores:; psm or wsm's skill side: skills:; wsm: mcp: (agent-neutral, handed to each
   harness's adapter); agm: agents: (hooks, coordinator); cxm: context:).
2. `wsm new <space>` creates the space (space.yml in the source, linked in), then calls each
   registered contributor in turn.
3. Each contributor asks its own questions under `-i` (dsm: its own document store or the parent's;
   psm: which skills, offering its search; ...) and returns its section.
4. Without `-i`, each uses its defaults, from the cascade (machine defaults, organisation,
   ancestors; lib/anfs/layers.sh, anfs-5pzvj), so `wsm new marketing` just works with no questions.
5. wsm merges the sections, validates against the schema, writes the file once, and prints what
   it wrote and from which tool (silently by default, -v narrates: the quiet convention).
6. The same contributors drive the ui's wizard (anfs-5993) and config forms (anfs-18cb) over RPC:
   CLI first, ui on top.
The context file: decided since (anfs-rcld0): CONTEXT.md written by cxm beside space.yml;
`wsm new -i` may ask what the space is about as cxm's contributor's question.
The kernel defines the contract; wsm never names the tools (layering rule). Related: anfs-x11ls
(the kinds register: contributors declared the same way, in package.yml's meta), anfs-1msga
(agents: hooks), anfs-xt1ee (scoping).

## Log

- Built (claude-code, 2026-12-23), merged to kernel main (ff), not pushed: kernel 55956df, 55a9c54.
  - The contract, `distro/lib/anfs/sections.sh`: declared in package.yml `meta: {sections: {<key>:
    <tool>}}` (beside `meta: kinds`, anfs-x11ls), cached from `ppm list --meta sections` in
    `$ANFS_STATE_HOME/sections/declared`, rebuilt when ppm's tracker or a source's package.yml is
    newer; the tool must be a `.local/bin/<tool>` its package links. A contributor sources it, calls
    `anfs_section_declare <key>` and defines `section_<key>_default|questions|value`; it gets
    `<tool> section <key> [--space ID] [--defaults JSON] [--answers JSON] [--questions] [-i]`
    (`--grant read --result records`; JSON out: `{key, tool, questions, default}` or `{key, value}`).
    Questions: `{id, prompt, type input|confirm|select|multi, default, help, choices, when}`.
  - wsm: `wsm new` loads the declarations (a key declared twice, or one of wsm's own `id
    repositories sections`, refused), takes each default from the cascade (`sections:` in
    machine.yml, organization.yml, each ancestor's space.yml, root first; layers.sh), calls each
    contributor in key order (`-i` passed through: each asks at the terminal), refuses an answer
    for another key or a failing tool, merges, validates the whole file against the schema
    (`_schema_check`) and writes once. Silent but for `next:`; `-v`: `created ...`, then `wrote
    <key>: by <tool> (asked | answered | the default of <layer> | <tool>'s default)` or `left`.
    `wsm sections SPACE` (read, KEY TOOL FROM DEFAULT QUESTIONS; `--json` each section's questions)
    and `wsm new SPACE --answers '{<key>: {<id>: <answer>}}'` (the write) are the ui wizard's
    (anfs-5993), not built. Schema: `sections:` (x-wsm-check: sections). columns.yml: QUESTIONS.
  - Contributors: dsm `stores:` (own or the parent's, then the repository's name), psm `skills:`
    (a multi over the sources' skills), wsm `mcp:` (a multi over the servers the installed spaces
    declare and the default's), agm `agents:` (a multi over agm ls's valid agents, each by its
    role; a default's entries that are no definition's, `hooks:`, kept). Each defaults to null:
    without `-i`, `wsm new marketing` writes no section unless a `sections:` map says so.
  - cxm registers the same way (left to the cxm agent): `meta: {sections: {context: cxm}}` in
    packages/cxm/package.yml; in cxm, `source "$ANFS_LIB_DIR/sections.sh"`, `anfs_section_declare
    context` before `cli_standard`, and `section_context_default` (null, or cxm new's defaults),
    `section_context_questions` (e.g. what the space is about, the schedule), `section_context_value`
    (the `context:` map). A fixture-tested example: dsm's 20 lines.
  - Docs: kernel docs/concepts/space-sections.md (linked from docs/README.md), AGENTS.md (wsm new's
    sections), wsm README, the anfs-tool skill (a tool owning a space.yml section MUST provide a
    contributor).
  - Tests (temp HOME under the scratchpad, PCM_* unset, ANFS_TEST_UNSET=CLAUDE, named files,
    timeout, </dev/null; -i through ANFS_TEST_TERMINAL=1 with the answers piped, as gum.bats):
    anfs/tests/sections.bats 12 ok, wsm/tests/sections.bats 12 ok (fixture contributors; the four
    kernel contributors from the checkout, `wsm new -i acme/marketing2`); wsm's whole suite 235/237
    (listen-idle's CPU and listen's --max, timing under load; both ok on a re-run), manage,
    validate, roles, mcp, listen, agm.bats, psm skills.bats ok; registry.bats __schema ok; its
    columns and summaries tests fail on main too (dsm counts, agm guard show, tsm), not this.
  - `anfs tool check`: wsm, psm, agm ok but help-time warns under load (wsm's description warn as
    before); dsm's fails are main's (its -h 44/40 lines, one more: `section`).
  - On this machine `anfs_sections_load` finds agents/agm, mcp/wsm, skills/psm, stores/dsm. Not
    run: `wsm new` against the real tree (the person's).
