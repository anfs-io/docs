---
type: item
id: anfs-363i6
title: "anfs validate warns on the run's own variables (ANFS_SCOPE_RUN, ANFS_ACTOR) as unknown settings"
kind: bug
state: draft
unit: cli
alias: [bean]
created: 2026-12-29
generated: {by: claude, at: "2026-12-29T06:24:32+08:00"}
---

# anfs validate warns on the run's own variables (ANFS_SCOPE_RUN, ANFS_ACTOR) as unknown settings

After the renames (pug, anfs-5q0ek), `anfs validate` warns on names that are not settings at all:

- `ANFS_SCOPE_RUN config.declared warn: set by the environment, and no setting of anfs`: `cli_dispatch` exports it for the run, so validate warns about its own run's variable. It is in `anfs_conf_env_only` (kernel AGENTS.md, Settings).
- `ANFS_ACTOR config.declared warn`: the session's actor, the new name of AGM_AGENT, DSM_AGENT and DSM_SESSION (renames.tsv), exported by the harness hook into every shell. An identity of the run, not a setting.
- `ANFS_LIB config.env warn: set by the environment, over anfs's files`: check who sets it here; if it is the launcher's own, the same.

Fix: `config.declared` and `config.env` skip what `anfs_conf_env_only` names and the run's variables (ANFS_ACTOR, ANFS_SCOPE_RUN, ANFS_JOB*), with a test in core's validate suite (temp HOME). The rows still warn for a real unknown name.
