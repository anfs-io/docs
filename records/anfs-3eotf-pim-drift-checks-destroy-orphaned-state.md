---
type: item
id: anfs-3eotf
title: "pim: drift checks, destroy, orphaned state, import"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-w6lbp]
name: cobbler
created_at: "2026-12-22T17:15:20+08:00"
generated: {by: claude-code, at: "2026-12-22T17:14:59+08:00"}
---

# pim: drift checks, destroy, orphaned state, import

Deferred by the person (2026-12-22): to take up with fresh eyes. From the critical review in anfs-rdnl3 ("Critical review", numbered recommendations) and the first build's open questions in anfs-w6lbp. Nothing here is decided.

**Decided:** (the person, 2026-12-30, relayed by cnfs/technical: note 5cea34cc) destroy is taken up now, apart from drift checks, orphaned state and import (still deferred): `pim deployment destroy <deployment>`, `-n` showing what goes, a deployment's dependents respected (destroyed in reverse order, or refused while a dependent stands), the person's confirmation asked every time (damaging; an agent runs it only after the person's go, with `-y --confirm <its exact address>`, never a bare `-y`: Q2 below, replacing "an agent never runs it for real"). Why: cnfs writes a server blueprint of its own (cnfs-x33c), and a server that costs money needs a way to be removed. cnfs gets a note when it lands.

- Review 9: an anfsd rule runs `plan -detailed-exitcode` on a schedule, an event to the inbox; `pim destroy` in reverse order; a list of state with no deployment file; `import` blocks for what exists (the anfs.io zone).

## Plan (destroy, 2026-12-30)

Undo: the commit on extensions' main is reverted (`git revert <commit>`): `pim deployment destroy`
goes, `apply -n`'s record loses its `secrets:` list (unread by apply), blueprint.yml's `data:` key
is refused again. Nothing is migrated: a deployment's run folder keeps its shape. A real destroy is
never undone: it is the person's, confirmed every time (Q2), and an agent never runs it for real.

1. The verb is `destroy` (lib/anfs/verbs: apply's inverse, "take down what apply made; the
   definition stays"): the deployment's file stays, what it made goes. `remove` would take the
   definition away. `pim deployment destroy [-n] [-y --confirm <address>] [--include-data] <deployment>`.
2. The plan (`-n`, and before the question in a run): the run lock; the target's credentials and
   the sensitive inputs resolved (the names `apply -n` recorded); `tofu init`, then `tofu plan
   -destroy -out=destroy.tfplan` in the deployment's run folder; rows of THING CHANGE STATUS DETAIL:
   the deployment (`remove`), each resource the saved destroy plan deletes (`remove`, under it),
   each kept one (`keep`, Q3), each dependent that stands (Q1). Never applied: nothing to destroy.
3. Dependents (Q1, `PIM_DESTROY_DEPENDENTS`): a deployment whose input refers to this one's output,
   and that has state. `cascade`: they are destroyed first, the last dependent first (the reverse of
   `apply`'s order), each planned and shown, all named in the question. `refuse`: a refused row
   each, naming it and `pim deployment destroy <it>`.
4. Confirmation (Q2, `PIM_DESTROY_CONFIRM`): at a terminal, the plan, then the question naming the
   deployment and what goes; the answer is its address, typed. No terminal (or `--json`) and no
   `-y`: 77 after the plan. `name`: `-y` only with `--confirm <its exact address>` (anything else
   64). `terminal`: `-y` is refused (64), a person at a terminal only.
5. The run: `tofu apply destroy.tfplan`, each in order. Only after it succeeds is pim's state
   cleaned (the run folder but `logs/`: main.tf, tfvars, record, local state, outputs, plans,
   `.terraform`); a remote state's object is left to its backend (empty). A failure changes nothing
   of pim's (record, outputs, state as they were; the destroy plan removed), says the log and
   `pim deployment destroy <address>` to retry, and stops the rest (refused: "not destroyed").
6. Resources that hold data (Q3, `PIM_DESTROY_DATA`): a blueprint names them, per implementation,
   in blueprint.yml's `data: {<implementation>: {<resource address>: {description, disposable:
   true}}}`; one marked `disposable: true` goes with the rest. `keep`: the others are left out
   (`tofu plan -destroy -exclude=`), a `keep` row each in the plan and again after the run (they
   may go on costing money); the deployment's state stays with them in it (status `kept`;
   `--include-data` takes them too). `destroy`: like the rest.
7. The event: `deployment.destroyed` (anfs_event_log, at the deployment's space), per deployment.
8. Tests (fake resolver, the lab's built-in provider: no account, no network): the plan, the
   refusal and the cascade's order, the confirmation (77, -y without --confirm, the wrong name, a
   typed answer), a failed destroy leaving the state, the event, data kept. README, the
   pim-blueprints skill's deployment part. cnfs/technical gets a note.

**Decided:** (the person, 2026-12-30, via cnfs/technical: note dd552dc9) Q1 a: dependents
destroyed first, in reverse order, all shown by `-n` and named in the confirmation. Q2 b: a
person's terminal prompt, or an agent after the person's go with `-y --confirm <its exact
address>`, never a bare `-y`. Q3 b: what holds data kept unless the blueprint marks it disposable
or `--include-data` is given; what is kept listed by `-n` and again after the destroy (it can go on
costing money); how a blueprint marks a resource disposable documented (pim's README, the
pim-blueprints skill) for cnfs-x33c. Each is a switch in pim's destroy.sh, its other value tested.

## Log

### 2026-12-30

- Destroy built: pim 0.2.0, pim deployment destroy (extensions 2ee7d6e, merged, not pushed): -n the plan (dependents first, the last first; each resource; what is kept), the person's confirmation (address typed; no terminal 77; -y only with --confirm <exact address>), state cleaned only after tofu's destroy succeeds, deployment.destroyed; blueprint.yml data: with disposable, kept listed after the run too. Tests: pim.bats 34, 33 ok (12 fails on main too: its summary line); anfs tool validate pim: help-time warn only (main too). Drift checks, orphaned state and import stay deferred.
- Decided (the person, 2026-12-30, given in cnfs/technical: note dd552dc9): y all. Q1 a: dependents destroyed first, in reverse order, all shown by -n and named in the confirmation. Q2 b: an agent may run it after the person's go, with --confirm <the deployment's exact name>, never a bare -y. Q3 b: resources holding data kept unless the blueprint marks them disposable or --include-data; -n says what is kept.
