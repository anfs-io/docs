---
type: item
id: anfs-f63jl
title: "pim deployment cd: go to a deployment's directory, or the active space's"
kind: task
state: done
repo_names: [extensions]
created_at: "2026-12-31T05:30:12+08:00"
closed_at: "2026-12-31T05:30:12+08:00"
generated: {by: claude, at: "2026-12-31T05:30:12+08:00"}
---

# pim deployment cd: go to a deployment's directory, or the active space's

The person (2026-12-31): `pim deployment cd roteoh/technical/workspace` gave "unknown command 'deployment cd'".

Built (extensions c33cfe7, pim 0.3.1): `pim deployment path|cd [<deployment>]`: deployments/ in the deployment's repository, by address or name, completed from the list; none: the active space's (`--space` names another), else where a new one goes (`wsm repo find deployments --write`, anfs-bk7mp's direction). The cd is core's shell function through the path, as blueprint cd and target cd. Test in packages/pim/tests/pim.bats.
