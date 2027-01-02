---
type: item
id: anfs-ebue
title: "fnox's precedence, written down, and `fnox_wrap` with a per-command prefix"
kind: plan
state: done
unit_id: 9s74kxc69o
created_at: "2026-12-12T16:30:29+08:00"
---

# Plan 01: fnox's precedence, written down, and `fnox_wrap` with a per-command prefix

Written 2026-12-12 with the person. Against stack main of that day. It comes after vsm/01 and
vsm/02 (`records/dzgujhsh3o-vsm.md`), but nothing here depends on them: it is about fnox and stack/fnox's
wrapper only.

## Context: read these first

- `records/9s74kxc69o-secrets.md` (decisions; "Checked") and `records/dzgujhsh3o-vsm.md` (decisions 4, 6, 7)
- stack `packages/fnox/`: `AGENTS.md` ("The secrets model"), `README.md`,
  `home/.config/sh/20-tools/fnox.sh` (`_fnox_state_config`, `fnox_wrap`, `_fnox_wrap_run`),
  `home/.config/fnox/config.toml`, `tests/`
- stack `packages/op/`: `AGENTS.md` (invariant 4), `README.md` ("fnox configuration"),
  `install.sh` (the onboarding steps `pm`, `pm-key` and `pm-github`, which read and write
  `~/.config/fnox/git.toml`)
- stack `packages/{git,nvim,pi}/home/.config/sh/20-tools/*-secrets.sh`: today's callers of
  `fnox_wrap`
- fnox 1.52 itself: `fnox --help`, `fnox config-files`, `fnox list`, `fnox get --help`, and its docs
  (https://fnox.jdx.dev) for import and precedence

## 0. First: can fnox's profiles replace the prefix? (with the person, 2026-12-12)

Before building the prefix, test whether fnox's own profiles give a per-command value natively:
`[profiles.pi.secrets] ANTHROPIC_API_KEY = ...` in a values file, the wrapper running
`fnox exec --profile pi` (or `FNOX_PROFILE=pi`). Find out, with the real fnox in a temp HOME:

- whether a profile's secrets **fall back** to the top-level `[secrets]`: a variable the profile
  doesn't name still resolves from the default. If not, a profile per command means repeating
  every shared secret, and profiles don't fit.
- whether `[profiles.<name>.secrets]` merges across files: the person's values file, another
  source's, and the generated config's imports.
- how a project's `fnox.toml` combines with the person's profile: the project's plain value must
  still beat the person's per-command one inside the project (1.3's rule).
- that a profile named in no file is not an error (most commands have none).
- the cost against the prefix lookups (section 2's measurement).

**Stop and report to the person** with the findings. If profiles fit, decision 4 of
`records/9s74kxc69o-secrets.md` becomes "a profile per command", section 2's prefix is replaced by
`--profile <cmd>`, and the Test Spec's prefix items follow. If they don't, the prefix stays as
planned and the findings are written down in AGENTS.md as why.


Every test runs the real fnox (mise's) in a temp HOME with every `XDG_*` variable inside it and
`FNOX_CONFIG_DIR` pointed there. Use no 1Password: fnox's plain-value secrets, or a provider that
needs no account. Each answer goes in stack/fnox's AGENTS.md as a rule, with the test that proves
it.

1. **A secret with no `provider =` when two providers are configured.** stack/op's AGENTS
   (invariant 4) says it resolves through 1Password; stack/fnox's AGENTS says through neither ("not
   found", exit 0). Find which is true; correct the wrong doc. The rule from now on: every secret
   names its provider.
2. **The same name in two places:**
   - the person's file and a project's `fnox.toml` (op's README says the directory's wins);
   - two files imported by the global config (which wins: first, last, or an error).
3. **The prefix against a project's value.** The person's file declares `PI__ANTHROPIC_API_KEY`, and
   a project's `fnox.toml` declares `ANTHROPIC_API_KEY`. Inside that project, `pi` gets the
   project's. The rule is that the most specific scope wins first (project over the person), then
   the prefix within a scope.
   - Find how a wrapper can tell which scope a name comes from: `fnox config-files`, `fnox list`'s
     output, or `fnox get` against each file with `-c`.
   - Implement the rule in `_fnox_wrap_run`, or, if fnox gives no cheap way to tell, write down
     why not and what it does instead.
4. **A project's provider with the same name as an account's provider.** Does a project file's
   `[providers.<name>]` replace the global one for every secret, the person's included? This is
   recorded only: spaces are deferred, and vsm applies it when they come back.
5. **Onboarding without a shell.** op's onboarding reads and writes `~/.config/fnox/git.toml`.
   Check whether it, or anything else, runs `fnox` before a shell has run `fnox.sh` (so with no
   generated config). Make it work with the generated config: generate it first, or point at it.

## 2. `fnox_wrap`

- **A per-command value by prefix.** For command `<cmd>` and variable `<VAR>`, the wrapper uses
  `<CMD>__<VAR>` when one is declared, else `<VAR>`, within the scope rule of 1.3. Either way it
  exports the value as `<VAR>`.
  - `<CMD>` is the command upper-cased, with every non-alphanumeric character turned into `_`:
    `pi` gives `PI__ANTHROPIC_API_KEY`, and `claude-code` gives `CLAUDE_CODE__ANTHROPIC_API_KEY`.
  - The double underscore marks the name as ours, so it can't be mistaken for a variable the tool
    reads itself (avante's `AVANTE_ANTHROPIC_API_KEY`).
- **A second `fnox_wrap` of the same command adds its variables** (today it's a no-op). The order
  and duplicates are handled; the wrapper is defined once.
- **Cost.** Measure a wrapped command's start with two variables, each with and without a prefixed
  name: `hyperfine`, or `time` ×10, in the log.
  - A miss may not be cached by fnox's daemon. If prefix lookups add noticeable time, read the
    declared names once (`fnox list`, cached for the life of the shell and invalidated when the
    generated config changes), and only `get` names that are declared.
- The existing behaviour is kept:
  - a name that no file declares is skipped quietly;
  - a declared one that doesn't resolve warns once per shell;
  - the values reach the command only, in a subshell, never this shell's environment;
  - nothing in argv.

## 3. The docs agree

stack/fnox's AGENTS.md and README, and stack/op's AGENTS.md (invariant 4) and README ("fnox
configuration"), say the same rules: what was found in 1, the prefix, and wrapping more than once.
stack AGENTS.md's mention of fnox, if any, matches.

## Out of scope

- The providers generated from vsm's accounts (vsm/01), and values files dropping their provider
  blocks (03).
- `meta.fnox.wrap` and the `wraps` file (02); `*-secrets.sh` stay as they are.
- Moving any key between vaults (03, the person).

## Test Spec

bats in `packages/fnox/tests/`, under bash and zsh where it is shell code, with a temp HOME and every
`XDG_*` inside it. Use the real fnox where the test is about fnox, a stub where it is about the
wrapper alone, and no 1Password or network.

- Section 1: one test per finding, written so that a fnox upgrade that changes the behaviour fails
  it.
- Prefix: `<CMD>__<VAR>` is used when declared, else `<VAR>`, and exported as `<VAR>`. The
  name mapping is tested (`claude-code` gives `CLAUDE_CODE__`). A project's plain value beats the
  person's prefixed one inside the project, and the person's prefixed one applies outside it.
- Wrapping twice: two calls for one command give one wrapper with both variables, and wrapping the
  same variable again adds nothing.
- Unchanged: an undeclared name is skipped; an unresolved one warns once; the value isn't in the
  calling shell afterwards; fnox missing means the command runs plain.

## Verification

- `timeout 300 bats packages/fnox/tests </dev/null` and `timeout 300 bats packages/op/tests
  </dev/null` in the job. No other suites.
- After the merge, the person: a new shell; `gh auth status` and `pi --list-models` work as before
  (one Touch ID). Then add a prefixed `PI__…` entry to a values file, and see that pi alone gets it.
