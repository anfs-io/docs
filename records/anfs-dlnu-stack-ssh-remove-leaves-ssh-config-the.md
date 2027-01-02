---
type: item
id: anfs-dlnu
title: "stack/ssh: remove leaves ~/.ssh/config, the Include line it added"
kind: bug
state: done
unit_id: 1pu9rakntj
created_at: "2026-12-16T20:13:32+08:00"
generated: {by: claude-code, at: "2026-12-16T20:10:55+08:00"}
---

# stack/ssh: remove leaves ~/.ssh/config, the Include line it added

## Spec

Found by anfs-khyn's lifecycle run 3 on Sapphire: after `ppm implode -y` a new `~/.ssh/config` is
left, one line `Include config.d/*.conf`, mode 664. stack/ssh's post_install writes it
(`add_to_file`, packages/ssh/install.sh) and nothing removes it. Fix: post_install records what it
found (`$XDG_STATE_HOME/ssh/include`: `created` when there was no file, `added` when the line was
not there; written once); post_remove removes exactly that line when it added it, deletes the file
only when it created it and it is empty then, and touches no other file in `~/.ssh`. An install
from before the record keeps its line (it may be the person's).

## Log

- 2026-12-16, **fixed** in stack 4cb6b0c (stack/ssh 0.3.1, local main, not pushed): post_install
  records `created`/`added` in `$XDG_STATE_HOME/ssh/include` (once); post_remove filters the line
  out in place (mode kept; not `remove_from_file`, anfs-2tjw), deletes the file only when created
  and empty, and the record. `tests/include.bats` 8/8 (file kept byte for byte with its mode, line
  that was yours kept, no other ~/.ssh file touched). Proven on a VM by anfs-khyn's next run.
