---
type: item
id: anfs-jj5e3
title: "cnfs runs wsm migrate: its space.yml files are two YAML documents and the old shape"
kind: task
state: draft
unit: wsm-spaces
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T18:05:40+08:00"}
---

# cnfs runs wsm migrate: its space.yml files are two YAML documents and the old shape

Found by anfs-49apq. `wsm id --new` (before core/anfs 0.46.0, anfs-a14pw) wrote `id:` above a
leading `---` in cnfs/partitia's and cnfs/apps's space.yml (the cnfs source), leaving two YAML
documents; `wsm validate cnfs/` warns. Fold each: drop the `---` under the id, and commit in the
cnfs source (not governed by any store today).

**Decided:** cnfs runs `wsm migrate` (anfs-hgiui, wsm 0.23.0), not a hand fold. On a machine with
core main at wsm 0.23.0 or later and stack at chorus 0.33.0 or later, in the cnfs source:

```sh
wsm migrate -n cnfs/       # review: one document each; role: docs/register to stores:, role:
                           # reference to the store's space's guard.except, policy: to guard:,
                           # notices:, approvals:; dispatch: to rules: (as: is wake:)
wsm migrate cnfs/          # write it; then tidy what yq reflowed (blank lines, flow maps)
wsm validate cnfs/         # clean
chorus store list; chorus lint   # the cnfs stores still found, no deprecation warnings
```

Keep `dispatch:` (do not take its `rules:`) until the machines that dispatch cnfs run anfsd
v0.9.0 or later (anfs-jk4ju): an older anfsd reads only `dispatch:`. Until cnfs migrates, chorus
reads its old shape with lint warnings. cnfs's own agents commit it.
