---
type: item
id: anfs-y5g4
title: "Contracts and consumers: what a definition publishes, who uses it (a catalog 'used by')"
kind: plan
state: draft
unit: catalog
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T21:35:13+08:00"}
---

# Contracts and consumers: what a definition publishes, who uses it (a catalog 'used by')

The person, 2026-12-17: tools now have consumers across layers and orgs (stack's authentik
`bind` is used by cnfs's `cnfs seed` and soon the cim lab; ctm will call `cim network leg`). Like
GitHub's "Used by" and OpenAPI for a REST app, the catalog should formally track **what a
definition publishes (its contract)** and **who consumes it**. Not in chorus: in the catalog,
beside the definition.

Starting points (to verify in the proposal):
- **Consumers are mostly declared already**, so "used by" is a reverse query over manifests (how
  GitHub does it, from dependency manifests): ppm `depends:`, pcm `depends:`,
  `x-pcm.depends_on`, `requires:`, `plugins:`, pmm `from:`, `installer:`, provisioners, stacks'
  lists, `meta.rpc`, `meta.ui.plugin`. Not declared: callers in code (cnfs's script runs
  `pcm bind authentik ... user=`; ctm calling `cim network leg`).
- **Contracts are undeclared**: hook keys (bind's `slug=`, `user=`), what it exports
  (`PCM_AUTHENTIK_ISSUER`), CLI verbs and `--json` keys (today prose tables in AGENTS.md),
  provisioner/installer verbs and variables, meta keys. cnfs detects authentik's `user=` by
  grepping the hook's header comment: the case for a declared, versioned contract and feature
  check.
- Precedent: wsm's `space.schema.yml` (JSON Schema, one declaration rendered twice); pcm's
  `requires:` ranges (a consumer states what versions it supports); `anfs interaction` (agents/07:
  a contract between layers shaped from real cases).
