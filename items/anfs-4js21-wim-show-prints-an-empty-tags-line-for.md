---
type: item
id: anfs-4js21
title: "wim show prints an empty Tags: line for an item that has tags"
kind: bug
state: draft
unit_id: docs-cleanup
name: toffee
created_at: "2027-01-01T16:23:09+08:00"
generated: {by: claude, at: "2027-01-01T16:23:10+08:00"}
---

# wim show prints an empty Tags: line for an item that has tags

Seen 2027-01-01: anfs-836z7 has `tags: [kiv]` in its front matter; `wim show anfs-836z7 --json` gives `"tags": ["kiv"]` and `wim list --tags kiv` finds it, but `wim show anfs-836z7` prints an empty `Tags:` line. The text view drops a list field (check the other list fields too: blocked_by_ids, repo_names, needs).
