---
type: item
id: anfs-tm7e
title: "A pmm-machines skill: define and run VMs (pmm.yml), beside pmm-images"
kind: idea
state: draft
unit_id: vyc5p2ov6a
name: skating
created_at: "2026-12-17T10:27:08+08:00"
generated: {by: claude-code, at: "2026-12-17T10:26:14+08:00"}
---

# A pmm-machines skill: define and run VMs (pmm.yml), beside pmm-images

The person, 2026-12-17: "pmm skill to create VMs"

## What it means today

Core's `pmm-images` skill (`core/skills/pmm-images/SKILL.md`) covers image resources
(`machines/images/<name>/`: image.yml, answer file, provision steps, test.sh) and a machine's
first boot (`user_data:`), not machines. A machine is defined in a `pmm.yml` (found upwards from
the directory, `pmm init` writes one) or a source's `machines/<name>/machine.yml`
([anfs-j9p7](anfs-j9p7-a-vm-per-organization-stack-ships-images.md)), with `size:`, networks,
volumes and ports in Compose's terms ([records/vyc5p2ov6a-machines.md](vyc5p2ov6a-machines.md) plan 07), run with
`pmm up`, `ps`, `shell`, `snapshot`, `reset`. No skill teaches that. This is a second skill in
core, `pmm-machines`, as pcm-containers is pcm's: pick or build the image (hand off to
pmm-images), write the resource, `pmm validate`, `pmm up`, check it.

## Depends on

- the machine file as it is: [records/vyc5p2ov6a-machines.md](vyc5p2ov6a-machines.md), [anfs-j9p7](anfs-j9p7-a-vm-per-organization-stack-ships-images.md)
- pmm not in the default install: [anfs-cbec](anfs-cbec-pmm-optional.md)

## Open questions

1. One skill (rename pmm-images to pmm, machines and images) or two that hand off to each other?
