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

## Log

### 2026-12-30

- cnfs/technical (report 638bd67f): wsm skill install takes no single skill, so relinking one moved skill reinstalls every third-party skill repository of the space; and a moved source: entry is not linked until wsm repo install. Wanted: wsm skill install <space>/<skill>.
- roteoh/technical (note 36b1a78e): after the person's move of roteoh's repositories (roteoh-docs renamed docs), dsm.stores.docs still named roteoh-docs and the store was lost (ui: no store found); wsm validate passed with dsm.stores naming a repository no longer in repositories. Wanted: wsm validate fails a dsm.stores entry naming no declared repository.
- roteoh/technical (note 9af40340): dsm.stores.<name> resolves by the repository's name (from its url: roteoh-docs), not its path:, so 'docs: docs' works only when they match; dsm store show said only 'no space's dsm.stores names it'. Wanted: resolve by path too, or say the name it expected.
- Two more gaps (roteoh/technical, note 8a1323d4): no command adds a package's block to an existing space's space.yml (wsm section list refuses 'already a space'; a hand edit of the source space.yml is the only way), and no command makes an empty repository a document store (wsm repo show --new writes .anfs/id; .anfs/store.yml, index.md and README by hand). Wanted: wsm section add <space> <package>, dsm store create <repo> --prefix P.
