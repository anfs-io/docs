---
type: item
id: anfs-l2q6l
title: "Catalog vocabulary (g): definitions become resources, the resources kind becomes blueprints"
kind: plan
state: ready
unit: catalog
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T02:44:35+08:00"}
---

# Catalog vocabulary (g): definitions become resources, the resources kind becomes blueprints

**Decided:** the person, 2026-12-22: a source provides a catalog of resources. A resource is one
item in it (what was called a definition); every resource has a kind: package, container, skill,
space, machine, image, role, blueprint, stack. The kind once called `resources/` (things made
outside this host by OpenTofu/Terraform or Pulumi, anfs-mnbg) is `blueprints/`. This replaces the
2026-12-17 words (anfs-vkaq D1, anfs-r353): definition becomes resource, resources becomes
blueprints; source, catalog and kind stay. A clean cut (no aliases).

## Spec

Rename in current text, code and docs, across every governed repo (core, stack, anfs-dev, sdk,
homebrew-tap, runtime, website, infra) and the docs store:

1. "definition(s)" in the catalog sense becomes "resource(s)": prose, help text, AGENTS.md, skills,
   docs, the UI, function and variable names, test names. Not the other senses (a function
   definition, a compose service definition, an OpenRPC method definition): read each hit.
2. The `resources/` kind (design only, anfs-mnbg) becomes `blueprints/`; its items and the deploy
   unit say blueprints.
3. Open items' titles and current text follow (anfs-vkaq, anfs-tq2dn "The definition standard",
   anfs-ox8dn, anfs-s1gc3, anfs-esvxe, anfs-y5g4, anfs-ujoh1, anfs-mnbg, the catalog unit's
   vocabulary table). Done and dropped items, dated history and MIGRATION.md keep their words.
4. Watch for collisions: "resource" also appears in other senses (compose `deploy.resources`,
   Terraform resources inside a blueprint, OpenRPC, HTTP). Leave those.

## Done when

- `git grep -i definition` in each repo shows only the other senses (listed in the log);
- the named tests of each touched package pass; `dsm lint` is clean.
