---
type: item
id: anfs-03wcj
title: "wsm: create asks no repositories, repo push sets no upstream, roteoh/technical's doubled paths"
kind: bug
state: draft
unit_id: wsm-spaces
name: rainbow
created_at: "2026-12-30T04:54:54+08:00"
generated: {by: claude, at: "2026-12-30T04:54:55+08:00"}
---

# wsm: create asks no repositories, repo push sets no upstream, roteoh/technical's doubled paths

Found creating roteoh/operations (anfs-gu7u9, 2026-12-30): (1) `wsm create` has no question for a space's repositories, so the entry was added to space.yml by hand; (2) `wsm repo push` never sets an upstream, so a repository made before its remote existed has no wsm command for its first push (`git push -u origin main` by hand); (3) roteoh/technical's clones sit at technical/technical/<repo> because its space.yml paths start with technical/.
