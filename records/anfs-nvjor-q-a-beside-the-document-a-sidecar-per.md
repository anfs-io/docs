---
type: item
id: anfs-nvjor
title: "Q&A beside the document: a sidecar per item, chorus ask/answer/wait, the ui's answer panel and inbox"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T12:46:16+08:00"
closed_at: "2026-12-19T13:24:01+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:50+08:00"}
---

# Q&A beside the document: a sidecar per item, chorus ask/answer/wait, the ui's answer panel and inbox

A long proposal today is a link plus numbered questions in chat; the answers come back in chat
and the agent only knows when told. Instead the questions are records beside the item, answered
in the ui, and the asking agent is woken.

1. **The sidecar** `items/<id>.qa.yml` (a typed attachment beside the item, its own lifecycle):
   rounds of questions, each `id`, `prompt`, `type: bool|select|multi|text`, `options`,
   `asked_by` (session, harness), `asked_at`, and the answer: `value`, `note`, `answered_by`,
   `answered_at`, `state: open|answered|discuss|withdrawn`. Every question can take a free-text
   note and `discuss` (send it back to a conversation). The item's prose refers to Q1, Q2.
   chorus lint validates it. The document never holds form state.
2. **chorus ask** `<id>` (from a YAML/flags; prints the item's ui link), **chorus answer**
   `<id> <q> <value>` (the same write path the ui uses), **chorus wait** `<id> [--answered all|any]
   [--timeout]`, built to run as a background command (exit 0 when answered), like `anfs report
   wait`. Each answer is a commit with `Chorus-Item:`; after the commit lands, a
   `question.answered` event on the bus (git is the truth, the event only the trigger).
3. **The ui's answer panel** on the item's show page, beside the document, not in it: a checkbox
   for bool, a select, checkboxes for multi, a textarea for text; partial saves; answered
   questions shown with who and when. POST writes through chorus (no second write path).
4. **The inbox**: a list page (Anfs::Facets, Views::ListPage) of every open question across
   items and sources, with a rail entry and a Home count. It reads the files now; on the index
   once anfs-adru2 lands.
5. The `chorus` skill and the proposal habit change: a long proposal is `chorus ask` plus the
   link; the agent runs `chorus wait` in the background. Related: anfs-interactions.

Only what can be rebuilt from git goes in an index; half-typed answers may sit in browser or
session state.

## Done

Built in stack 09b014b (chorus 0.24.0). The sidecar's format is stack
`packages/chorus/FORMAT.md` 2.10 (the one reference; anfs-adru2's index reads it); the code is
its own files: `home/.local/lib/chorus/format/qa.sh` (ask, answer, wait, questions, lint's `qa`),
`ui/lib/questions.rb`, `ui/views/items_questions.rb`.

- **The sidecar** `items/<id>.qa.yml`: `type: qa`, `item`, `rounds` (each `round`, `asked_by:
  {harness, session}`, `asked_at`, `questions`), each question `id` (Q<n>), `prompt`, `type`,
  `options`, `state`, `value`, `note`, `answered_by`, `answered_at`. Written only by chorus (yq);
  `[lint: qa]` checks it.
- **chorus ask** (`--question/--type/--options`, or `--from FILE|-`), **answer** (`[value]
  [--note] [--discuss|--withdraw]`), **wait** (`[--answered all|any] [--timeout]`), **questions**
  (`[id] [--state]`, alias `qa`). Each ask and answer one commit of the sidecar alone with
  `Chorus-Item:`, then `question.asked` / `question.answered` in the source's space.
- **The ui**: the answer panel beside the document on `/items/<id>` (above the body on a phone),
  `POST /items/<id>/answers` running `chorus answer` as a job (the plugin's action `answer`;
  meta.rpc: read `questions`, write `answer`); the inbox `/items/questions` (Anfs::Facets,
  FilterSidebar, ListTable, ListPage; a tab of the Items pages), the rail's "Questions" under
  Items with its count, Home's "Questions for you".
- **The skill**: stack `skills/chorus/SKILL.md` asks with `chorus ask`, reports the link, runs
  `chorus wait` in the background.

**Decided** (the agent, 2026-12-19):

1. `asked_by` and `asked_at` belong to the round (one ask), not to each question; `questions
   --json` flattens them onto every row.
2. Ids are Q<n> numbered on across rounds and never reused, so prose can name a question before
   the person sees it.
3. A partial save is a form per question: each Save is one `chorus answer`, one commit. A
   multi-question submit would need a second write path or a JSON argument.
4. A bool is a checkbox, unticked No (a hidden `false`); multi is a comma list (an option may not
   hold a comma; `-` is none); a value starting with `-` goes after `--`.
5. `wait` waits for the questions open when it starts; "answered" is no longer open (answered,
   discuss or withdrawn: discuss also needs the agent). Woken by the item's `question.*` events,
   any `source.updated`, and the sidecar's mtime (one bash `-nt` a tick, no process: a pull from
   another host emits no local event). `_qa_follow <subject> <types> <file> <check> <deadline>` is
   the generic follower, for anfs-sezza's `chorus watch`.
6. `question.asked` is published too (not asked for): what a notifier or watcher keys on.
7. The inbox shows open questions by default (a state filter shows the rest); its own tab rather
   than merged into Waiting on you (Q2 asks the person).
8. An item page whose questions cannot be read (an older chorus) says so in one quiet line, not a
   failure box. The side column is not sticky when it has questions (it can be taller than the
   screen).
9. The question event types are not yet in anfs-io/events' registry: anfs-e79i2.

Checked: bats `qa.bats` (9), `write.bats`, `help.bats`, `docs.bats`; the plugin's specs (88,
`questions_spec.rb` new) and RuboCop clean. Live after `ppm upgrade stack/chorus` (0.24.0) and `pcm
down ui && pcm up ui`: headless Chrome at 1440x900 and 390x844, light and dark, on this item (its
three questions, round 1, bf2c975): the panel beside the body on a desktop and above it on a phone,
three forms; the inbox's three rows, a type box ticked (1 row, `?type=bool`, Clear); Home's
"Questions for you"; no console errors.

## Log

### 2026-12-19

- state: ready → done (claude-code): chorus 0.24.0 (stack 09b014b)
