---
type: item
id: anfs-ne9ln
title: "A help sweep ran a bare agm resume: a command that changes the machine ran without asking"
kind: bug
state: draft
unit_id: 4oxn1ouk65
tags: [security, opening-night]
name: cobalt
created_at: "2026-12-24T00:50:06+08:00"
generated: {by: claude-code, at: "2026-12-24T00:50:06+08:00"}
---

# A help sweep ran a bare agm resume: a command that changes the machine ran without asking

Found 2026-12-24 by the merge of anfs-c1d9b: this Mac's dispatch, paused by the person by hand
since 2026-12-16 (a standing rule: only the person resumes it), was not paused. A help sweep ran
a bare `agm resume` on 2026-12-23 at 09:52 (meaning `agm resume -h`). No run started meanwhile
(`agm run list` empty). The coordinator restored the pause on 2026-12-24 with its reason.

Two causes:

1. A sweep that checks help ran a command without `-h`: find which (an agent's sweep, or a tool
   such as `anfs tool validate`'s help levels) and make it never run a command bare.
2. `agm resume` undoes the person's pause without asking. A pause made by hand (`By:
   shell:<user>`) is the person's: `agm resume` asks at a terminal, and refuses without one unless
   `-y`, saying who paused it and why. The same for any command that undoes a state the person
   set (the anfs-tool skill's rule on the person's changes).
