---
objective: ppm keeps what it installed current, not only present
status: plan 01 drafted 2026-12-14
---

# ppm

ppm installs what is missing and never upgrades (`lib/ppm/platform.sh`, "install what is missing,
never upgrade"): software a package brought in stays at the version first installed until the
person runs `brew upgrade` themselves.

## Plans

1. `01-upgrade` (draft, after cli/03 so it is built on the new output standard) — `ppm upgrade
   [pkg...]`.
