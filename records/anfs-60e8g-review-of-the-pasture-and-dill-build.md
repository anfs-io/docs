---
type: item
id: anfs-60e8g
title: "Review of the pasture and dill build plans: what to change before the unattended build"
kind: task
state: dropped
unit_id: 1y234rcrkc
name: padlock
created_at: "2026-12-28T18:38:50+08:00"
closed_at: "2026-12-29T15:42:08+08:00"
generated: {by: claude-code, at: "2026-12-28T18:38:41+08:00"}
---

# Review of the pasture and dill build plans: what to change before the unattended build

A critical review of the plans for the long unattended build: [pasture
(anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md) and its nine follow-ups,
optic (anfs-akuyt), [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md), elk
(anfs-m8uj0) and the ui bugs (anfs-54g1f, anfs-7hf2x, anfs-zdd5z, anfs-0326r), against the
proposed order (1a pasture's follow-ups 1-6 then optic; 1b the ui on anfs-model's records with
54g1f and 7hf2x; 2 dill's phase 1 rest; 3 the debts and the ratchet; 4 phase 2a on its branch).
Read-only; every claim checked against kernel main 96a2c208, sdk f651288 and the document store at
6b40b2d. Paths are under `~/.local/share/anfs/sources/anfs/kernel/` unless named.

## Spec

The findings, most severe first. Each says what is wrong, the evidence and a Rec that "yes"
takes. The person's decisions stand except where the code shows they cannot work as written,
which is said plainly.

### Blocks the build as written

1. optic cannot be built as written: dsm calling wim is a dependency cycle. wim depends on dsm
   (`packages/wim/package.yml` depends: core, dsm); dsm calls no wim command today (`rg '\bwim\b'
   packages/dsm/home` finds comments only). optic's spec ("every dsm command that answers about
   items gets them from wim's commands") makes dsm call wim, which `tests/calls.sh` refuses unless
   dsm declares wim in `depends:` (calls.sh:25-28), and declaring it is the loop `dsm -> wim -> dsm`
   that `ppm validate` fails (AGENTS.md:142-143, `distro/lib/ppm/validate.sh:32-37`, `:260`). The
   same call sits under sagebrush (the units' decisions, `format/docs.sh:381-391`, and the
   glossary's items by state, `format/glossary.sh:200-211`, are wim's fields), resin's empty
   allow-list, and pasture section 6's "composed by `dsm validate`" (not built: `bin/dsm:626-639`
   says the fields' meaning is wim validate's, and never calls it). pasture Q11 put the dsm split off
   "to the first item that needs it": optic is that item. Two ways: (a) split the store engine
   into its own package now (wim depends on it; dsm's commands depend on wim); (b) dsm reaches a
   kind's tool by its declaration, as core's git hook runner reaches a package's checks
   (`distro/lib/anfs/git.sh:681-708`, `ppm list --meta`; the kinds register already holds each
   kind's tool, `ANFS_KIND_TOOL`, `distro/lib/anfs/kinds.sh:65`), declared in wim's `meta:` so the
   graph still says the truth, never a bare `"$tool"` call calls.sh cannot see (calls.sh:33).
   Rec: (b), decided and written into optic before 1a reaches it; optic does not start until then.

2. walnut runs out of aliases in about ten days, then every `wim create` fails. dsm's engine
   allocates aliases from core's list (`format/records.sh:304-326`, `distro/lib/anfs/words`: 1,174
   lines). Under "never reused" every word any item ever held is taken: 734 distinct words are held
   by the store's 1,031 items today, so 434 are left; 331 items were filed since 2026-12-21, about
   41 a day. When none is free, `_rec_new_alias` fails ("no free alias", records.sh:326) and so
   does `dsm record create` under `wim create`. The person's rule can stand; the namespace has to
   grow with it. Rec: walnut's spec adds a namespace that cannot run out (once the list is spent,
   two words, `quiet-otter`, then three), chosen and tested in walnut, before it lands.

3. pendant's spec would invalidate half the store's ids and break references across stores.
   (i) It names today's scheme as "five of base 36"; the real one grows with the store: 4
   characters, 5 past 500 items, 6 past 1,500 (`format/format.sh:19`), accepted as 4-8
   (`format.sh:21-22`), and 519 of the 1,031 items have 4-character ids. (ii) The other schemes
   ("sequential integers, UUID or ULID", pasture's Decided) carry no store prefix, but the prefix is
   how a bare id is routed to its store: FORMAT 2.11 (`packages/dsm/FORMAT.md:602`), `format/refs.sh:6-12`,
   wim's `graph.sh:6`, `:383`, the ui's `store_of_id` (`packages/wim/ui/lib/paths.rb:47`,
   `packages/dsm/ui/lib/docs.rb:48`) and the `Dsm-Item:` trailer match (`bin/dsm:612`). (iii)
   Sequential integers collide across clones (this Mac, Node 2, the second Mac, every job's
   worktree): two creates get the same number with different slugs, so git merges them without a
   conflict; only a central allocator (dsmd, an idea, pasture Q12) prevents it. Rec: every scheme
   keeps the store's prefix and only the part after the dash is configurable (today's growing hash
   the default, ULID and UUID the others); the accepted pattern is kept apart from the allocated
   one so every existing id stays valid; sequential integers wait for an allocator.

4. 1b is neither independent of 1a nor ready. (i) "The ui on anfs-model's records" has no item.
   The ui does not use anfs-model at all (no `require "anfs/model"` in `containers/ui` or any
   plugin; `containers/ui/Gemfile` has no activemodel; `sdk/model/anfs-model.gemspec` depends on
   activemodel >= 7.1), so it is a new gem in the ui, which the Gemfile's rule says is reviewed,
   and an `anfs ui restart`, which installs it (`containers/ui/README.md:124`): both the person's.
   (ii) It waits on piglet (anfs-j46zc: anfs-model has no models for questions or documents, the two
   records the ui shows most) and flicker (anfs-ts6zw, the SDK rebuilt after the REST grammar,
   blocked by anfs-gptfs, anfs-g2buy, anfs-1e99h, anfs-l0jgc). (iii) 1a changes what anfs-model is
   generated from: hearth puts Quire's schema under `wim.item.show`'s result (the schema is
   exported from `rpc.discover`, `sdk/README.md`), pendant adds the pattern to `dsm store show
   --json`. (iv) pendant edits the same ui files 1b does (`wim_ui.rb:15`, `dsm_ui.rb:14`,
   `paths.rb:47`, `docs.rb:48`, `containers/ui/views/events.rb:502`). (v) beige-ui-panes (zdd5z,
   0326r) is changing the ui-kit and its vendored copy now. Rec: 1b is 7hf2x and 54g1f only, started
   after beige-ui-panes merges and before pendant's ui edits; the move onto anfs-model becomes an
   item of its own, after flicker and piglet, and 54g1f's `path(record)` waits for it (or is built
   over today's hashes with `model_name` faked, said in 54g1f).

5. No ui step can be proven by an unattended agent here. The ui's Minitest runs in the dev image
   (podman: `containers/ui/bin/plugin-test:27-30`, README:262-268), which the briefs forbid; the
   host route (`--host`) needs the ui's test gems, and the native bundle
   (`~/.local/share/anfs/tools/anfs-ui/bundle`) holds none of minitest, rack-test or rubocop: the
   Gemfile's `:development, :test` group (`Gemfile:42-47`) was never installed for the service.
   That is why the ui's tests "can't run on this Mac"; cowbell's log already reads "their Minitest
   not run (no podman, no host bundle)". The headless check and the ui's timings on a branch need a
   job's ui, which in a sandbox loads no plugins (`packages/ui/README.md:52-57`) until tailor
   (anfs-f0rz0); and restarting the live ui is forbidden. Rec: before 1b, one item: the anfs/ui
   package installs the test group into a bundle of its own (`anfs ui test <plugin dir>`, the
   person's go as it installs gems), and the briefs run a job's ui in the foreground outside the
   sandbox (`ANFS_UI_APP`, `ANFS_UI_PLUGINS` at the worktree's plugins, `ANFS_UI_STATE_HOME` in the
   job's scratch, its own port) for the headless checks and the timings.

### Contradictions between decisions

6. Quire claims records whose only tool may not read it. pasture section 1 and Q1 put the
   questions, references and attachments in Quire, hearth makes FORMAT 2.10 (the questions) its
   encoding, and Q4 a runs a document type's rules in the tool that reads quire; but the questions
   are dsm's kind (`packages/dsm/package.yml` kinds: questions; `dsm ask|answer|wait`), references
   and attachments dsm's code (`format/refs.sh`, `dsm doc create --attach`), and dsm never depends
   on quire (Q3). Rec: hearth's Quire covers items (FORMAT 2.3-2.5) only; the questions, references
   and attachments join it in a later round, once finding 1 settles how dsm reaches a type's tool.

7. hearth has no lawful way for wim to read quire's data, and it lets the ui read it directly. quire
   holds data and no library or command (Q4 a), but a package loads no library but its own and
   core's (AGENTS.md:137-139), and calls.sh fails on another package's library directory
   (`.local/lib/<name>`, calls.sh:29). hearth also says "the sdk and the ui read the same JSON
   Schema", against Q14 (the ui's values from wim's commands) and Q10 (a client calls only a tool).
   Rec: quire ships one read command (its schema and standard types as JSON; a command is not a
   library, so Q4 a holds), wim and the sdk's export read it through that, the ui only through
   wim's command; hearth's spec says the package's place (`packages/quire` in kernel, layer
   `agents`).

8. The follow-ups' order makes egret build what walnut deletes. Today's alias rule is a static
   `unless: {state: [done, dropped]}` in wim's `package.yml`, applied by dsm's engine as SQL
   (`format/records.sh:59-72`); a store's own closed states (bluebell, egret) cannot reach it,
   because the engine never reads `quire.yml` (Q6 a). egret's spec includes "the alias rule
   (aliases never reused, so closing no longer releases one)", which is walnut's, and the spike made
   the engine's rule category-aware (0e57b93e's `records.sh` hunk). Rec: walnut (with finding 2)
   lands right after hearth, so the engine's alias rule loses `unless:` before any custom state
   exists; bluebell and egret are one job (bluebell's check, every state in a category, is egret's
   data).

9. The category `active` and the progress `active` are one word for two things. The consumers'
   glossary now has category open, active, done, dropped (`docs/concepts/glossary.md:234-237`,
   96a2c208); progress active is read from git and never written (FORMAT.md 7, `:889-894`), and the
   board's Active column is that (`packages/wim/ui/lib/wim_ui.rb:24-28`). Today's states put none
   in active (the spike's `workflows/standard.yml`: draft and ready are open), but a store's
   `doing` would be: is an item Active by its state, by git, or both? Rec: egret's spec states the
   rule (an item is active when its state's category is active or git says so; merged stays git's
   alone), and the clash of the word goes to the domain-modeling session.

10. egret's base is stale and wider than Q7. The spike (kernel 0e57b93e) is 70 commits behind main,
    keeps the workflow in a `store.yml` inside `items/` (Q6 a says `quire.yml`), teaches dsm's lint to skip it
    (its `format.sh` hunk: the engine learning a sub-store's file), adds transition guards (`by:
    person`, packaged guards) and move hooks (`lib/wim/hooks/`, executables run on a move), and 61
    lines of `write.sh`, which zinc removes. Guards and hooks are not in Q7. Rec: egret is written
    fresh on main, taking from the spike only the states, categories, transitions and their checks;
    guards and hooks are left out (an item of their own if wanted).

11. The ratchet lands last, when nothing is left for it to hold. resin is after sagebrush and "lands
    after it with none" (anfs-tzel4), so no guard holds Q10 (debts never copied) through steps 1-3,
    when most of the store side changes. Q16 reads "the known debts listed with their item", as
    `tests/ownership.sh` does. Rec: resin lands first in 1a, its allow-list today's debts each with
    the item that removes it (optic, sagebrush, pendant); sagebrush empties it.

### Too big, too vague, or in the wrong place

12. Eight of the nine follow-ups have no Plan, named tests or done-when (only hearth has a Plan),
    and sagebrush repeats optic: both list `_fmt_load`'s second parse, the alias rule, "active" and
    `format/notice.sh:91`; sagebrush's family content is "as far as no family tool is needed", which
    an agent cannot decide alone. Rec: each job's agent writes its item's Plan (steps, the bats
    files, done-when) and logs it before code; sagebrush is split into (a) the feature catalog
    parsed once (`format.sh:539-572`, wim's `items.sh:161`), (b) the units' decisions and the
    glossary's items through wim (after finding 1), (c) whatever optic left, each its own job.

13. turnip waits on all of 1a, though the ui needs one piece of it. turnip is after walnut, so dill's
    phase 1 waits for bluebell, egret, zinc, pendant and walnut; the ui needs wim to give its
    states and priorities (hearth's data through a wim command) and the id pattern (pendant).
    pendant's other schemes and bluebell's "perhaps an item kind of its own" serve neither aim
    (Quire settled, then the ui at Backlog.md's quality). Rec: turnip after hearth, its id-pattern
    line after pendant; bluebell's own item kind is left out until a store asks.

14. elk Q8's "shared with `rsm activity show`" is a cycle one way round. rsm depends on wim
    (`packages/rsm/package.yml`; rsm calls `wim list`, `facts.sh:405`); wim calling rsm would loop.
    Rec: `wim stats` owns the window's counting, and `rsm activity show` reads it from `wim stats
    --json`.

15. 7hf2x serves images "through dsm's commands", and no dsm command gives a file's bytes; the ui
    reads only JSON over RPC. Rec: 7hf2x adds a read of an attachment's file, its type from the
    extension, size-capped and base64 in `--json`, tested in bats first, then the route; its ui test
    uses a fixture image of its own, not elk's.

### Migration, undo and the live store

16. Every merge to kernel main is live at once (the tools are links, wim's bin:26-27; brief rules,
    "Linked packages"), so a bad zinc, pendant or walnut breaks the person's own session hooks and
    the build agent's own `wim log create`, and no item says how its step is undone. The data
    changes are small (walnut's three renames are done; bluebell adds `quire.yml`; pendant may add a
    key to `store.yml`), but zinc changes every write: the engine places a new key "before
    generated:" (`bin/dsm:287`) where wim's `WM_KEY_ORDER` (`write.sh:16`) places it elsewhere,
    and quotes with its own writer. Rec: each 1a item says its undo (`git revert` of its merge on
    kernel main, and a revert of any store commit it made), and each merge is followed by a smoke on
    a scratch clone of the document store (`wim create`, `update`, `log create`, `wim validate`, `dsm
    validate`, the front matter of twenty items diffed before and after) before the next job starts.

17. The timings plan misses the slow reads, the write path and its own tooling. Measured here today
    (one run each, live store): `wim validate` 8.5 s, `dsm validate` 4.7 s, `wim graph show --json`
    1.5 s, `wim show` 1.5 s, `dsm show` 1.3 s, `wim list` 0.44 s, `dsm search` 0.36 s, `dsm store
    show --json` 0.12 s. Not in Q27's set: `wim validate` (the slowest), the writes zinc changes
    (`wim create`, `update`, `log create`), the pre-commit check every commit runs (`wim item
    validate --staged`), `wim graph show` (dill's lead page) and `dsm store show --json` (pendant
    makes every layer ask it; optic nests `wim show` inside `dsm show`). No repetitions, no
    warm or cold index, no pinned store (the store changes between before and after), no budget. A
    branch's tools run only with `ANFS_JOB` (wim's bin:26-27; the linked ones are main's). The
    harness exists: `packages/wim/bench/run`, `packages/dsm/bench/run` (best of 3 on synthetic
    stores of 1k, 5k and 20k, core's `lib/anfs/bench.sh`), and `vrm perf` with its +100% stop
    (`packages/vrm/home/.local/bin/vrm:16-18`). Rec: Q27's measures are the bench sets (best of 3)
    plus the live set above on a pinned docs commit, the branch's run under `ANFS_JOB`, the ui's
    pages cold and warm; a regression over 25% on any live read stops that merge for the person.

### Stale records an unattended build would read

18. pasture is still `draft`, `needs: person`, its marker asks Q1-Q27 and its Plan step 2 says
    "none filed yet"; dill and optic are `after: anfs-s38n0`, so `wim list --unblocked` hides both.
    elk is `needs: person` with no Decided line; its Plan says `/items/flow`, `Anfs::FlowLayout`,
    `Views::FlowMap` and a `flow` controller against Q1's note (`/items/graph`, "the item graph,
    our word"), and step 5's drag against Q14 (answered false: no drag and drop,
    `anfs-m8uj0.qa.yml:104-111`). dill's Plan is empty: its phases are only in its log, phase 1
    includes Q8 (`wim stats`) while 2a says Q4-Q9, elk's Plan steps 3, 4 and 6-8 are in no phase,
    and 2a ports the chart scales (Q6) while the charts are 2b's (Q11). Rec: before the build, the
    coordinator reconciles them: pasture `ready`, `needs` off, step 2 naming the nine; dill's and
    optic's `after:` the concrete items; elk's Decided line and Plan rewritten to Q1 and Q14; dill's
    Plan the phases with each of elk's steps placed.

19. The 53 screenshots are copied to `~/elk` but still in the store
    (`records/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/`, 8.5 MB, all tracked); elk's
    research links 60 of them, 7hf2x's reproducer is one of them, and phase 2a's port reads them.
    Removing them now breaks all three. Rec: they leave the store only after 7hf2x has its own
    fixture and phase 2a is reviewed; the 2a brief points at `~/elk`.

**Decided:** (the person, 2026-12-28) Q1 yes (b: dsm reaches a kind's tool by its declaration); Q2 yes (two words once the list is spent, then three); Q3: ids stay as they are, not configurable: pasture Q13's configurable scheme is reversed and pendant (anfs-9dfza) dropped ("not so super important"); the id grammar still gets its one definition, the store engine's, given out by `dsm store show --json`. Q4-Q19 open.

**Decided:** (the person, 2026-12-28) Q6 a (Quire's first version covers items only; questions, references and attachments stay dsm's until a later round); Q7 yes (quire ships one read command, its schema and standard types as JSON; wim and the sdk's generator read it through that, the ui only through wim's commands; `packages/quire` in kernel). Q4, Q5 and Q8-Q19 open, taken a group at a time.

**Decided:** (the person, 2026-12-28) Q8 yes (walnut right after hearth; bluebell and egret one job); Q9 yes (active when its state's category is active or git shows work on it; merged git's alone; the word to the domain-modeling session); Q10 yes (egret fresh on main: states, categories, moves and their checks; no guards or hooks; the venture-workflow job removed after).

**Decided:** (the person, 2026-12-28) Q11 yes (resin lands first, its allow-list today's debts each with the item removing it, optic or sagebrush, pendant's id copies included); Q12 yes (each job's agent writes and logs its item's Plan before code; sagebrush split in three: the feature catalog parsed once, the units' decisions and the glossary's items through wim, what optic left); Q13 yes (turnip right after hearth; bluebell's own item kind left out until a store asks).

**Decided:** (the person, 2026-12-28) Q4 yes (1b is 7hf2x and 54g1f only, now, beside the rename job; the move onto anfs-model an item of its own after piglet and flicker; 54g1f's path(record) over today's results until then); Q5 yes, as amended (the ui's suite in the dev image, the person's podman exception; a job's own ui on its own port, its state in the job's scratch, never on the live bus; no test gems on the host); Q14 yes (wim stats owns the counting, rsm reads `wim stats --json`); Q15 yes (a dsm read of an attachment's file, type by extension, size-capped, base64 in --json, bats first, then the route; its own fixture image).

**Decided:** (the person, 2026-12-28) Q16-Q19 yes (each step its undo and a smoke on a scratch copy of the store before the next; the bench sets plus the live set on a pinned commit, the branch under ANFS_JOB, the ui's pages cold and warm, over 25% on a live read stops that merge for the person; the records reconciled before the build; the screenshots stay until 7hf2x has its own fixture and 2a is reviewed, the history rewrite waiting with them). Every question of padlock is answered.

## Verdict

Start with changes. hearth (with 6 and 7), resin (11) and walnut (2, 8) can start now; optic waits
for Q1's answer, pendant for Q3's, 1b for Q4 and Q5; Q18's reconciling is done before anything
starts.

**Needs the person:** Q1-Q19 above (a batch; `y all` takes every Rec).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): a review, its answers applied to the plans

### 2026-12-28

- state: draft → done (claude-code): every question answered; applied by the reconcile pass
