---
type: item
id: anfs-363i6
title: "anfs validate warns on the run's own variables (ANFS_SCOPE_RUN, ANFS_ACTOR) as unknown settings"
kind: bug
state: done
unit_id: 88snwjneq8
name: sunbeam
created_at: "2026-12-29T06:24:40+08:00"
closed_at: "2026-12-29T06:40:19+08:00"
generated: {by: claude, at: "2026-12-29T06:24:32+08:00"}
---

# anfs validate warns on the run's own variables (ANFS_SCOPE_RUN, ANFS_ACTOR) as unknown settings

After the renames (pug, anfs-5q0ek), `anfs validate` warns on names that are not settings at all:

- `ANFS_SCOPE_RUN config.declared warn: set by the environment, and no setting of anfs`: `cli_dispatch` exports it for the run, so validate warns about its own run's variable. It is in `anfs_conf_env_only` (kernel AGENTS.md, Settings).
- `ANFS_ACTOR config.declared warn`: the session's actor, the new name of AGM_AGENT, DSM_AGENT and DSM_SESSION (renames.tsv), exported by the harness hook into every shell. An identity of the run, not a setting.
- `ANFS_LIB config.env warn: set by the environment, over anfs's files`: check who sets it here; if it is the launcher's own, the same.

Fix: `config.declared` and `config.env` skip what `anfs_conf_env_only` names and the run's variables (ANFS_ACTOR, ANFS_SCOPE_RUN, ANFS_JOB*), with a test in core's validate suite (temp HOME). The rows still warn for a real unknown name.

## Log

### 2026-12-29

- state: draft → done (claude)
- fixed: job bean, kernel 520008cf
  Cause: _anfs_validate_config read Context/Internal names from the linked anfs.env only (the person's rjayroach/core copy lacks core's blocks), never asked anfs_conf_env_only, and warned config.env on ANFS_LIB though anfs shell init exports anfs.local.env's own value. Fix: names from every layer's file (_CF_LF), env-only names skipped, config.env only when the environment's value differs from the files' (anfs_conf_value). Test: config.bats 'layers: config validate ... (anfs-363i6)', failed before, passes. config.bats 22/23 (17 fails on main too), validate.bats all ok, ownership/layering/calls ok, anfs tool validate anfs: only 'no tests/*.bats' (also on main). Live anfs validate: no config rows. claude, 2026-12-29.
