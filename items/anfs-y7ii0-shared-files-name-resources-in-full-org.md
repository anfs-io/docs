---
type: item
id: anfs-y7ii0
title: "Shared files name resources in full (<org>/<name>); bare names are for typing only"
kind: plan
state: ready
unit: config
after: [anfs-25m4x]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T12:00:19+08:00"}
---

# Shared files name resources in full (<org>/<name>); bare names are for typing only

From Claude's review of the addressing design (2026-12-22, gap 1); the person: soon, right after
anfs-25m4x.

A bare name resolves by the machine's organisation priorities, so a shared file that writes one
means different things on different machines: lgat's package with `depends: [postgres]` gets
rjayroach's postgres on one machine and anfs's on another.

1. In every file that is shared (a package's `depends:`, a container's `x-pcm.depends_on`, a stack's
   members, space.yml, a skill's references), a resource is named in full: `<org>/<name>`.
2. A same-organisation shorthand, so an org's own files stay short: proposed `./<name>` (or a bare
   name meaning "this organisation's"; to decide), never "whatever this machine resolves".
3. Bare names stay for what a person types (`ppm install postgres`, `pcm up postgres`).
4. Lint and the tools refuse a bare name in a shared file, naming the full one each candidate would
   be; a one-time rewrite of the existing files (most are already `anfs/<name>` after anfs-25m4x).

Open: the shorthand's form (question 2).
