---
type: item
id: anfs-pdmzq
title: "wsm: the active space, the one every list and repo command follows from the directory"
kind: plan
state: ready
tags: [christmas-2026]
alias: [nozzle]
created: 2026-12-25
generated: {by: claude-code, at: "2026-12-25T20:06:59+08:00"}
---

# wsm: the active space, the one every list and repo command follows from the directory

The person hit this in `~/.local/share/anfs/spaces/cnfs/technical/partitia` (the space
cnfs/technical, `ANFS_SCOPE=directory`):

```
$ wsm repo push -v
wsm: name the repositories to push, or --all for every one ahead of its upstream: cnfs/technical/docs, cnfs/technical/testbed, anfs/docs, anfs/runtime, anfs/events, anfs/sdk
$ wsm repo push -all
wsm: unknown option '-a'
```

**Decided:** (the person, 2026-12-25) when the current directory is inside a space, `wsm repo`
commands consider only that space's repositories (there: cnfs/technical's), not every space's.
Outside any space, all, as today.

**Decided:** (the person, 2026-12-25) a term, **active space**: the space whose context is active
(the one the current directory is in, or one named explicitly by a `--space` or space argument).
The consumers' glossary (kernel `docs/concepts/glossary.md`), the old words for it under Avoid and
carried through docs and help.

**Decided:** (the person, 2026-12-25) `wsm repo push --all` must work, and `-a` as its short form
(`-all` is not a form to support).

**Decided:** (the person, 2026-12-25) their question, to evaluate and build: should wsm have
library code so every subcommand is active-space aware? One shared function (the active space:
from an explicit argument, else the current directory, else none) used by every command that
lists or acts on several things; per command what the active space means; a way to widen the
scope from inside a space, by the REST grammar (anfs-gptfs).

**Decided:** (the person, via the coordinator, 2026-12-25) a bug in the same job: in cnfs, `wsm
repo ls` lists `cnfs/technical/anfs  dirty, unpushed` (the technical space's `{source: cnfs,
path: anfs}` entry, the cnfs source linked into the space), but `wsm repo push
cnfs/technical/anfs` says `no repository 'cnfs/technical/anfs' (wsm repo ls)`. Every id `repo
ls` prints resolves in every `repo` verb; for a source link, wsm pushes it itself or hands it to
`anfs source push`, and the message says what runs.

## Plan

- [ ] Reproduce `--all` and `-a` in a temp HOME with fakes.
- [ ] One function, the active space, in wsm; every list and every action on several things uses it.
- [ ] The widening flag.
- [ ] A source link's id in push and show.
- [ ] The glossary term and the rename through docs and help.
- [ ] Tests (scope.bats, manage.bats), ownership, layering, calls, `anfs tool validate wsm`.
- [ ] The SDK regenerated and the ui's and fleet-ui's copies vendored again, if the params change.
