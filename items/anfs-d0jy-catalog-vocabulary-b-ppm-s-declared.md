---
type: item
id: anfs-d0jy
title: "Catalog vocabulary (b): ppm's declared resources renamed (code, tests, docs)"
kind: plan
state: draft
unit: ppm
after: [anfs-r353]
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T17:41:12+08:00"}
---

# Catalog vocabulary (b): ppm's declared resources renamed (code, tests, docs)

## Spec

ppm's "Declared Resources" get the name the person picks (anfs-vkaq, Needs the person 1; recommended "extension keys"): `ppm_resource_<key>`, `meta_add_resource`/`meta_resources`, the tracker's `resources:`, tests and AGENTS.md renamed, the old handler names and tracker key still read for one release.

**Decided:** the person, 2026-12-17: remove the mechanism (ppm_resource_<key> handlers, the tracker's `resources:` from them, ppm show's lines, docs), not rename it: no package uses it. Confirm none in any source first.
