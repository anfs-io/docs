---
type: document
kind: note
id: 2u8zc245ib
name: multi-machine
title: "Several machines, several agents, the same projects (2026-12-15)"
created_at: "2026-12-15T11:22:38+08:00"
---

# Several machines, several agents, the same projects (2026-12-15)

Asked by the person after cnfs's histories split: this Mac's checkout had four commits on `main`,
never pushed (rails 0.1.5-0.1.8), while another machine's agent pushed three to GitHub's `main`
(a November restyle, its `ci` change); a `git pull` stopped in a rebase conflict. Reconciled by a
merge (cnfs 7c35fd9, rails 0.1.9; `records/irwp9fu1w4-cnfs-review.md`).

## The problem is four problems

| Layer | What goes wrong | The proven answer |
|---|---|---|
| Code | two machines commit to one branch | git with one shared remote; nobody commits to `main` of a shared repo in a live checkout; a branch per machine or job, pushed early; merged in one place (a PR or a merge queue) |
| Who is on what | two agents take the same work | a shared tracker with claims: GitHub issues or draft PRs, or a git-backed tracker made for agents (beads: deferred, `records/mwuwe6que9-chorus.md` decision 17) |
| Messages | "done", "blocked", "who holds this?" | a shared bus: anfs's NATS on each host joined by leaf nodes over the tailnet is one bus; JetStream's key-value store (TTL, compare-and-set) gives leases across machines. anfs's leases today (`wsm lease`, `lib/anfs/lease.sh`) are files in STATE: one machine only |
| Seeing and driving | where are my agents, what are they doing | herdr-core and herdr mobile over Tailscale (`records/orf2d5ge60-remote-agents.md`) |

**herdr** (`records/sn52t8b51p-herdr-eval.md`) is the fourth row: herdr-core runs agents on other machines over
SSH (`hc machine add`, `hc run --on`), herdr mobile drives them. It has no work items, claims or
durable log; agents talk by writing into each other's terminals. A cockpit, not a coordinator: it
would not have seen the cnfs split coming.

## The rule, now (no tooling needed)

For a repo more than one machine changes (core, stack, cnfs, the person's own source; anfs-dev's
docs while agents on two machines write them):

1. **Never commit to `main` in a live source checkout** on a machine other agents also push from:
   work on a branch (a job), push the branch, merge in one place.
2. **Update before working**: `anfs src update` (pulls every source) at the start of a session.
3. **Push promptly** once merged: a merge left unpushed for days is the next split.
4. **Tools and their callers move together**: a change to an anfs tool that another source calls
   (pcm and cnfs: `records/irwp9fu1w4-cnfs-review.md`'s rule) is pushed in the same step as the caller, and the
   other machine updates both together.

Today (2026-12-15) core, stack, anfs-dev, docs and cnfs are all ahead of their remotes: the push
waits for the person (BACKLOG).

## Where it goes: agm

It fits the revision (`records/mwuwe6que9-chorus.md`, decisions 12-19): jobs (`agm work`) become branches
pushed to the remote with a claim every machine sees; agm, the agent layer on the bus,
publishes "claimed", "done", "blocked"; the bus spans machines by NATS leaf nodes over the tailnet
(tsm makes the network), claims are JetStream KV leases; herdr stays the cockpit, agm the
coordinator behind it. Open question 8 there.
