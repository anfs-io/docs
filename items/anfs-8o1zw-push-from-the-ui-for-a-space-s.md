---
type: item
id: anfs-8o1zw
title: "Push from the ui for a space's repositories: on the space page and the Repositories page"
kind: plan
state: ready
unit: ui
created: 2026-12-19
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
