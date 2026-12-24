---
type: item
id: anfs-05xr
title: "anfs tool validate's detail-json and detail-text always skip"
kind: idea
state: draft
unit: cli
tags: [toolkit]
alias: [scallop]
created: 2026-12-14
---

# anfs tool validate's detail-json and detail-text always skip

**anfs tool validate's detail-json and detail-text always skip** (2026-12-14, cli/08): the check's
HOME is empty, so no tool has a list row to show. A fixture per tool (a package, a container, a
machine resource in the temp HOME) would let the rows run; until then the registry test and
each tool's own show tests hold the rule.
