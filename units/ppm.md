---
objective: ppm keeps what it installed current, not only present
status: plan 01 verified 2026-12-14 (ppm 0.5.0, herdr 0.3.0); plan 02 built 2026-12-14 (ppm 0.8.0)
---

# ppm

`ppm install` installs what is missing and never upgrades (`lib/ppm/platform.sh`). Until plan 01,
software a package brought in stayed at the version first installed until the person ran `brew
upgrade` themselves; `ppm upgrade` now brings it up to date.

## Plans

1. `01-upgrade` (verified 2026-12-14; core `ced0ad8`, stack `5c10762`) — `ppm upgrade
   [pkg...]`.
2. `02-software` (built 2026-12-14; core, ppm 0.8.0) — `ppm software list`, the software the
   installed packages bring in as a list; `ppm upgrade -n` is that list and `ppm list`, as tables
   (`--json`: `{packages, software}`), built on the same rows.
