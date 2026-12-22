---
type: item
id: anfs-01amm
title: "Space sections: wsm new calls each tool's contributor for its section of space.yml (-i asks)"
kind: task
state: draft
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T07:45:14+08:00"}
---

# Space sections: wsm new calls each tool's contributor for its section of space.yml (-i asks)

Proposed by Claude and agreed by the person (2026-12-22/23, in conversation; the person said yes
to points 2 to 6, and on 2026-12-23: "have it written up and built"):
1. A contract, "space sections": a tool that owns a section of space.yml registers a contributor
   (dsm: stores:; psm or wsm's skill side: skills:; wsm: mcp: (agent-neutral, handed to each
   harness's adapter); agm: agents: (hooks, coordinator); cxm: context:).
2. `wsm new <space>` creates the space (space.yml in the source, linked in), then calls each
   registered contributor in turn.
3. Each contributor asks its own questions under `-i` (dsm: its own docs store or the parent's;
   psm: which skills, offering its search; ...) and returns its section.
4. Without `-i`, each uses its defaults, from the cascade (machine defaults, organisation,
   ancestors; lib/anfs/layers.sh, anfs-5pzvj), so `wsm new marketing` just works with no questions.
5. wsm merges the sections, validates against the schema, writes the file once, and prints what
   it wrote and from which tool (silently by default, -v narrates: the quiet convention).
6. The same contributors drive the ui's wizard (anfs-5993) and config forms (anfs-18cb) over RPC:
   CLI first, ui on top.
The context file: decided since (anfs-rcld0): CONTEXT.md written by cxm beside space.yml;
`wsm new -i` may ask what the space is about as cxm's contributor's question.
The kernel defines the contract; wsm never names the tools (layering rule). Related: anfs-x11ls
(the kinds register: contributors declared the same way, in package.yml's meta), anfs-1msga
(agents: hooks), anfs-xt1ee (scoping).
