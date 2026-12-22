---
type: item
id: anfs-cgaui
title: "A --commit flag for every tool that writes into a source"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T05:54:54+08:00"}
---

# A --commit flag for every tool that writes into a source

The person (2026-12-23), after `wsm new marketing` said "commit it in ~/.local/share/anfs/sources/
anfs/anfs": should `wsm new` have a flag that commits? Some tools create a lot of things; a flag
to commit could be handy across them.

Claude (proposed, not decided): yes, as a convention of every tool, not one tool's flag.
1. `--commit` in core's shared flags (cli.sh, beside `--json`), for every tool that writes into a
   source: `wsm new`, `wsm repo add`, pcm's and pmm's new resources, `anfs tool new`.
2. It commits only the tool's own paths (`git commit --only`), with a generated message
   (`wsm new anfs/marketing`); it never pushes (that stays the person's go).
3. A setting makes it the default: `ANFS_COMMIT=auto` in anfs.local.env.
4. No `-C`: most tools mean "change directory" by it (git, make, tar).
5. Part of the tool contract (anfs-x11ls): a tool that writes into a source declares it, and
   `anfs tool check` checks it offers `--commit`.
Precedent: dsm commits every change it makes.

**Decided:** (the person, 2026-12-23) all five, as proposed above.
