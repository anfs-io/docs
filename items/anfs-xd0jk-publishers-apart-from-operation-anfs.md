---
type: item
id: anfs-xd0jk
title: "Publishers apart from operation: .anfs private, published package repos public, subscribed alone"
kind: plan
state: draft
unit_id: catalog
needs: person
tags: [security, opening-night]
name: talc
created_at: "2026-12-30T03:35:24+08:00"
generated: {by: claude, at: "2026-12-30T03:35:25+08:00"}
---

# Publishers apart from operation: .anfs private, published package repos public, subscribed alone

**Needs the person:** 

## Goal

An organisation's `.anfs` does two jobs today, in one `organization.yml`: its operation (its spaces and their repositories, policies, soon its fleet: private by nature) and its catalogue as a publisher (the package repositories it publishes: `kernel`, `extensions`; rws's cim if published: public, for anyone to install). Because both are in one file, a stranger can only install from a publisher by reading its `.anfs`, so every `.anfs` must be public.

**Decided:** (the person, 2026-12-30) the publisher is separate from the private repositories: an organisation's `.anfs` holds its own repositories (its spaces and theirs, its policies) and may be private (where a fleet's nodes are stored is badger's Q1, not decided here); a published package repository is public and stands alone, its packages named after their publisher (`rws/cim`), never needing the publisher's `.anfs`.

**Decided:** (the person, 2026-12-30, "tackle that ASAP") each organisation publishes what is its own from a public package repository of its own, apart from its `.anfs`: Roteoh owns gam and whatever comes for Google Workspace; rws owns cim and ctm (it holds their items already, so the code follows); rjayroach owns the end-user packages (nvim and the like); anfs keeps the system (`kernel`) and the stack (`extensions`), public too and special (the tool's layer brings them to every machine). anfs/technical then works only on what is anfs's.

**Decided:** (the person, 2026-12-30) the name is a standard: every organisation's public package repository is `<its GitHub owner>/anfs-extensions`, no dot prefix (the private one stays `.anfs`), so a publisher is onboarded almost automatically from its owner alone (as Homebrew's `homebrew-<tap>`). Q1's naming part is this; its updates and trust (signing, pinning) stay open.

## What is true now

- `kernel/docs/concepts/sources-and-the-catalog.md`: three layers, merged: the tool's (`machine.yml` inside the installed anfs: the organisation `anfs`, sources `kernel`, `extensions`), an organisation's (`organization.yml` at the top of its `.anfs`, linked as `~/.config/anfs/organizations/<org>.yml`: its sources, complete), this machine's (`~/.config/anfs/machine.yml`: its organisations, sources only it has, overrides).
- anfs's own public sources already come from the tool's layer, not from `anfs-io/.anfs`: that repository could go private without breaking an install (to check).
- A package's address names its organisation (`anfs/pcm`); an address never names a source.

## Open (for the person)

1. **The distribution method**: how a machine subscribes to a published repository without its publisher's `.anfs` (a tap-like `anfs source add <publisher>/<label> --origin <repo>`; a publisher's public catalogue file in the package repository itself; a registry or index of publishers; something else), and how its updates and trust (signing, pinning) work.
2. **Where it is configured**: this machine's layer (`machine.yml`), the fleet's node entry (badger), an organisation's operation (`.anfs`: "our machines subscribe to these"), or the tool's layer for anfs's own.

## Bears on

- kb17o (anfs-kb17o): cim moves to an rws repository: under this rule a public package repository of rws's, subscribed to by anyone as `rws/cim`.
- badger (anfs-gu7u9) Q1, where a fleet's nodes are stored: with `.anfs` private, option (a) (the owner's `.anfs`) loses its main objection (public infrastructure facts); a node hosting several organisations still argues for (b).
- rooster (anfs-e1qgw): "`fleet join` warns before writing into a public repo".
- Every organisation's `.anfs` going private: anfs-io, rws-io, cnfs-io, lgat-io, roteoh, rjayroach (each the owner's step, on GitHub).

## Log

### 2026-12-30

- Read against the repository scope rule (oboe, anfs-mh1cm, 2026-12-30): .anfs the organisation, sources definitions, a space's repository instances.
