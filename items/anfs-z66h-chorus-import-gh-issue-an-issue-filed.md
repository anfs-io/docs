---
type: item
id: anfs-z66h
title: "dsm import gh <issue>: an issue filed with the forms becomes an item (issue:)"
kind: idea
state: draft
unit: dsm
alias: [camel]
created: 2026-12-15
generated: {by: claude-code, at: "2026-12-15T19:36:47+08:00"}
---

# dsm import gh <issue>: an issue filed with the forms becomes an item (issue:)

An issue filed with the forms renders as fixed `### <Field>` headings. Read them back into an item: kind, unit, the Spec sections, `needs: person` from the needs-person label, and `issue: <owner>/<repo>#<n>`. A second import of the same issue updates its item and never makes a new one (FORMAT.md 6.1).
