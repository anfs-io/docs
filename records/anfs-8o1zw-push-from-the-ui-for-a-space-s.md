---
type: item
id: anfs-8o1zw
title: "Push from the ui for a space's repositories: on the space page and the Repositories page"
kind: plan
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T21:08:26+08:00"
closed_at: "2026-12-19T21:22:17+08:00"
generated: {by: claude-code, at: "2026-12-19T21:08:24+08:00"}
---

# Push from the ui for a space's repositories: on the space page and the Repositories page

The person (2026-12-19, answering anfs-qen3r's question 1): yes. Today the ui pushes sources
(`anfs src push`) and deliberately not a space's repositories; anfs-qen3r left Push out for them.
Add it: an unpushed space repository offers Push, confirming first (views/row_action.rb's
CONFIRM), on the space page and the Repositories page, through the shared helper anfs-qen3r made.
The verb: wsm's (`wsm repo push`, see anfs-40k7) through the toolkit API, as the other row
actions run; a plain `git push` of the current branch to its upstream, never a force, never a
branch without an upstream (say so instead). Uncommitted changes stay. Specs; headless Chrome
check per the anfs-ui-page skill, never pushing a real repository in the check.

## Built

- **core/ui 0.34.0, core/wsm 0.22.1** (core@aacc456): the Repositories kind's action offers **Push**
  (`wsm repo push -y <repository>`, a job through the toolkit API, as every row action runs) on a
  repository whose status says `unpushed` (`dirty, unpushed` too: only the commits go). It asks first
  ("Push <repository>?", `Views::RowAction::CONFIRM`). The space page needs nothing of its own: its
  repositories' actions are the kind's (`RowAction.for`), so Push is there too, answered with a
  refresh of the page. The Status help now says "Push sends them (git push, never forced)."; the
  README says where Push is offered.
- **wsm**: no change to the verb. `wsm repo push` is already a plain `git push` of the current
  branch to its upstream (`anfs_repo_push`, shared with `anfs src push`): never forced, no
  `--set-upstream`, uncommitted changes left. A bats test of the ui's form (`repo push -y
  REPOSITORY`): the commits go and the changes stay ("pushed 1 (uncommitted changes left)"); a branch
  with no upstream fails as `no upstream` and sets none; an upstream that moved on is `rejected`, its
  commit untouched.

## Decisions

- **No upstream is never offered Push.** That status is `no upstream`, not `unpushed`, so the kind
  offers nothing; its help says to set one in a terminal (`git push -u origin <branch>`). Were a
  push run anyway, wsm's row says `no upstream` and the job fails with it.
- **One `unpushed` test** in kinds.rb for both Sources and Repositories.

## Log

### 2026-12-19

- state: ready → done (claude-code)
Built and merged as above; installed (ppm: core/wsm 0.22.1), `pcm down ui && pcm up ui` (ui 0.34.0).
Tests: core/ui rspec 347 (0 failures) and rubocop clean in the dev image; wsm manage.bats (38) in a
temp HOME with temp bare repositories, no PCM_*. Headless Chrome, every non-GET request aborted: the
live ui renders /repos and /spaces/anfs-dev (200, no errors), but no space repository was unpushed
live, so the Push check ran on a trial ui (this ui's code, port 9394) over a read-only proxy of the
toolkit API (read token) that marked anfs-dev/docs unpushed: at 1440x900 and 390x844, light and dark,
Push shows on /repos and on /spaces/anfs-dev, clicking it shows the confirm "Push anfs-dev/docs?",
dismissed; no request sent, no console errors, no horizontal overflow. Nothing was pushed.
