---
type: item
id: anfs-yglr7
title: "dsm doc create --attach ignores --dry-run, --from and --replace"
kind: bug
state: done
unit_id: 1y234rcrkc
name: cyan
created_at: "2026-12-27T10:54:04+08:00"
closed_at: "2026-12-27T11:07:52+08:00"
generated: {by: claude-code, at: "2026-12-27T10:53:57+08:00"}
---

# dsm doc create --attach ignores --dry-run, --from and --replace

Reported by an agent (2026-12-27): `dsm doc create --attach research <id>` wrote its skeleton
even with `--dry-run`, and ignored `--from <file>` and `--replace`: the agent had to fill the
file by hand.

Expected, as the non-attach path and `dsm doc create -h` say:

- `-n`/`--dry-run` writes nothing and prints where it would write (`--json`: id, path, type,
  exists, url; 73 as the write would);
- `--from <file|->` writes the given document, its front matter merged or added (type, date,
  the description given), checked as FORMAT.md 2.9 says;
- `--replace` writes over an existing attachment (`--from`'s, as the non-attach path);
- `--commit`, `-m`, `--trailer` commit it with `Dsm-Item: <id>`; the options that are not an
  attachment's (`--type`, `--name`, `--unit`, `--items`) are refused, not ignored.

## Log

### 2026-12-27

- state: ready → done (claude-code): fixed in kernel eb53456c
- fixed: job fix-yglr7, kernel eb53456c (dsm: doc create --attach honours -n, --from, --replace and --commit)
  Reproduced in a temp HOME: -n wrote the skeleton; --from with --replace refused (73). Now an
  attachment is written as a document is: -n writes nothing (73 as the write; --json id, path,
  type, exists, url), --from merges its front matter (type, date, the description given),
  --replace writes over (--from's), --commit commits with Dsm-Item: <id>; --type, --name, --unit,
  --items refused. Test in packages/dsm/tests/docs.bats (fails before, passes after).
  docs.bats + commands.bats: 1..24, all ok (main's own runs show an intermittent unrelated fail
  under load, a different test each run); ownership, layering, calls: rc 0; anfs tool validate:
  the same rows as main. ff-merged to kernel main, anfs/dsm reinstalled. Not pushed.
  By the coordinator's agent, 2026-12-27.
