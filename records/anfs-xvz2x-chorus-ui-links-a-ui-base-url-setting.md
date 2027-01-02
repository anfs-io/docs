---
type: item
id: anfs-xvz2x
title: "chorus: ui links (a ui base URL setting, show --url, json url) and the report-as-item skill rule"
kind: task
state: done
unit_id: mwuwe6que9
created_at: "2026-12-18T14:12:19+08:00"
closed_at: "2026-12-18T14:12:19+08:00"
generated: {by: claude-code, at: "2026-12-18T14:06:25+08:00"}
---

# chorus: ui links (a ui base URL setting, show --url, json url) and the report-as-item skill rule

Approved by the person 2026-12-18. (1) The chorus skill: a long proposal, review or evaluation is
written as an item or a typed attachment and reported as one line, its ui link and the numbered
decisions. (2) chorus knows the ui's address and prints links.

## Log

### 2026-12-18

- state: draft → done (claude-code)
- stack 607b423 (chorus 0.20.0): `CHORUS_UI_URL` in chorus's settings (`chorus config`; empty by
  default: no links). Set, `new item`, `new doc` and `new item --attach` print the record's page
  after its path; `show <ref> --url` prints only it (exit 69 when unset); `url` in the `--json` of
  list, show, docs, units list and new. Routes as the plugin's `ChorusUi::Paths` (`/items/<id>`,
  `/units/<unit>`, `/docs/<path>`; `?repo=` when the source is a wsm repository), the mapping in
  FORMAT.md 2.9.7. Chorus's setting, not anfs's: chorus is its only reader and the routes are its
  plugin's (a setting lives with the tool that reads it; core's ui has its own address from `tsm
  serve ls`). The skill (stack/skills/chorus) has the report-as-item rule and "give the printed
  link, never build one". Set here to https://roberts-macbook-pro.beardie-kardashev.ts.net; `chorus
  show anfs-v19zc --url` prints it, and the page answers 200. docs.bats (new test), chorus, help,
  features bats green; `anfs tool check` clean.
