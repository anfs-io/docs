---
objective: anfs-dev's docs say what is true now, and a session finds the current work without reading them whole
status: decided 2026-12-11 with the person; scope below, plans to write; after shell-frameworks
---

# docs-cleanup

Asked by the person 2026-12-11, after shell-frameworks. Run through chorus, as its second managed
unit. The review (`dev-process/README.md`, Thread 1) found the state this starts from.

## What is known to be wrong

- **Tracking stopped on 2026-10-24** while ~150 commits followed: agents/06 (the coordinator, its
  status line, leases, `anfs:`), 04a, the post-merge runner, ADR anfs-001 have plans or none and
  are not in the ROADMAP's state. Bring them in as units and plans with their status.
- **Unit statuses are prose** and several read `pending` for merged work (`machine-images`, `cli`,
  `dev-source`, `linker` in part).
- **`ROADMAP.md` is 28 KB** of prose with ticks, a units table and rules for agents that predate
  chorus; `ROADMAP-apps.md` beside it.
- **`BACKLOG.md` is 36 KB**: ideas and the bug reports `anfs report` files there, mixed.
- **Old names** (pre-merge sources, `pvm`, `psm-foundation`, `factory-*`): finished units left as
  written, unfinished ones updated; which are which is not marked.
- `AGENT-NATIVE*.md` at the top level, three files, 65 KB.
- `dev-process/` holds a handoff, three notes and two threads: what stays, what becomes units.

- Core's README opens with "makes a machine reproducible from git repositories". That is narrower
  than what anfs has become, and nothing states the whole idea in one place (below).

## Decisions

1. The shape follows from chorus's default format (`units/chorus.md` decision 3), as far as
   chorus 03 and 04 have settled it by then.
2. **The big idea is stated last** (with the person, 2026-12-12). It is the final plan, after the
   code, the tests and the docs have been streamlined and refactored, so it describes what is
   there and not what was meant. The draft below is the starting text.

## Draft: what anfs is (2026-12-12, to be finalized by the last plan)

It came out of the chorus work: anfs wraps agents and projects, and provides services. As written
with the person:

> anfs manages a host's whole development environment: its tools and dotfiles, its services
> (containers, VMs), its projects and spaces, its secrets, and the coding agents that work in all
> of them. Development becomes convention over configuration: you declare what a machine, a space
> or a project is, and anfs knows how the pieces fit.
>
> - **Declared, not configured.** A package says what its tool reads, a space says what it needs,
>   a project says who manages it. anfs does the wiring.
> - **It wraps, it doesn't replace.** anfs sits over each tool with the same conventions:
>   harnesses through drop-ins, 1Password through fnox and opm, project management through
>   chorus. Each stays swappable.
> - **The seams are contracts.** Bands, events, drop-in directories, `package.yml`'s `meta`. A new
>   tool joins by following one, not by changing core.
> - **Your repo wins; the machine is disposable.** These two ideas from the current README stay.

Where it goes:
- the core README's opening, replacing the narrow paragraph, as the pitch;
- one paragraph at the top of core's AGENTS.md, so agents choose by convention when they design
  something;
- the docs README points at both;
- `AGENT-NATIVE*.md` becomes the agents chapter of the idea rather than the whole of it.

## Plans

To write after shell-frameworks. The last plan is always "what anfs is" (decision 2).
