---
type: item
id: anfs-anre3
title: "Bring every org's .anfs up to date (README, AGENTS.md, sources.yml) after anfs-25m4x; push"
kind: task
state: done
unit_id: v2w88ouq21
blocked_by_ids: [anfs-25m4x]
created_at: "2026-12-22T10:10:07+08:00"
closed_at: "2026-12-22T15:15:02+08:00"
generated: {by: claude-code, at: "2026-12-22T10:09:59+08:00"}
---

# Bring every org's .anfs up to date (README, AGENTS.md, sources.yml) after anfs-25m4x; push

Every organisation's repo is now `<org>/.anfs` (the person renamed them and repointed the clones,
2026-12-22): anfs-io (label anfs), rjayroach, lgat-io (lgat), cnfs-io (cnfs), rws-io (rws), maxcole
(roteoh), donwunder33 (empty; `anfs src new`, anfs-fdmwe).

For each: review its README, `AGENTS.md` and `sources.yml` against the design as built (anfs-25m4x,
anfs-pydub): the declaration lists `.anfs` first, then the org's other source repos; README and
`AGENTS.md` describe the repo as the org's `.anfs` (placeholder where there is nothing yet). Commit
in each repo and push.

**Decided:** for this change, the agent writes and pushes in every one of these repos, cnfs-io's and
rws-io's included, which the standing rules otherwise leave to their own agents (the person,
2026-12-22).

## Log

### 2026-12-22

- state: ready → done (claude-code)
