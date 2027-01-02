---
type: item
id: anfs-m1y4f
title: "Policy: what agents may do, at four layers (kernel, machine, organisation, space), with tests"
kind: plan
state: dropped
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-2l8z9]
created_at: "2026-12-22T14:58:34+08:00"
closed_at: "2026-12-23T03:20:25+08:00"
generated: {by: claude-code, at: "2026-12-22T14:58:25+08:00"}
---

# Policy: what agents may do, at four layers (kernel, machine, organisation, space), with tests

Today anfsd's `Denied` (runtime `go/internal/harness/harness.go`) is hard-coded: the commands a
dispatched agent may not run, handed to each harness as it can deny them (Claude Code's disallowed
tools and its sandbox, OpenCode's permissions; Antigravity and Pi only the footer's words). No
organisation or space can change it. The person, 2026-12-22: secure defaults, then overrides by the
machine, an organisation, a space, in a policy file like Tailscale's.

**Decided:** (the person, 2026-12-22)
1. It is called the policy: the key `policy:`, the same shape at every layer.
2. Layers: kernel's default (the secure baseline); the machine (`~/.config/anfs/machine.yml`, key
   `policy:`): the only layer that may loosen; an organisation (`policy:` in its `organization.yml`)
   and a space (`policy:` in its `space.yml`, owned by anfsd as `post_merge:` is): tighten, or
   loosen only within what the machine allows. Reason: an organisation's and a space's files come
   from cloned repos; if they could loosen, adding an organisation, or one commit to it, could turn
   the safeguards off.
3. YAML read as written (no compile step), checked against a schema, as `space.yml` is.
4. Tests in the policy from the start, as Tailscale's `tests:`: statements such as "an agent in
   lgat/spikes cannot run `git push origin main`", and a change at any layer that breaks one is
   refused.
5. Named groups, so a rule names "the commands that change sources" once.

Sketch (not decided in detail):
```yaml
policy:
  groups:
    source-changes: [anfs source add, anfs source remove, anfs source set, anfs source update,
                     anfs organization add, anfs organization remove, anfs organization set]
  agents:
    deny: [git push, gh, sudo, group:source-changes]
    allow: []          # the machine only: e.g. git push to a branch not the default
  tests:
    - agent: {space: lgat/spikes}
      cannot: [git push origin main, anfs organization add x y]
```

Commands: `anfs policy show [--json]` (the merged view, each value's layer as a comment, as
`anfs organization show`), `anfs policy check` (the schema and the tests). The ui shows a space's
policy: what an agent may and may not do there. Kernel defines the file and the merge; anfsd applies
it to each harness. With the GitHub App, the policy says which jobs get its token.

Until this lands, anfs-2l8z9 adds the source and organisation commands to `Denied`.

**Decided:** it ships with its page in core/docs (the person, 2026-12-22): core/docs has no page on
security at all yet. A Security page, for consumers: how anfs keeps agents in bounds (the policy and
its layers, what each harness can enforce and what it cannot, chorus's guard on default branches,
the toolkit API's read and write grants, secrets through fnox and never in files, the ui on the
tailnet only). Written through the docs skill (the docs audit's).

Scope (the person, 2026-12-22): the kernel side only; enforcing it in each harness is anfs-zu0n9.
Process (the person, 2026-12-22): the building agent makes the detailed recommendations itself and implements them on a branch; then an independent agent audits the branch with the ponytail-audit skill; the person and Claude review the audit before any merge.

## Recommended (Claude, the building agent, 2026-12-22)

Not decided: the building agent's recommendations, built on kernel branch m1y4f as written here, for
the audit and the person to accept or change. The code's statement of them is the header of
`distro/lib/anfs/policy.sh`; the consumers' is `docs/reference/policy.md`.

1. Files. The kernel's default is `distro/lib/anfs/policy.yml` and the schema
   `distro/lib/anfs/policy.schema.yml`, side by side, read from the installed toolkit as the default
   `machine.yml` is. Not beside `space.schema.yml`: that one is wsm's package's, and the kernel must
   read its own schema with no wsm installed. Same form (JSON Schema in YAML, the subset a bash
   reader takes). No environment variable overrides the default's path: an override is a way to
   loosen; tests use a copy of the library instead.
2. The schema: `groups: {<name>: [<command>...]}`, `agents: {deny: [...], allow: [...]}`, `tests:
   [{agent: {space: <org>/<path>}, can: [...], cannot: [...]}]`; every map closed (an unknown key
   refuses the layer). Actors other than agents (the GitHub App's jobs) are a key added later, which
   closed maps leave room for. A space's old-shape `policy:` keys (`guard`, `governs`, `notices`,
   `approvals`) are refused as gone, naming where each went.
3. The validator is a generic library, `distro/lib/anfs/schema.sh` (`anfs_schema_check`), on the same
   subset as wsm's `_schema_check`, plus `additionalProperties` as a schema, `propertyNames`,
   `minItems`. Reason: "read with a schema" should mean the schema file decides, not code beside it.
   wsm's reader and this one should become one (a follow-up, not done here: it touches wsm validate).
4. Matching: a rule is a command's first words, matched word by word (`git push` matches `git push
   origin main`, never `git pushx`). No globs or regexes. Reasons: it is what `Denied` means today in
   every harness that can deny (Claude Code's `Bash(x)` and `Bash(x:*)`, OpenCode's `x` and `x *`), so
   anfs-zu0n9 can translate it without loss; and a test reads the same way the rule does. Before
   matching, the first word loses its directory (`/usr/bin/sudo`) and anfs's tool words become the
   tool (`anfs package install` is `ppm install`): both were holes in today's list.
5. The policy is a deny list: anything no rule matches is allowed (today's model). Tailscale's
   default deny would stop every run today; what tools a run may use stays anfsd's `tools:`.
6. The decision. The ceiling is the kernel and the machine (the machine's matching rule decides,
   else the kernel's, else allow). Above it the space's matching rule decides, else the
   organisation's, else the ceiling; a deny there denies; an allow there counts only if the ceiling
   allows the line too. Within one layer the rule of most words wins, a deny beating an allow of as
   many. Reason: one override rule everywhere, and Decided 2 read literally ("tighten, or loosen only
   within what the machine allows").
7. Deny does not win across layers above the machine: a space may lift its organisation's deny,
   within the ceiling. The alternative, deny-wins above the machine, is stricter and simpler, but an
   organisation-wide deny with one space's exception would then need the deny written into every
   other space. Either is safe (neither can pass the ceiling); the person may prefer deny-wins.
8. The higher layer beats the longer rule: a machine's `allow: [git]` lifts the kernel's `git push`.
   `anfs policy check` notes each kernel rule the machine lifts, and `show` marks it, so a broad
   loosening is never silent.
9. "Loosen" refused: an organisation's or a space's allow whose own command the ceiling denies
   refuses that layer, with the message naming the rule that denies it and the machine's file as
   the only place to loosen. An allow that is only partly past the ceiling is not refused (each line
   is still capped at decision time).
10. Groups: a name is defined once; a layer uses its own and the lower layers' groups, never a
    higher one's; no layer redefines a lower one's group (name a new one); members are commands,
    never groups. Reason: a higher layer redefining a group would change a lower layer's rules,
    which is loosening by the back door.
11. Tests: one that names a space runs against that space's whole policy, wherever it is written
    (the machine holds a space to it); one that names none runs against its own layer and those
    below (the kernel's own test checks the default alone). An organisation's tests name its own
    spaces only, a space's only itself. A test about a space not on the machine is skipped, said.
12. Refused and closed, fail closed: a layer that is not YAML, breaks the schema or one of the rules
    above is refused; while any layer of a space is refused, or a test about the space fails, the
    space's policy is closed and `anfs_policy_allows` denies every command, saying why. That is what
    "a change that breaks a test is refused" means before any hook runs `check`: the broken policy
    never counts. A missing kernel default closes everything.
13. The seam: `anfs_policy_allows <actor> <space> <argv...>`: 0 allow, 1 deny, 64 usage; the
    decision, rule, layer, scope and a sentence in `ANFS_POLICY_*`. `person` is not bound, except
    inside a run (`ANFS_RUN`): there it is an agent whatever it says; any other actor is an agent.
    `anfs policy allows <space> -- <cmd...>` is the same for a program that cannot source the
    library (anfsd is Go).
14. Commands: `anfs policy show [space] [--json]` (the merged view in the file's shape, each value's
    layer a comment; `--json` each rule's layer, scope and expanded commands, the layers and their
    findings, `in_force`), `anfs policy check [space...]` (`LAYER SCOPE CHECK STATUS DETAIL`, exit 1
    on a fail, 69 for a space not here), `anfs policy allows`. All three are `--grant read`, so the
    toolkit API has `anfs.policy.show` for the ui.
15. The default reproduces anfsd's `Denied` exactly, in five groups (`installs`, `source-changes`,
    `report-outcomes`, `host`, `dispatch`) plus `git push`; `policy.bats` holds it equal to a copy of
    the list and, when the runtime checkout is beside the kernel's, to `harness.go` itself. It names
    `anfs bus`, `anfs agent`, `anfs inbox`: command words of anfs's namespace, though anfs/anfsd's
    executables provide them. Later, a package might declare its own commands' default denials (a
    `meta:` key), so the kernel's default names only the kernel's.
16. `policy:` in space.yml: the old shape is cut, not migrated (no space used it): wsm migrate no
    longer rewrites `policy:` and wsm validate no longer warns of it; space.schema.yml's `policy` is
    the new key, `x-anfs-owner: anfsd`, checked by `anfs policy check`. The extensions' chorus guard
    still reads `.policy.guard` (now dead code there).

Known gaps, for anfs-zu0n9 and after: matching is on the words as given, so a command's own alias
(`ppm rm` for `ppm remove`) or a wrapper (`env`, `bash -c`, `xargs`) is not caught by the decision;
a harness can only do as well. `check` is not yet run on `anfs source update` or by a pre-commit
hook; until it is, a closed policy is found by `check` or by the decision. The ui page for a
space's policy reads `anfs.policy.show` later.

Docs: the Security page (`docs/architecture/security.md`) and the policy's reference
(`docs/reference/policy.md`) are plain first drafts: the docs skill (anfs-6j6jt) is not built yet,
so they were not written through it.

## Log

### 2026-12-23

- state: draft → dropped (claude-code)

- 2026-12-22 (Claude): built on kernel branch m1y4f (c5048ce the policy, f128556 wsm's `policy:`,
  7035a1f the docs), not merged. `packages/anfs/tests/policy.bats`: 31 tests, all pass (the runtime
  comparison runs when the runtime checkout is beside the kernel's, or ANFS_TEST_RUNTIME, relative).
  `tests/all --changed main`: the failures left are on the base too (tsm's and dsm's summaries,
  psm's floor, ANFS_MACHINE_DEFAULT undocumented, socket's implode, a dvm bus timeout). For the
  ponytail audit next.
- 2026-12-22 (Claude): the audits' fixes built on m1y4f (9a6c031), not merged: A to I, F as an
  organisation's setting, the tightest default. The Fixes section below says each and its test.

## Audits (three, independent, 2026-12-22)

Branch m1y4f at 7035a1f, base 3626042. Reports: `~/work/m1y4f-audits/` (ponytail-audit.md: 1
critical, 7 high, 6 medium, 6 low; security-audit.md, Cloudflare's, diff mode, code not run: 6
medium, 1 low; sharp-edges.md, Trail of Bits': 2 critical, 3 high, 4 medium, 3 low; every
ponytail and sharp-edges finding reproduced by a probe). THREAT-MODEL.md beside them. None was
given the builder's summary.

Grouped by cause (P ponytail, C Cloudflare, S sharp-edges):

| # | Cause | P | C | S | Fix proposed (Claude) |
|---|---|---|---|---|---|
| A | First-words matching on raw argv: options before the subcommand (`git -C . push`, `anfs --json organization add`), aliases (`ppm rm`, `anfs source rm`), the command's own executable (`anfs-inbox`, `git-push`), case on macOS (`SUDO`) | crit 1, high 2-4, med 12 | F4 | crit 1 | Normalise before matching: a tool's global options dropped by its own option table (cli.sh knows anfs tools'; git's from a short list), aliases resolved through cli.sh's alias table, `<tool>-<cmd>` executables mapped, first word compared case-folded where the filesystem folds |
| B | A command given as one string is always allowed | - | - | crit 2 | The decision function refuses a word with spaces as argv[0] (or splits it, shell-style, and says so); the RPC method takes an array only |
| C | "Never push to main" cannot hold by argv (`-f`, `HEAD:main`, `+main`, `allow: [git push origin]` lifts it) | - | F6 | high 4 | Say it plainly: the default branch is guarded by the git hook and branch protection (chorus's guard, the GitHub App), not by argv; the policy denies `git push` to agents and a machine may lift it whole; the schema's example and the docs' examples fixed and tested |
| D | Broken input opens the policy: empty or truncated kernel default, a dangling organisation link, an empty schema, a second `policy:` key or document, YAML aliases past the schema | high 5-6, med 9, 11, 13, low 16 | - | med 8 | Fail closed on every load problem: a file that does not parse, is empty, has two documents or keys, or uses aliases refuses that layer (deny all there), and check says so |
| E | Where the policy is read from is the caller's to choose: `ANFS_LIB` / `ANFS_WORK` give the kernel default (the agent's own worktree), `XDG_CONFIG_HOME` gives machine.yml; organisation and space files read from live, uncommitted checkouts | high 7 | F1, F2 | med 7 | The kernel default from the installed anfs only (no environment path); machine.yml from a fixed path; organisation and space layers read from the source's committed HEAD (`git show HEAD:...`), never the working tree |
| F | A space lifts its organisation's deny (builder's recommendation 7) | med 14 | F3 | high 5 | Deny is final below the machine: an organisation's deny is a floor no space lifts (all three recommend it) |
| G | Gaps in the default: `anfs source push`, `anfs source install`, the `rm` aliases, credential and egress commands | high 8 | F5 | med 9 | Add them; a test that every kernel command changing sources, organisations, spaces or packages is denied, from cli.sh's own command table |
| H | Rules that can never match pass the schema (globs, `Bash(curl:*)`, a mistyped `group:`) | - | - | high 3 | The schema rejects rule syntax it does not match, and an unknown group |
| I | Smaller: `allows SPACE sudo -h` prints help and exits 0; `--json` breaks on control characters; an empty word after `anfs` kills the caller; `person` trusted when `ANFS_RUN` is unset; exit codes other than 0/1; space `.` from the working directory | med 10, low 15, 17 | F7 | low 10-12 | Each as the reports say |

Found by one audit only: B (sharp-edges), E's framing as "the caller picks the inputs" (Cloudflare),
D's YAML aliases and second documents (ponytail), H (sharp-edges).
The builder's own list for an auditor: the ceiling logic (F, confirmed), fail closed too harsh
(the audits found the opposite: it fails open on broken input, D), yq quirks (D), aliases and
wrappers (A, confirmed), the `anfs bus|agent|inbox` words, the old space `policy:` shape (not
raised by any audit).
Verdict (Claude): not safe to merge; the design holds, the matching and the loading do not. Fix A
to I on the branch, then the same three audits again on the fix.

**Decided:** (the person, 2026-12-22), after the audits:
1. Everything that is a choice is policy, configurable; anfs ships a default as tight as can be,
   and the audits run against the default installation.
2. The machine sets the ceiling; organisations cannot adjust it.
3. Within it, an organisation sets its own policy and decides whether its spaces may override it
   (e.g. its technical space may lift a deny; its marketing space lives with the organisation's).
   A space never passes the machine's ceiling. By default an organisation's deny is final.
Claude's sorting of the audits under this (proposed): policy choices, with the tightest default:
F (a space lifting its organisation's deny: the organisation's to allow, default no), C (`git
push` denied to agents by default), G (the default's gaps closed). Bugs, whatever the policy: A
(argv normalising), B (a one-string command), D (fail closed on broken input), E (where the
policy is read from: the installed anfs, a fixed machine.yml, committed files; not configurable,
since it is what makes any policy hold), H, I.

## Fixes (Claude, the building agent, 2026-12-22)

On branch m1y4f, commit 9a6c031 (after 2ed77c3), per the Decided above. Each finding's regression
test is in `packages/anfs/tests/policy.bats`, named by its letter where it is new, drawn from the
reports' probes (`~/work/m1y4f-audits/`); 53 tests, all pass.

| # | What changed | Its test |
| --- | --- | --- |
| A | `_pol_norm` normalises a line and a rule the same way before matching: leading `VAR=x` and the wrappers `env`, `command` (not `-v`), `exec`, `nice`, `nohup`, `time`, `timeout` with their options go; the first word's directory goes and it is lowercased; `anfs-<x>` is `anfs <x>`, `git-<x>` is `git <x>`; git's global options before its command go; cli.sh's globals go as `cli_globals` drops them; a tool by its name is `anfs <word>` (the canonical form turned round, ponytail 12: a rule `anfs` covers `ppm`); the word after `anfs` is lowercased; the tools' aliases resolve from a table held equal to each tool's `__schema` | "A: options before the command, aliases, the tools' own executables, wrappers and case get past no rule", "A: a rule is matched the same way", "matching: the tool words, the tools' names and their aliases are the tools' own" |
| B | A first word with a space in it, or a space in anfs's command words (cli.sh runs `anfs "source push"`), is a deny, said; through the toolkit API a string is one word, so a deny | "B: a command given as one string is denied, said; through the toolkit API too" |
| C | The schema's `allow` example is no longer `git push origin`; the Security page says a rule guards words, not a branch, and the default branch is the guard's and the host's | "C: every policy: example on the Security and reference pages passes the schema" |
| D | A layer is refused for: more than one document, a key twice, anchors, aliases or merge keys, a tag (`!foo`, `!!binary`), a null value or `policy:`/`policy: {}` empty, a key with `. * [ ]` or a space, a link to nothing (an organisation's declaration, machine.yml), a declared organisation whose source is gone; the kernel's when empty, holding no policy or denying nothing; an empty or shapeless schema refuses the kernel's (so every policy closes); check says each | "D: a broken layer file is refused and closes the policy", "D: a dangling organisation link closes its spaces", "D: a broken kernel default ... or an empty schema closes every policy", "D: a unit separator (0x1f) ..." |
| E | The places are fixed (`_pol_where`): the kernel's default beside the installed anfs's library (`~/.local/bin/anfs`, links followed); a library that is not that one (ANFS_LIB, a job's copy under ANFS_WORK) closes the policy; machine.yml at `~/.config/anfs/machine.yml`; an organisation's `organization.yml` and a space's `space.yml` read with `git show HEAD:` in their source's clone, every caller's `GIT_*` unset; inside a run, HOME must be the account's (getpwuid), else closed; a working-tree change is a warning, a never-committed space.yml refused | "E: the environment chooses none of the layers", "E: only the installed anfs decides", "E: ... read at their source's committed HEAD", "E: inside a run, a HOME that is not the account's own closes the policy" |
| F | An organisation's deny is final. Its new `spaces: {<org>/<path>: {lift: [<its deny rule>...]}}` lets a named space lift a deny of its own with the space's `allow:`; a lift names only the organisation's own deny (never the kernel's or the machine's); `spaces:` at any other layer is refused; a space's allow that would lift an unlisted deny is refused (closed); the ceiling caps every allow | "F: an organisation's deny is final ...", "F: an organisation lets a space lift a deny of its own ...", "F: a lift names only the organisation's own deny ..." |
| G | The default as tight as can be: `git push`; `anfs-packages` (ppm's, psm's and anfs's installs, upgrades, removals, implode, onboard, setup), `anfs-spaces` (wsm's writes, `repo push` included), `anfs-sources` (`anfs source push`, `install`, `ssh`, `organization migrate` added), `anfs-settings` (`config set/unset`), `anfs-report-outcomes`, `anfs-host` (doas, su, pkexec added), `anfs-dispatch` (`anfs rpc` added), `anfs-credentials` (`git credential*`, `security`, `secret-tool`, `op`, `ssh-add`), `anfs-egress` (curl, wget, ssh, scp, sftp, rsync, nc, ncat, netcat, socat, telnet, ftp); the `rm` aliases through A. The kernel's groups are named `anfs-*`, a prefix no other layer may use (sharp-edges 12) | "G: every kernel command that changes sources, organisations, spaces or packages is denied, derived from the tools' own command tables (aliases too)"; "default: denies every command anfsd's Denied held ..." and "... the runtime's harness.Denied today" (now a superset check) |
| H | The rule pattern takes plain words only (no `* ? ( ) [ ]`, quotes, non-ASCII; first word no `=` or `:`, no leading `-`; `group:` with a valid name), with "no wildcards (rm already covers rm -rf x)" in the message; a rule the matching would change (a wrapper, an assignment, a global option) is refused; an unknown group was already refused | "H: a rule that could never match is refused" |
| I | `allows` takes every word after SPACE as the command's (`anfs_policy_argv` puts the `--`): `sudo -h` is a deny, not help; the function returns 0 or 1 only (a usage error is a deny); `--json` escapes every control character (events.sh's `_anfs_ev_str`); an empty word after anfs is no crash; `ANFS_RUN` set even empty makes `person` an agent; `.` is refused by the decision function and allows; names match exactly (case); a test about a space not here is a warn; layer-only tests are labelled in check; a bare check checks every space whose committed space.yml has a policy; show quotes `~`, `null`, booleans and numbers; a narrower machine allow is noted as a partial lift | "I: allows reads every word after SPACE ...", "I: --json escapes every control character", "I: an empty word after anfs is no crash", "decide: the person is not bound ... ANFS_RUN empty too", "I: the space is named", "I: names are matched exactly", "I: a test about a space that is not on this machine is a warning", "default: check passes ... said", "I: a bare check finds a broken space no test names", "I: show quotes ...", "merge: the machine loosens ... whole or in part" |

Left, with the reason:
- Not normalised: `bash -c`, `sh -c`, `eval`, `xargs`, `find -exec`, git's own aliases, flags (`rm -rf` is not `rm -fr`). Said on both pages; a harness's mechanism covers them.
- Through the toolkit API a deny is exit 1, which `anfs rpc` answers as an error with no result: a caller treats anything but an allow result as a deny (said in the reference).
- The decision trusts the process that sources the library: the paths are fixed, but anfsd has to ask from its own environment (anfs-zu0n9).
- `~/.local/bin/anfs` is what "installed" means: a machine with no such link (an install that only Homebrew linked) is closed.
- Not added to the default: installers outside anfs (`brew`, `apt`, `npm -g`, `pip`, `mise install`), `git config`, `crontab`, `osascript`, and `pcm`, `pmm`, `dvm`. The reference lists them.
- The runtime's `harness.Denied` is unchanged (the runtime repo's): the default now denies more than it.
- chorus's guard still reads the old `.policy.guard` (outside this repo).

## Audits, round two, compared with round one (2026-12-22)

Branch m1y4f at 9a6c031 (the fixes), base d4c5a30; the same three skills, each independent, none
told what was fixed or shown round one's reports; judged against the default installation.
Reports: `~/work/m1y4f-audits/round2/`.

| | Critical | High | Medium | Low | All |
|---|---|---|---|---|---|
| Round one (P / C / S) | 1 / 0 / 2 | 7 / 0 / 3 | 6 / 6 / 4 | 6 / 1 / 3 | 39 |
| Round two (P / C / S) | 1 / 0 / 1 | 5 / 0 / 5 | 1 / 3 / 5 | 3 / 6 / 2 | 32 |

Round one's causes, now:

| | Cause | Now |
|---|---|---|
| A | Matching on raw argv | Partly fixed: global options, aliases, `<tool>-<cmd>`, case are normalised. New forms get past: git's `-c alias.p=push p` and `GIT_*=` assignments (ponytail critical: it pushed), `env -S'...'` normalising to an empty line that is allowed, unknown git options (`--attr-source`) stopping the normaliser, `ſudo` on macOS (all three) |
| B | A one-string command | Fixed (not raised) |
| C | "Never push to main" by argv | Default now denies `git push`; passed by `git send-pack` and `git http-push` (all three) |
| D | Broken input opens the policy | Mostly fixed; new: a misspelled `policy:` key means no policy and check says ok, an empty space drops its organisation's denies (sharp-edges high) |
| E | The caller picks where the policy is read from | The environment paths fixed; deeper now: the agent's own account can write machine.yml (`tee -a`: the ceiling raised) and the installed default, and can `git commit` in the clone whose HEAD is read (all three) |
| F | A space lifts its organisation's deny | Built as decided (final by default, the organisation grants lifts); undone by E's local commit |
| G | Gaps in the default | Many closed; still open: `git send-pack`, `fnox`, `docker`, `python3 -c urlopen`, reading `~/.config/gh/hosts.yml`, `run0`, `sudoedit`, `mise exec -- ...`; sharp-edges (critical) and ponytail (high): a deny list cannot be complete |
| H | Rules that never match pass the schema | Fixed (not raised) |
| I | Smaller | Mostly fixed; new lows (a schema check skipped silently, the default read from a working tree on `--dev`) |
| new | A Homebrew-only install has no `~/.local/bin/anfs`, so its policy is closed: every agent command denied (Cloudflare low) | |

Claude's reading: the bash fixes worked where the fault was local (B, H, most of A, D, I), and
the count fell 39 to 32. What remains is two limits no fix inside the policy's code can close:
1. A deny list cannot be complete: every new tool, interpreter or wrapper is a way around
   (`python3 -c`, `mise exec`, `git send-pack`, `docker`). The fix the audits propose: the
   default becomes deny with an allow-list, settable only by the kernel and the machine.
2. The agent can write the policy's own inputs (machine.yml, the installed default, the clone's
   HEAD), because it runs as the person's user. That is anfs-ca45b's point: the policy needs a
   trusted core with its own identity, agents in a sandbox whose mounts do not include the
   policy files, and the decision made outside the agent's run (anfs-zu0n9).
The patch-level ones (send-pack, fnox, docker, `git -c`, `env -S`, the misspelled key, the empty
space, run0/sudoedit, Homebrew installs) are small; 1 and 2 are design.

Paused here (the person, 2026-12-22): implementation, three reviews, the comparison done.

## Triage (Claude, 2026-12-22)

The person's view: command matching is a leaky bucket; containment comes from isolation (a VM or
a sandbox, evaluated apart), so the four-layer machinery waits. Branch m1y4f (9a6c031) is left as
it is; what holds whatever the design becomes is on kernel branch `m1y4f-lift` (worktree
`~/work/m1y4f-lift`, head d4e7373, off main a73ba94), not merged or pushed.

Lift (on m1y4f-lift):
- fc5a0e3 `lib/anfs/schema.sh`: the generic YAML-against-JSON-Schema checker, with 9a6c031's hunks
  to it (an empty or shapeless schema unreadable; null below the root, tags, keys with `. * [ ]`
  or a space are errors; keys split on RS).
- D, made generic in schema.sh (from `_pol_read`): two documents, a key twice, anchors, aliases,
  merge keys, control characters refuse the file (1) before any check.
- Round two's Cloudflare F9 (schema.sh): no temp file is a finding and 1, not a silent pass.
- `packages/anfs/tests/schema.bats` (new, 10 tests, all pass); AGENTS.md's lib entry for schema.sh.
- 2ed77c3/9a6c031 `docs/architecture/security.md`, rewritten true for main: anfsd's fixed `Denied`
  is a guard against mistakes, not a boundary; the harness table; guard and branch protection;
  grants; secrets; dashboard; agents run as you, isolation being worked out. `docs/README.md` links it.

Defer (on m1y4f only; may close as not implemented):
- fc5a0e3 `lib/anfs/policy.sh`, `policy.yml`, `policy.schema.yml`, `anfs policy` in bin/anfs, its
  README and AGENTS.md lines, `policy.bats`: the layered policy itself.
- 22dc6af wsm: `policy:` repurposed as the space's layer (migrate and validate drop the old
  shape); chorus still reads `.policy.guard`, so it waits with the policy.
- 2ed77c3 `docs/reference/policy.md`, the overview's and chorus guide's `policy:` hunks, the
  reference index's link: they describe the deferred file.
- 9a6c031 A (argv normalising, wrappers, aliases, case), E (fixed places, layers at HEAD, HOME
  from getpwuid), F (organisation lifts, `spaces:`), G (the growing deny groups), H (the rule
  pattern), I (`allows`'s argv, `--json` escaping, `ANFS_RUN`, show's quoting), and the rest of D
  (the kernel default's own checks, dangling links): each serves the policy's decision only.
- B (a one-string command denied, over the toolkit API too): lives in the decision function; no
  RPC on main takes a command to run. Its principle (argv arrays, never one string) carries to
  anfs-zu0n9's design.
- Safer defaults (9a6c031's G): they are `policy.yml`'s; the live list is the runtime's
  `harness.Denied`, outside the kernel. Adding `anfs source push`, `git credential` and the like
  there is a cheap runtime change, not made here.
- Round two's remaining findings (git `-c`, `env -S`, send-pack, the writable ceiling, local
  HEAD, misspelled `policy:`, empty space): all in the deferred policy.

Dependencies: none of the lift needs a deferred piece. schema.sh has no caller on main yet
(ponytail round two, 10: wsm validate's `_schema_check` folds into it); the Security page claims
nothing about schema.sh. Tests run on the lift: schema.bats 10/10; the smoke set's failures
(settings 1-2, work 1, 4, 13, registry 40-41, isolation 9-10) fail the same on main a73ba94.

**Decided:** (the person, 2026-12-23) merge the lift. Merged and pushed: kernel main d4e7373 (schema.sh fails closed, schema.bats 10/10, the Security page true today). The rest stays on m1y4f, deferred; closing it as not implemented is the person's call later.

**Decided:** (the person, 2026-12-23) closed as not implemented: the layered command policy cannot
be enforced while agents run as the person (round two's conclusion). The `m1y4f` branch (local
only, never pushed), its worktrees and the audit reports are deleted; what was worth keeping is
merged (kernel d4e7373) and recorded above. Isolation goes on in anfs-g5i69 (OpenShell). The
process (three independent audits, fix, re-audit, compare) is kept as its own item.
