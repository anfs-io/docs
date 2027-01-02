---
type: document
kind: review
created_at: "2026-12-27T12:59:11+08:00"
description: "Before the sweep: cowbell's decisions Q1-Q32 against main; Q25 and the notify routes, Q28 against new two-noun methods, the grammar branches to rebuild"
generated: {by: claude-code, at: "2026-12-27T13:30:00+08:00"}
---

# Review: cowbell (anfs-gptfs) against main, before the sweep

For [anfs-gptfs](anfs-gptfs-one-command-grammar-for-every-tool-rest.md). Read only: no code,
branch or item changed.

Read against kernel `dea77021`, sdk `14b4a23`, runtime `abb15b2`, anfs/anfs `8a2c084`, extensions
`e961fe2`; the grammar branches kernel `d7fbec62`, sdk `8761c91`; chipmunk's uncommitted work in
`jobs/chipmunk/kernel` (on `dea77021`); cnfs partitia `ab03099`, testbed `c6d067c`. The method
list is the live `rpc.discover` (`anfs rpc`, read grant): 463 methods, the sdk's schema (461)
lacking only dowel's `agm.job.sandbox.show|remove`.

## 1. Troubling, in order

1. Q25 moves every route into `agm.routes`, but routes are no longer only dispatch's. Pocket
   (anfs/anfs `8a2c084`, kernel `2f8abbe6`, anfs-mhofg) put this space's first real routes into
   `anfsd.routes`, and both are notify routes: `{on: message.sent, notify: person}` and
   `{on: approval.requested, notify: person}`. runtime parses them apart from dispatch routes
   (`internal/space/notify.go`'s `NotifyRule`, beside `space.go`'s `Route`). Q28's own check
   ("routes belong to nothing but dispatch") now fails. Telling the person goes through
   `anfs notify`, which is core's, not agents' work. Under `agm.routes`, agm's block would hold a
   core concern. The kernel guide `dashboard-app.md` and anfsd's README were rewritten today for
   `anfsd.routes`. A new answer is needed (Q33, below).
2. Q28 (one noun) is already broken on main by four new or kept two-noun methods. Two have a
   decision: Q31 (dowel's `agm.job.sandbox.show|remove`, kernel `e62e5479`) and Q28's
   `dsm.record.question.list|show`. Two have none:
   - `wim.item.log.create` (`wim log create <id>`, declared `item log create`: wim's split from
     dsm, anfs-rp3dk). By Q28's rule it becomes `wim.log.create` (wim's `logs` kind exists), but
     no question names it.
   - `anfs.notify.subscription.create|list|remove`, called by the ui (`containers/ui/app.rb:233,
     256, 264`, `views/notifications.rb`). The 2026-12-24 decision (`anfs notification`, with
     `notification channel list` and `notification subscription ...`) was never built, and its
     sub-nouns are what Q28 now forbids. Pocket made the old noun busier (`anfs notify send
     --badge`, which anfsd runs). Under Q28 the subscriptions become a noun of their own, and a
     bare `anfs subscription` at anfs's top level does not say what it subscribes to. The name
     needs settling (Q34, below).
3. Q28 left half of dsm's questions under record. `dsm question list|show` is decided, but
   asking and answering stay `dsm.record.ask` and `dsm.record.answer` (the record's id first).
   d7fbec62 made `answer` standard partly because of `dsm record answer`. It reads better as
   `dsm question create` (ask) and `dsm question answer <record> <q>`, or ask and answer stay on
   the record on purpose. The cnfs testbed calls `dsm.record.answer` (questions_controller.rb:17,
   question.rb:45, writes_test.rb). This needs a word (Q35, below).
4. The item's own text is stale against today's decisions. An agent following it would build the
   wrong thing:
   - The standard's shape (`<tool> [<noun> [<sub-noun>]] <verb>`), Nesting (dsm log under
     `dsm.item.log.create`, "at most two nouns deep") and the four-layers table (`dsm log create
     anfs-x` as `dsm.item.log.create`) contradict Q28.
   - The validate family's rows and every `validate <kind>` rename in "The renames" contradict
     Q23 b.
   - The core events list still says `agent.message` becomes `message.sent`, though the person
     decided `session.input` (2026-12-24). Since pocket, `message.sent` notifies the person, so
     that stale line would push every session's input to the person's phone.
   - "The renames" and the jobs list still give dsm's item commands, which are wim's since
     anfs-rp3dk.
   - The jobs list's agm (A) says `anfsd.routes` and `agm dispatch route list`; Q25 says
     `agm.routes` and `agm route list|check`.

   Rewrite "The standard" and mark the superseded rows before the sweep is briefed from it.
5. Q23 b's reason is only half true in the SDK. milestone's generator (sdk
   `generator/lib/anfs_sdk_generator/model.rb`, `INSTANCE_TAKEN`) reserves `validate`
   (ActiveModel's), so `pmm.image.validate` lands on the record as `validate_`, not `validate`.
   It still gives one mapping for the four layers, and the generator is easy to change. It is
   also the sweep's largest change (39 methods in 15 tools, plus `wsm.validate`, the git hook
   runner's `validate <kind> --staged`, `anfs validate`, the release gate, help, READMEs and
   skills), and it touches the files every other agent touches.
6. Chipmunk and the grammar branch rewrite the same declaration. Chipmunk (in flight in
   `jobs/chipmunk`, uncommitted: job.sh +348 lines) reshapes `job new` (`--item`, `--name`,
   `[job]` optional) and adds `job update <job> name=|item=`, which already fits the grammar.
   2b425bed renames `job new` to `job create` in the same lines and in job.bats. Rebasing
   2b425bed onto chipmunk is a hand-merge of a 148-line test diff. Redoing the rename afterwards
   is about 10 lines.

## 2. Each decision against main

Applies: still to build as decided. Done: main has it. Superseded: today's answers replace it.

| Decision | Against main | Status |
| --- | --- | --- |
| Q1 shape, four layers | Holds, but its two-noun allowance and the Nesting text are superseded by Q28. The ui layer: pocket's answer route is `POST /items/waiting/messages/<id>/answers` (wim's plugin, agm's messages), not `/messages/<id>/answer`. A note, not a break | applies; text superseded |
| Q2 short forms | verbs file unchanged on main since the branches. Still declared `--alias`/`--grant read` (agm job list/remove/show/path: 2b425bed's) | applies |
| Q3 implicit noun | CLI_NOUN set by dsm (record), wim (item), wsm, ppm and others. A sub-noun under it is declared with its parent (`item log create`), so Q28 is per-declaration work, not a cli.sh change | applies |
| Q4 one word an action | `agm.dispatch.dispatch` (the `-n` match) still on main: Q25 makes it `agm route check` | applies |
| Q5 noun alone | no new noun-only command found on main | applies |
| Q6 dsm update/new/next | done, then moved to wim (anfs-rp3dk): `wim.item.update` (now with `--if`, anfs-sbfx0), `wim.item.create` | done (as wim) |
| Q7 config group | done (kernel 4476d5f7) | done |
| Q8 every noun a kind | agm declares sandboxes, routes, dispatch (kernel package.yml). Q32's `coordinator` needs a kind. Q29/Q30's `anfs version`, `anfs call` need state kinds or a stated exemption (no command behind them) | applies; two kinds to add |
| Q9 words | done (0660e432) | done |
| Q10 order | superseded in practice: the tools' jobs ran before core's last job. Core's last job (refuse `--alias`/`--grant read` at load, CLI_NOUN default) still waits | applies |
| Q11-Q17 plan shape | library done (431edfea). Most tools' actions not moved (each job said so). Nothing on main contradicts | applies |
| Q18/Q19 paging | done | done |
| 12-24 `anfs notification` | not built. Pocket added `anfs notify send --badge` and notify routes on the old name. Its sub-nouns contradict Q28 | applies; needs Q34 |
| 12-24 `agent.message` → `session.input` | not built. The item's core list still says `message.sent` | applies; item text wrong |
| (A) `anfsd.routes` | built (runtime 1ec0dc7). Superseded by Q25's `agm.routes`, which pocket's notify routes put in doubt | superseded; needs Q33 |
| (B) dispatch pause/resume/show | built, unchanged by Q25 | done |
| (C) `anfs service` | built | done |
| Q22 the sweep | the table's "grammar row passes" list is a day old. dowel added `agm job sandbox`; the grammar row would pass it, since two nouns were legal then | refresh |
| Q23 b `<tool> <kind> validate` | 39 `.validate.` methods plus `wsm.validate` on main (live list below). Not started. Note 5 above | applies |
| Q24 `agm worktree create\|list\|remove` | `agm.job.add` still on main. navy's `agm job path <job> [repo\|scratch\|vms]` and `job cd <job> [repo]` take a worktree's repo positionally. Fine as `path` and `cd` actions, but a repo named `scratch` or `vms` is ambiguous (a note for the agm job) | applies |
| Q25 `agm.routes`, `agm route list\|check` | contradicted in part by pocket (note 1) | needs Q33 |
| Q26/Q29 `anfs.version.show` | callers: sdk `ruby/lib/anfs/sdk/client.rb:184` (the version check), `fake.rb`, tests; ui `lib/anfs/about.rb:88` and tests; runtime `internal/rpc/rpc_test.go:361`, `cmd/anfsd/rpc_test.go:131`; kernel `distro/bin/anfs` (2379, 2522, 2715), AGENTS.md 2190+, core README. A new SDK asking `anfs.version.show` refuses every older anfs (lockstep) | applies |
| Q30 `anfs.call.create\|show` | callers: `distro/bin/anfs` (2326-2524, 2716-2717), ui-kit `lib/anfs/restart.rb` (vendored into ui and fleet-ui), ui `test/anfs/restart_test.rb`, AGENTS.md "Detached calls". The detach guard (`rpc.*\|anfs.version\|anfs.detach\|anfs.detached`) must name the new built-ins, and `anfs.call.*` must be served before the tool dispatch, which would otherwise read it as anfs's noun `call` | applies |
| Q27 domain verbs | the 1-deep list is unchanged but for stm (2b425bed's branch fixes it) and `wsm.validate` (Q23's) | applies |
| Q28 one noun | new breaks on main: note 2. Exempt and fine: umbrellas (`anfs.ui.*`, `anfs.bus.*`, `anfs.tool.*`, `anfs.callback.*`), git family | applies; two uncovered |
| Q31 `agm sandbox show\|remove [--job]` | in place of dowel's `agm.job.sandbox.*` (kernel e62e5479, job.sh:121, 129). Callers: agm's shell hook, sandbox.bats, `agm help sandbox`, sdk schema (not yet exported) | applies |
| Q32 `agm coordinator claim\|release\|show` | in place of `agm session claim\|release` and `agm session show <space>` (agm:241, 262, 278). Callers: extensions bosun (`session claim --kind bosun`, `session release --claim`, `--json session show`) and its coordinator.bats, the claude adapter's docs and hook.bats, herdr's README; core lease.sh's comment, AGENTS.md "Leases", overview.md, agm/wsm READMEs, this space's AGENTS.md and space.yml comment (`agm session show anfs`). `session show <id>` stays session's. Needs a `coordinators` kind | applies |

## 3. The grammar branches

kernel `grammar` (4 commits on `39440c85`; main 25 ahead). `git merge-tree --write-tree main
grammar` conflicts in 7 files:
- the four `VENDORED` files of `containers/ui` and `containers/fleet-ui` (main vendored sdk
  `47c8605` and ui-kit `65040a1`/`14b4a23` since): vendor again, never merge;
- `packages/agm/home/.local/lib/agm/job.sh`, `packages/agm/tests/job.bats` and
  `packages/agm/README.md`: against navy (`9b2ac06e`: `job path scratch|vms`) and dowel
  (`e62e5479`: `job sandbox`). Chipmunk will add a third layer on the same lines.

AGENTS.md, the vendored `tools.rb`/`agm.rb` and `skills/agm/SKILL.md` auto-merge. Per commit:
- 2b425bed (`agm job create`, aliases and grants off): still right. Q24 replaces only `job add`,
  and chipmunk's `job update` fits beside it. Drop it and redo it inside the agm grammar job
  after chipmunk (note 6).
- 167f8da1 (fleet's grants and alias): still right, no conflict. Keep.
- fd94a6ee (stm's `CLI_NOUN=stack`, plus vendored copies): the stm part (`distro/bin/stm`) is
  still right. The vendored part is stale: drop it and vendor again.
- d7fbec62 (`answer` standard): still right, and pocket's `agm message answer --via ui` uses it.
  Keep; its meaning line may change with Q35.

sdk `grammar` (1 commit on `b78c616`; main 10 ahead, milestone among them): merge-tree is clean,
but the content is stale. The schema was spliced before milestone, so the generated models
(`model/lib/anfs/model/generated/stm.rb`, still `stm.list` as `Stack`, and `agm.rb`) were never
made. The schema also lacks dowel's two methods. Keep only the ui-kit's Stacks kind
(`core_kinds.rb`, its test: `stm.stack.list`). Regenerate everything else from the installed
tools after kernel lands (`bin/export-schema`, `bin/generate`), and drop milestone's `"stm" =>
{ name: "Stack" }` override.

## 4. New on main against the grammar (live `rpc.discover`)

Depth (dots): 27 one-word methods, 367 `<tool>.<noun>.<verb>`, 61 three-word and 8 four-word
(git family and umbrellas mostly). Breaking Q28 outside the exemptions:
- `agm.job.sandbox.show|remove` (dowel, new): Q31.
- `agm.dispatch.route.list`: Q25.
- `dsm.record.question.list|show`: Q28 names it.
- `wim.item.log.create`: no question (note 2).
- `anfs.notify.subscription.create|list|remove`: no settled name (note 2).

Breaking Q1's verbs: `agm.job.new` (create's short form), `agm.job.add` (no verb: Q24),
`agm.dispatch.dispatch` (Q25).

Breaking Q23's order: the 39 `<tool>.validate.<noun>` methods (agm 2, anfs 1, anfs umbrellas 5,
cxm 2, dsm 5, fleet 2, pcm 3, pmm 5, ppm 3, psm 3, stm 2, tsm 2, wim 4), and `wsm.validate`.

Fit, new since the sweep: `anfs.path.list|show|update` (navy), `agm.job.path` (scratch, vms),
`wim.item.update --if`, `wsm.space.*`'s version, `dsm.doc.create --attach`,
`agm.message.answer --via`. One note on navy: `path` is both a noun (`anfs path show`) and a
standard action (`agm job path`). `anfs tool validate` never reaches `anfs` (in `distro/bin`), so
no grammar row has checked it. Not a break of the shape, but the verbs file's rule ("a verb that
would mean what one there means") does not cover a noun spelled as a verb.

## 5. The cnfs side (read only)

partitia's engine is now a thin adapter over anfs-model (`ab03099`). It calls no `anfs.version`
or `anfs.detach` itself: the SDK's client does (`version_check: true`, `partitia/anfs/lib/
partitia/anfs/config.rb`). Its calls by name are `wsm.space.*`, `wim.item.*`, `dsm.doc.list`,
`dsm.record.*` (test_helper, README, models_test).

testbed's anfs-console calls by name: `wsm.space.list|show|create`, `wim.item.list|show|update`,
`dsm.record.show`, `dsm.record.question.list`, `dsm.record.answer`, `dsm.doc.list`.

Hand-backs the decisions make:
- Q28 (`dsm.question.list`): testbed `app/models/records.rb:16`, `app/models/question.rb:30`,
  `test/support/fake_anfs.rb:75`, `test/system/home_test.rb:53`.
- Q35, if answer moves: `questions_controller.rb:17`, `question.rb:45`, `writes_test.rb:11,16`.
- Q29: no code change in cnfs. It needs an SDK released with the anfs that serves
  `anfs.version.show`; partitia's pin `~> 0.52.0.dev` takes it if the version stays 0.52.
  Otherwise the same three-line bump as b28b4a2 (gemspec, Gemfile.lock, errors_test.rb:60).
- Q30: none (no cnfs restart button).
- Q23, Q24, Q25, Q31, Q32: none (cnfs calls no validate, `agm.*`, or route method).
- Models: anfs-model's class names follow the nouns. A question noun of dsm gets a generated
  model (it has list and show), which testbed's hand-written `Question` may then use.

## 6. Landing order

Each step is one job, merged with the SDK regenerated and the ui and fleet-ui vendored again.
Sizes: S under a day's agent run, M one job with callers in several repos, L several jobs.

1. Wait for chipmunk (agm, in flight). Ask Q33-Q35 meanwhile. Fix the item's stale text
   (note 4). Docs only, S.
2. Rebuild kernel `grammar` on main: keep 167f8da1, d7fbec62 and fd94a6ee's stm part, drop
   2b425bed and every vendored file. Then rebuild sdk `grammar`: keep the ui-kit Stacks change,
   regenerate, drop the stm override. S.
3. agm's grammar job, one job over chipmunk: `job create`; `agm worktree create|list|remove`
   (Q24); `agm sandbox show|remove` (Q31); `agm coordinator claim|release|show` (Q32, with
   extensions bosun, claude, herdr and the docs); `agm route list|check` (Q25's commands only;
   `agm.dispatch.dispatch` goes). New kinds: worktrees, coordinators. M.
4. Routes' home (Q25 as Q33 settles it): runtime's space parsing, the agm and anfsd section
   schemas, a `wsm migrate` step, this space's space.yml, dashboard-app.md. anfsd rebuilt and
   restarted, which is the person's step. M.
5. One-noun leftovers: `dsm question list|show` (plus Q35), `wim log create`, the dsm and wim
   ui plugins, then the testbed hand-back. S.
6. The API's own: `anfs.version.show`, `anfs.call.create|show` (kernel `distro/bin/anfs`; sdk
   client, fake and tests; the ui's About and Restart; the ui-kit; runtime's tests), shipped
   with the SDK in one release. Restarting the ui is the person's step. M.
7. `anfs notification` (12-24) with Q34's names, the ui's notifications, anfsd's `anfs notify
   send` (runtime), the routes' `notify:`. M.
8. Q23's validate order across the 15 tools, the git hook runner, `anfs validate`, the release
   gate, docs and skills, and the generator's `validate_`. Done last and alone: it touches every
   tool's help. L.
9. Then the remaining tools' jobs of "The renames" (extensions: pim, cim, ovm, vsm, opm and the
   small ones), and core's last job (refuse `--alias`/`--grant read`, CLI_NOUN default, the
   grammar row's event and `-n` fixture checks). L.

## 7. Questions this review raises

Each is worded so yes takes the recommendation.

33. Q33: The routes' home, given notify routes. a) Q25 as decided: every route in `agm.routes`,
    notify ones too. b) Dispatch routes (wake a coordinator, run a handler) in `agm.routes`;
    notify routes stay anfsd's (`anfsd.routes`, or `anfsd.notify`), as anfsd's notify is core's.
    c) All routes stay `anfsd.routes`, and only the commands move to agm (`agm route
    list|check`). Rec: b: each block holds its own tool's concern.
34. Q34: `anfs notify` under Q28: `anfs notification send|show` (channels folded into show), and
    the subscriptions a noun of their own, `anfs subscription list|create|remove` (a
    subscription is only ever to notifications), in place of 2026-12-24's sub-nouns. Rec: yes.
35. Q35: dsm's questions whole: `dsm question list|show|create|answer` (ask is create), so
    `dsm.record.ask|answer` go and testbed's answer call follows. The other way keeps ask and
    answer on the record. Rec: yes.
36. Q36: wim's log by Q28: `wim log create <item>` is `wim.log.create` (wim's `logs` kind).
    Rec: yes.
