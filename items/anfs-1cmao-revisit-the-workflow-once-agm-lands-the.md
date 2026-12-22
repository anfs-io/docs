---
type: item
id: anfs-1cmao
title: "Revisit the workflow once agm lands: the guard, skip, reports, the skill"
kind: idea
state: draft
unit: chorus
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T04:45:40+08:00"}
---

# Revisit the workflow once agm lands: the guard, skip, reports, the skill

The person (2026-12-23): with agm (anfs-1msga) taking the harness layer and the agent tooling,
and "chorus" reserved for future use, what is left of chorus is the workflow: the guard on
governed repos' default branches, `chorus skip`, the session brief, the reports and their timer,
the chorus skill, the trailer method. Revisit it once agm lands: it will be clearer where each
piece goes; perhaps into the reports, into dsm, into agm's hooks, or simply configurable
policies; hopefully spread into existing tools rather than a package of its own.
Related: units/chorus.md (decisions 14, 16, 20), anfs-hgiui (the split of 2026-12-20).

## The space page's Agents section (2026-12-23)

The person, looking at anfs/marketing's page (old paths): is the Guard section (chorus's ui plugin,
extensions/packages/chorus/ui/views/guard_section.rb) being ported to agm? Should it rather be an
"Agents" section, with Guard under it, so agents' related assets have a place in the ui as agents
grow?
Claude: not ported by agm (agm took `anfs agent`: runs, rules, dispatch); the guard is this item's.
Proposed, not decided:
1. A space page's Agents section with subsections: Coordinator (own, inherited from an ancestor,
   or none, with its layer: the cascade library), Running (agm's agents here: up/down, budget,
   spend), Guard (level, repos covered, skips: a policy on what agents may do), Rules (what
   dispatches here).
2. The ui's plugin contract grows: a plugin contributes a subsection into a named section (agm and
   chorus into Agents; later cxm under Records), instead of each adding a top-level section.
3. The guard says "inherited from anfs" as plainly as the docs store row does.

**Decided:** (the person, 2026-12-23) chorus is split up:
1. The guard goes to agm: an agent policy in each space's space.yml, in the same cascade as the
   coordinator (organisation, ancestors, space); `chorus skip` becomes an agm command, still the
   person's alone.
2. Reports go to rsm, beside cxm.
3. The brief goes to cxm's CONTEXT.md (anfs-rcld0).
4. The chorus skill's content goes to the agm and dsm skills.
5. chorus is left empty, its name reserved.
Started at once, on agm as merged.
