---
type: item
id: anfs-dxxz
title: "Every run's outcome is handled, and the person is not the bottleneck"
kind: plan
state: done
unit_id: 4oxn1ouk65
name: outcomes
created_at: "2026-10-24T14:00:00+08:00"
closed_at: "2026-10-24T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:54:11+08:00"}
---

Part of [anfs-yaem](anfs-yaem-inbox.md).

# Every run's outcome is handled, and the person is not the bottleneck

2026-10-24. Decision 5 of [../../../notes/dev-speed.md](roi3zadogj-dev-speed.md) (item 15). The person's words: "if I become the bottleneck that will be even slower than running all the tests all the time". So the inbox gets only what needs the person; everything else resolves itself and leaves a notice. Job `outcomes`, repos runtime, core, anfs-dev, docs. Background: [plan.md](anfs-yaem-inbox.md) section 3a ("Not here: a run that failed ..."), [feedback-log.md](anfs-yaem-inbox.feedback-log.md) open question 1 (a concrete sketch for failed verify), [../../../notes/dev-speed/pipeline.md](roi3zadogj-dev-speed/pipeline.md).

## 1. The agent's verdict

- The dispatch prompts (anfs-dev `prompts/`, the report-filed ones) ask the agent to end with one line `VERDICT: fixed | already-fixed | not-a-bug | needs-decision` and a one-line reason (for already-fixed: the commit that fixed it).
- anfsd reads the last such line from the run's output into the run record (`verdict`, `verdict_reason`). A run with commits and no verdict line counts as `fixed`; a run with no commits and no verdict as `needs-decision`.

## 2. What anfsd does with each outcome

| Outcome | What happens | Inbox? |
| --- | --- | --- |
| fixed, verify passed | today's flow: the land approvals (merge, install) | yes, as today |
| verify failed, first time | redispatch once by itself, the failing verify output's tail in the prompt | no; a notice |
| verify failed again | inbox item, STEP `dispatch`: redispatch or dismiss; `show` tails `verify.log` | yes |
| already-fixed | `anfs report close <id>` with the reason and the commit when given | no; a notice |
| not-a-bug | close the report with the reason (reopenable: `anfs report reopen`, add it if missing) | no; a notice |
| needs-decision | inbox item with the agent's reason; answers: redispatch (with the person's note) or dismiss | yes |

- A notice is an event (`run.resolved` or similar, in the coordinator's wake set) plus the notify sink; it is not an inbox item.
- The one automatic redispatch is counted on the report: never a second one, so no loop.
- `anfs inbox dismiss` accepts the new item kinds; `anfs inbox redispatch` takes an optional note that goes into the prompt.

## 3. Docs

- Plan 04 section 3a's "Not here" changes to this; core AGENTS.md's inbox section and `COMMANDS.md`.

## Done when

- Go tests for the verdict parse and each row of the table (fake runs, no real harness), bats for the inbox side, core's full suite once; `outcomes-log.md` beside this file with by-hand steps (anfsd rebuild and restart) and leftovers.
