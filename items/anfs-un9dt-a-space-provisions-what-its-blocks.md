---
type: item
id: anfs-un9dt
title: "A space provisions what its blocks declare: owners apply and remove, record who asked, prune orphans"
kind: plan
state: ready
unit_id: wsm-spaces
created_at: "2026-12-24T12:43:30+08:00"
generated: {by: claude-code, at: "2026-12-24T12:43:30+08:00"}
blocked_by_ids: [anfs-98gdy, anfs-gptfs]
name: igloo
---

# A space provisions what its blocks declare: owners apply and remove, record who asked, prune orphans

**Decided:** (the person, 2026-12-25) no tool of its own: what a space needs from shared infrastructure is declared in its space.yml, in the blocks of the packages that provide it (anfs-98gdy's shape). The case: LGAT's space holds a Rails backend and a Solana backend, and declares under each tool what they need: `pcm:` its containers, `telemetry:` GlitchTip and Grafana for both apps, and so on. Installing or running the space provisions it; removing it deprovisions; and a month later the space says what it has provisioned.

The design:
1. The sections contract (anfs-g2buy Q7, anfs-98gdy Q4: a package declares its block and ships its schema; `section_default|questions|value|validate`) gains `apply` and `remove`: each block's package provisions and takes down its part, each with `-n` and the plan in the standard rows (anfs-gptfs's action output).
2. Each owner records who asked, the space (or package) a resource was provisioned for, so `<tool> <kind> list --space <space>` lists them and `wsm show <space>` gathers what every owner holds for it.
3. wsm's lifecycle composes them: installing or running a space applies each block through its package; removing or retiring it removes them; all shown first and reversible.
4. `prune` is a standard action of every tool (anfs-gptfs): it removes what the tool provisioned for a space or package that no longer exists or no longer declares it; `anfs prune -n` composes every tool's into one plan.
5. Awareness by declaration: wsm asks ppm who declares each block (`ppm ls --all --meta`, the kinds register); a block whose package is not installed is a warning and is skipped (anfs-98gdy Q4).
6. The boundary: a space's resources on the person's machines and shared services; real infrastructure (cloud, networks, VMs at scale) is cim's (tofu), and later RWS's.
7. `anfs sweep` (the developer package, anfs-lgdqk) stays for debris no owner knows about.

Links: anfs-98gdy (the blocks, the `telemetry:` block), anfs-xakrh (errors, telemetry and alerts: the first case), anfs-gptfs (`prune` and the action output), anfs-lgdqk (sweep).

Asked (answered below):

1. The words: "provision" and "deprovision" become glossary terms (the developers' and the consumers': what a space's blocks do on install and remove), or we say "install" and "remove" a space and need no new word? Recommended: no new word; install and remove a space, since the commands are wsm's install and remove and "provision" would be a second word for the same act (to settle in the glossary grilling, anfs-wro23).

**Decided:** (the person, 2026-12-25, anfs-wro23 Q27) no new word: install and remove a space; its blocks' packages apply and remove their parts.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
