---
type: item
id: anfs-vtxz
title: "Partly done"
kind: idea
state: dropped
unit_id: g3hz3eprph
tags: [toolkit]
created_at: "2026-12-14T14:00:00+08:00"
closed_at: "2026-12-17T00:21:43+08:00"
---

# Partly done

**Partly done** (stack `42f2d43`: the first part; the agents are stopped, so bats no longer hangs and the second part is not needed): **stack cim's suite leaks ssh-agents and hangs bats** (part of the dev loop's test selection,
`../dev-process/README.md` Thread 2). The suite is Linux-only: on macOS it fails (`ip is required
(iproute2)`, `stat -c`). Its tests start `ssh-agent -a <tmp>/sites/<site>/agent.sock` and never
stop them. Each agent holds its test's output file (fd 4), so bats never exits. It has hung twice:
for an hour on 2026-12-11, and for about 10 minutes on 2026-12-12. The second time, the
shell-frameworks/02 build agent ran stack's whole suite, because its brief didn't point at the
working agreements, which say not to run cim. That was fixed by killing the agents by hand. The
fix has three parts:
- the tests kill their agents in `teardown` (`ssh-agent -k`, or kill the recorded pid);
- the agents start with their descriptors closed (`3>&- 4>&-`);
- the suite skips with a reason off Linux.

Test selection's per-suite platform and limit would have made either hang a quick skip or a named
failure.

- 2026-12-17: Moot: stack no longer has the cim package, so its suite cannot hang.

## Log

### 2026-12-17

- state: draft → dropped (claude-code)
