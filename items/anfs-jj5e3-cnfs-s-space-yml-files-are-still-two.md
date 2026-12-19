---
type: item
id: anfs-jj5e3
title: "cnfs's space.yml files are still two YAML documents (cnfs/partitia, cnfs/apps)"
kind: task
state: draft
unit: wsm-spaces
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T18:05:40+08:00"}
---

# cnfs's space.yml files are still two YAML documents (cnfs/partitia, cnfs/apps)

Found by anfs-49apq. `wsm id --new` (before core/anfs 0.46.0, anfs-a14pw) wrote `id:` above a
leading `---` in cnfs/partitia's and cnfs/apps's space.yml (the cnfs source), leaving two YAML
documents; `wsm validate cnfs/` warns. Fold each: drop the `---` under the id, and commit in the
cnfs source (not governed by any store today).
