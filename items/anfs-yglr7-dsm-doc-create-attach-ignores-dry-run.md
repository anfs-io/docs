---
type: item
id: anfs-yglr7
title: "dsm doc create --attach ignores --dry-run, --from and --replace"
kind: bug
state: ready
unit: dsm
alias: [cyan]
created: 2026-12-27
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
