---
type: item
id: anfs-edgwk
title: "Retire the relocation: rename.sh, source update's flat move, the keepers' __relocate"
kind: idea
state: draft
unit_id: mgjj62c0y0
needs: person
name: railway
created_at: "2026-12-24T18:01:31+08:00"
generated: {by: claude-code, at: "2026-12-24T18:00:49+08:00"}
---

# Retire the relocation: rename.sh, source update's flat move, the keepers' __relocate

## Spec

Found removing `anfs organization migrate` (anfs-3q9b4, kernel 9a458b5). The relocation engine
(kernel `distro/lib/anfs/rename.sh`, 493 lines; `distro/lib/ppm/relocate.sh`; `psm __relocate`
and `pmm __relocate`; `source update`'s and its plan's move of a flat checkout
`sources/<org>` to `sources/<org>/anfs`, `_rename_libs` in `distro/bin/anfs`) moves a checkout
from before the organisations. Migrate was its main caller and held its tests (the flat
checkouts moving with every record and link): those went with it, so the engine now runs only
from `source update`'s flat-checkout case, with no test of the whole move. The decision on
anfs-3q9b4 says no machine is migrated again (the Mac is done; the others are installed clean).

**Needs the person:** retire the relocation too (the engine, the keepers' `__relocate`, the flat
move in `source update`, their tests and docs), or keep it for a later move of a source (no
command but that flat move runs it; anfs-3p0x built it). Rec: retire it; a source that ever moves
again is cloned again, as the clean installs do.
