---
type: item
id: anfs-30w1u
title: "anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says"
kind: bug
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-r43pk]
tags: [security, opening-night]
name: shelf
created_at: "2026-12-24T01:10:44+08:00"
generated: {by: claude-code, at: "2026-12-24T01:10:44+08:00"}
---

# anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says

From anfs-r43pk (2026-12-24): approvals (`merge`, `install`, `push`: `auto < person`) are policies
(kernel `distro/lib/anfs/policies`): a child space inherits them and may only tighten them. wsm
validate makes a looser one an error, but anfsd reads only each space's own `approvals:`, with no
cascade, so a child space that states none gets anfsd's default rather than its parent's, and a
looser one is not held to the stricter. Runtime: read approvals through the cascade (the layers
wsm and agm read), tighten-only by the policies file, with a test of a child space under a root's
`person`.

Asked (answered below):

1. An inherited tightening still asks: when a parent space's step goes from auto to person, each
   child space that inherits it now reads person, and the existing policy code (internal/land) asks
   the person to accept that change for each one, as for any change to a space's approvals:.
   Accept a tightening (and an inherited one) without asking, keeping the terminal's approval for
   a loosening only (Claude's recommendation: yes, a policy that only tightens needs no consent)?

## Log

2026-12-24 (Claude): built and merged (fast-forward), not pushed: kernel 773a8e77, runtime
30af2ab.
- The one cascade stays the kernel's: `wsm policy ls [SPEC]` (SPACE FIELD VALUE FROM DECLARED BY,
  `--json` adds id) merges lib/anfs/policies down the spaces from the root space with
  layers.sh's tighten; `wsm validate` shares it (`_policies_merged`, each space's layer read once).
  ~0.6 s for 13 spaces here.
- anfsd: Discover reads `wsm policy ls --json` once per rule load (internal/space/policies.go): a
  step a child space leaves out is its parent's, a looser one is not applied (the stricter stands, a
  warning in `anfsd rules`); an invalid own approvals: stays all person; wsm failing (an old wsm)
  leaves each space's own, with a warning. The policy in force is still the one the person
  accepted (internal/land, unchanged).
- lib/anfs/policies: approvals' steps are by anfsd, so `wsm validate` says a looser step as a
  warning (not applied), as the guard's level, no longer an error. The overview, wsm's README,
  help and schema, the runtime's README and AGENTS.md say it.
- Tests: wsm roles.bats (policy ls: a child space under a root's person, inherited, own, declared;
  validate's warning) and validate.bats, core layers.bats: 37 ok after the rebase; runtime
  internal/space (TestApplyPolicies, TestDiscoverPolicies) and cmd/anfsd's dispatch and inbox
  tests ok; `anfs tool check wsm`: no fail.
- Live only once anfsd is restarted on the new runtime (not done here); until then the running
  anfsd reads each space's own.
- Claude's choices: the list is every space with no SPEC (anfsd's need), not the directory scope;
  FIELD and DECLARED are columns.yml's words (stm's DECLARED); a space wsm names no row for keeps
  its own steps (approvals is then no policy there).

**Decided:** (the person, 2026-12-25) as recommended: a tightening, inherited or not, is accepted without asking; only a loosening asks at a terminal.

2026-12-24 (Claude): the decision built and merged (fast-forward), not pushed: runtime `706670b`,
kernel `87e00063` (AGENTS.md).
- internal/space: `Approvals.Tightens` (no step `auto` that the policy in force has `person`).
  internal/land's comparePolicy: a tightening (the space's own, inherited through `wsm policy ls`,
  or an invalid approvals: read as all person) is in force at once, `by: anfsd (a tightening: no
  consent needed)`, logged, a pending request superseded; a loosening, or a change that loosens
  any step, is requested as before (terminal). README and AGENTS.md say it.
- Tests: `go test ./internal/land/... ./internal/space/... ./internal/supervise/ ./cmd/anfsd/`
  ok (TestPolicy's invalid case now in force without asking; new TestPolicyTightening: own,
  inherited, a loosening then a tightening superseding it, mixed; TestTightens). The runtime's
  layering hits are main's 7, none in these files.
- Live: rebuild anfsd from runtime main into `~/.local/share/anfsd/dev/anfsd`, then `anfs bus
  restart anfsd` (the person's); not done here.
