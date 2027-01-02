---
type: item
id: anfs-31njv
title: "The Q&A on items: one question noun, every ask a question, in the ui and onboarding"
kind: plan
state: draft
unit_id: 1y234rcrkc
needs: person
tags: [ui, onboarding]
name: funnel
created_at: "2026-12-27T14:05:25+08:00"
generated: {by: claude-code, at: "2026-12-27T14:05:17+08:00"}
---

# The Q&A on items: one question noun, every ask a question, in the ui and onboarding

Moved out of cowbell (anfs-gptfs) Q35 by the person (2026-12-27): the Q&A on items (dsm's
questions, `items/<id>.qa.yml`, anfs-nvjor; answered in the ui's panel, catkin anfs-0cdi) touches
the ui and onboarding, so it is decided here, later, and does not block cowbell's sweep (cowbell
leaves dsm's ask, answer and wait as they are; Q28's `dsm question list|show` lands).

Today: `dsm ask <id>` (`dsm.record.ask`), `dsm answer <id>` (`dsm.record.answer`, the one write
path: the ui's and the CLI's), `dsm wait <id>`, and Q28's `dsm question list|show`. cnfs's testbed
calls `dsm.record.answer` (records.rb:16, question.rb:30/45, questions_controller.rb:17 and its
fakes; cowbell's review, docs 7f233c5). Only 6 items here have a `.qa.yml`: the coordinator's asks
of the person are numbered prose in an item (`**Needs the person:**`, Q<n>, `Rec:`), answered in the
chat and written back by hand.

Asked:

1. The commands under one noun: `dsm question list|show|create|answer|wait` (ask is create),
   `dsm ask|answer|wait` and `dsm.record.ask|answer` gone; the ui's panel and testbed follow.
   Rec: yes.
2. One way to ask: the numbered asks in items (Q<n>, Rec) become dsm's questions, so the ui shows
   and answers every ask (the Waiting page, the item's panel, the phone: pocket anfs-mhofg), and
   the chat's `y`/`n`/`kiv` answers write the answer record. Rec: yes.
3. Onboarding (narwhal, anfs-jba9g): a new person's first answers (an organisation's settings,
   its glossary's first words) are asked as questions in the ui, the walkthrough's form.
   Rec: yes.

## Log

### 2026-12-28

- Keeps its alias funnel; the closed anfs-usj6z, which had it first, is now cobra (pasture Q13's note, walnut anfs-wzp7s: aliases never reused).
