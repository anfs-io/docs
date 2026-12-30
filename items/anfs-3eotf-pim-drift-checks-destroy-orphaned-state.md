---
type: item
id: anfs-3eotf
title: "pim: drift checks, destroy, orphaned state, import"
kind: plan
state: draft
unit_id: deploy
blocked_by_ids: [anfs-w6lbp]
name: cobbler
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:59+08:00"}
---

# pim: drift checks, destroy, orphaned state, import

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

**Decided:** (the person, 2026-12-30, relayed by cnfs/technical: note 5cea34cc) destroy is taken up now, apart from drift checks, orphaned state and import (still deferred): `pim deployment destroy <deployment>`, `-n` showing what goes, a deployment's dependents respected (destroyed in reverse order, or refused while a dependent stands), the person's confirmation asked every time (damaging: an agent never runs it for real). Why: cnfs writes a server blueprint of its own (cnfs-x33c), and a server that costs money needs a way to be removed. cnfs gets a note when it lands.

- Review 9: an anfsd rule runs `plan -detailed-exitcode` on a schedule, an event to the inbox; `pim destroy` in reverse order; a list of state with no deployment file; `import` blocks for what exists (the anfs.io zone).
