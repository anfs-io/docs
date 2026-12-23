---
type: item
id: anfs-7lsa5
title: "wsm on entering a space completes it: on_enter auto, ask or off, a setting that cascades"
kind: plan
state: ready
unit: wsm-spaces
after: [anfs-46eb9]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T03:45:14+08:00"}
---

# wsm on entering a space completes it: on_enter auto, ask or off, a setting that cascades

**Decided:** (the person, 2026-12-24) as the guard reads space.yml live, wsm completes a space when
it is entered (`wsm cd`, `wsm run` in or into a space, a session's start through agm's start hook):
what `wsm ls` would call incomplete or stale is done then, by `wsm install`'s own code scoped to
that space. A setting (it inherits; any space may change it): `wsm: {on_enter: auto | ask | off}`.
`auto`, not "fix": an incomplete space is not a broken one.

- `auto`: does all of it and says what it did ("cloned rws-io/infra").
- `ask`: links (skills, sources, the space's files) silently; asks at a terminal before a clone or
  a change to a harness's settings (the coordinator's setup), showing it; with no terminal (an
  agent's start) does the links and names the rest in its brief.
- `off`: nothing (today's behaviour); `wsm ls` shows it.
- Each completion logs an event with what it did; the cascade as every setting (the machine's
  default, the root space, a subspace, the machine's override). Never touches the person's data:
  it only adds what is missing or re-applies what changed.

**Decided:** (the person, 2026-12-24) the default is `ask`.

## Log

### 2026-12-24

- state: draft → ready (claude-code)
