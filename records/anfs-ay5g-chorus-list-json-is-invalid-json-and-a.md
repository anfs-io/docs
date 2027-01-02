---
type: item
id: anfs-ay5g
title: "chorus list --json is invalid JSON, and a docs commit counts as merged progress"
kind: bug
state: done
unit_id: cqcsqv8hpd
created_at: "2026-12-16T03:02:26+08:00"
closed_at: "2026-12-16T03:32:35+08:00"
generated: {by: claude-code, at: "2026-12-16T03:02:25+08:00"}
---

# chorus list --json is invalid JSON, and a docs commit counts as merged progress

## Spec

Found 2026-12-16 (the Linear research; confirmed): `chorus list --json` fails to parse
(`Invalid control character at char 9897`): list fields with several values (`aka`, probably
`after`) are emitted joined by chorus's internal separator `\x1e` (the front-matter awk's
`LS="$RS"` in `home/.local/bin/chorus`; the text output converts it, the JSON doesn't). They must be
JSON arrays.

Also: an item's own docs commit (the one that writes the item file, with its trailer) makes
`progress` `merged` (13 draft items show it), so `merged` is noise. Count only commits in the
governed code repos (`repos:`, or every repo but the project's docs source).

Acceptance: `chorus list --json | jq .` parses with arrays; a fresh draft idea shows progress `-`;
tests in chorus's suite for both.

## Log

### 2026-12-16

- state: ready → done (claude-code): stack@ab1548d (chorus 0.9.0): list --json lists are arrays; progress from code repos only (repos:, else governed repos but the source); tests in chorus.bats
