---
type: item
id: anfs-8tphd
title: "Consumers' files: item ids in image READMEs, a stale skill key, records' lines, 0-51 unreached"
kind: task
state: ready
unit_id: docs-cleanup
name: tumbler
created_at: "2026-12-24T18:20:21+08:00"
generated: {by: claude-code, at: "2026-12-24T18:20:07+08:00"}
---

# Consumers' files: item ids in image READMEs, a stale skill key, records' lines, 0-51 unreached

Found while writing kernel's consumers' docs (anfs-6uzof, kernel@eb75bc52).

- [ ] Item ids in consumers' files: `images/debian-13/README.md:20`, `images/fedora-44/README.md:17`,
      `images/debian-13-netinst/README.md:5`, `images/fedora-44-netinst/README.md:6`,
      `images/debian-13/image.yml:3`, `images/fedora-44/image.yml:2` cite the machines unit's plan 09 by its path.
- [ ] The `pmm-images` skill (`SKILL.md:102`) writes `machine: profile: medium`; pmm's resource
      topic (`topics.sh`) says `profile:` became `size:`.
- [ ] `pmm image list` shows no TESTED column without `--columns` or `--json`.
- [ ] Kernel AGENTS.md:369 says spaces, containers and machines keep `before:`; `stacks.sh:15`
      dropped spaces. AGENTS.md:412 lists `space:<id>` claims as built; `record.sh:18` says not,
      and wsm passes no `--by`. `record.sh:13-21` leaves out pcm's `container:` label (built);
      `record.sh:24` says "asked by" where AGENTS.md:413 and `ppm show` say "requested by";
      `distro/bin/ppm:144` gives `--by onboard` as an example, `record.sh:20` says onboard is not
      built.
- [ ] `docs/releases/0-51.md` is reached from no page of `docs/README.md`: the ui's
      `help_contents_test.rb` ("reaches every document of core's docs/") fails on main. Add it
      to What's new (curated as 0-50 is), or keep vrm's raw notes out of `docs/`.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
