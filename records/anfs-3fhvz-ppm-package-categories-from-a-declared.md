---
type: item
id: anfs-3fhvz
title: "ppm: package categories from a declared list, with did-you-mean (a typo makes a new category today)"
kind: task
state: draft
unit_id: 6uto690puj
name: lodge
created_at: "2026-12-22T16:24:30+08:00"
generated: {by: claude-code, at: "2026-12-22T16:24:21+08:00"}
---

# ppm: package categories from a declared list, with did-you-mean (a typo makes a new category today)

Found designing blueprints (anfs-mnbg, 2026-12-22): a package's `categories:` are free text ("a new
category needs no directory"), so a typo silently makes a category. As blueprints' will be: the
categories a source uses are declared once, and `ppm` (and `anfs tool validate`, the install) refuses
one not on the list, with "did you mean ...".
