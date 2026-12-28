---
type: item
id: anfs-27ucm
title: "dsm's plugin test: Admin's Home links a question at /items/<id>, not /admin/items/<id>"
kind: bug
state: draft
unit: ui
alias: [map]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T19:50:11+08:00"}
---

# dsm's plugin test: Admin's Home links a question at /items/<id>, not /admin/items/<id>

# dsm's plugin test: Home's question lines link /items/<id>, not /admin/items/<id>, on Admin's Home

## Spec

Found by peacock (anfs-7hf2x), 2026-12-28. dsm's plugin tests could not load the plugin at all on
main (37 errors: the ui-kit's testing fake had no `questions` kind, which dsm's
`organization_pages` names); peacock added it (sdk eba3061). With the plugin loading again, one
test fails, on main's code too:

    DsmQuestionsInboxTest#test_is_in_the_rail_under_Work,_with_the_open_count,_and_on_Home
    (packages/dsm/ui/test/questions_test.rb:79)

Admin's Home (`/admin`) renders the "Questions for you" line as `href="/items/anfs-skck#qa-Q1"`;
the test expects `/admin/items/anfs-skck#qa-Q1`. `DsmUi.home_path(nil, project, path)` returns the
path as it is on Admin's Home, and its comment says the ui places it under /admin; the ui-kit's
attention lines no longer do (or the test is stale). Decide which is right and fix the other, with
`bin/plugin-test packages/dsm/ui` green.
