---
type: item
id: anfs-td70
title: "anfs tool check's onboard rule takes a product's name for a tool's"
kind: task
state: done
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# anfs tool check's onboard rule takes a product's name for a tool's

**Done** (core `41b7ff0`, anfs 0.23.1; a tool's name counts as written, case-sensitive, or in
backticks; a word that is a package's `title:` is a product's name): ~~**anfs tool check's
onboard rule takes a product's name for a tool's**~~ (2026-12-15, vsm/05):
stack/bitwarden ships a tool named `bitwarden`, so every onboarding question that says
"Bitwarden" fails `anfs tool check bitwarden` (`onboard: ... names bitwarden`; core's
`lib/anfs/tool.sh` `_tc_onboard`, a case-insensitive word match). The product's name is what a
newcomer should read. Core's to decide: skip a tool named after the package's `title`, or match
the tool's name case-sensitively. Left failing (not changed: core's helpers were out of vsm/05).

