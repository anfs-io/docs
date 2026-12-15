---
type: item
id: anfs-h33f
title: "Records: who asked, removal from the record, safe writes"
kind: plan
state: done
unit: resources
aka: [resources/05]
created: 2026-12-14
objective: "Every tool that installs records who asked (`by:`), removes from its record, and writes its record safely; ppm gains prune and a dependents guard; psm's record names its stack"
v1_status: "done"
---

# 05 — Records: who asked, removal from the record, safe writes

Decided with the person on 2026-12-14: **all of `../04-install-state/review.md`'s
recommendations** (its "5. Recommendation" and "Decisions for the person"; read both first):

1. Each tool's own `by:` decides whether something may go. anfs's stack records stop guessing
   (`before:` retires).
2. Claims name their asker: `hand`, `stack:<id>` (e.g. `stack:core/system`), `dep:<pkg>`,
   `package:<pkg>`. A thing is removed only when its `by` is empty.
3. ppm gets `by:`, `ppm prune`, and refuses to remove what others depend on (`-f` overrides,
   saying what breaks).
4. `lib/anfs/record.sh`: a shared helper for atomic write, a run lock, and claim
   add/remove/list. It is **not** a shared schema: pcm's labels, pmm's `state.yml` and wsm's links
   stay what they are.
5. A space's skills stay out of psm's record (wsm's links are its state). *Reversed 2026-12-15 by
   `units/chorus.md` decision 15: psm gets a space scope and a record per scope, for skills
   (built before chorus 04).*

## Steps

1. **`lib/anfs/record.sh`.** Atomic write (`anfs_write_atomic`) and a run lock (`anfs_lock`),
   both from `lib/anfs/files.sh`. Claim add, remove, list and empty-test on a YAML record's
   `by:` list. Tests.
2. **ppm: remove from the record.**
   - Remove works when the package's source is gone, from its tracker; `ppm list` shows `gone`.
   - A bare-name remove touches only the layers actually installed and runs only their hooks.
3. **ppm: safe writes.** Trackers are written atomically; one run lock per ppm run.
4. **ppm: `by:`.**
   - A direct install adds `hand`, a dependency `dep:<pkg>`, a stack (through anfs) `stack:<id>`.
   - A tracker with no `by:` is migrated as `hand`, so nothing existing is ever pruned unasked.
   - Remove drops the caller's claim and deletes only when `by` is empty; a hand remove drops
     `hand` and says who still asks.
   - `ppm prune` removes packages with an empty `by` (asks; `-n` shows).
   - Removing what another installed package depends on is refused, naming the dependents;
     `-f` overrides.
   - Record config-only installs (`-c`) in the tracker.
5. **psm's record.**
   - `by` names the stack (`stack:<id>`).
   - Record both the address asked for and the canonical one. This fixes the BACKLOG item where
     a stack's entry shows as not installed.
   - Re-resolve a source skill's directory instead of trusting an absolute `dir`. A moved skill
     is re-linked, not pruned with its claims.
   - Record the source's commit for linked skills and the version for npx ones.
   - Use record.sh's lock and write.
6. **anfs stacks.** `anfs install|remove <stack>` pass `stack:<id>` to ppm and psm (and to pcm
   and wsm if they take claims; else unchanged). Remove asks each tool to drop that claim
   rather than removing. `before:` is migrated and retired.
7. **The word.** "claims" in ppm already means file ownership (`claims.yml`); the asker list is
   `by` everywhere, and the docs say "asked by". Do not rename `claims.yml`.
8. **Docs and tests.** Core AGENTS.md (ppm, psm, stacks, a short "Records" section naming
   record.sh, the `by` vocabulary and the per-tool record), key tables for changed `--json`, and
   the named bats files for each step.

## Not here

pcm and pmm claims (their records are their labels and state; revisit if a stack needs it), wsm
recording space skills, `psm adopt`, package-attached skills.
