---
plan: secrets/01-contract
branch: secrets-01 (stack, docs)
created_at: "2026-12-12T18:22:28+08:00"
---

# Log: records/anfs-ebue-contract.md

## Section 0: can fnox's profiles replace the prefix?

Checked against the real fnox 1.52.0 (mise's) in a temp HOME. Every `XDG_*` and `FNOX_CONFIG_DIR`
was inside it, under `env -i`. The global config was the one `fnox.sh` generates. Only plain
values (the `plain` provider), so no 1Password and no network. Each finding is a case in stack
`packages/fnox/tests/profiles.bats`, so a fnox upgrade that changes it fails there.

Docs: `fnox --help` (`-P` "repeat or comma-separate to layer several", `--no-defaults` "without
top-level `[secrets]`"), `fnox profiles --help`, https://fnox.jdx.dev/guide/profiles ("other
profiles inherit everything from it"; "unknown profile names are configuration errors"), and
/guide/config-files ("a closer directory always beats its parent"; "`fnox.local.toml` beats
profile files"). The docs don't say how a global profile ranks against a project's top level.

1. **Fallback: yes.** `fnox exec -P pi`, `FNOX_PROFILE=pi` and `fnox get -P pi` all resolve a name
   the profile doesn't define from top-level `[secrets]`. The profile's own value wins where it
   has one. `--no-defaults` turns the fallback off.
2. **Merge across files: yes.** `[profiles.pi.secrets]` from `~/.config/fnox/person.toml`,
   another source's file and `imports.d/gen.toml` merge into one `pi`. `gen.toml` has no provider
   of its own and uses one the others declare. When two imports declare the same name, **the first
   import wins**, and that holds for top-level and profile secrets alike. With the import list
   reversed, the other file wins. This also answers half of 1.2: the generated config's glob order
   decides.
3. **Project against profile: the person's profile wins. This is the reverse of 1.3's rule.**
   Inside a project whose `fnox.toml` declares `KEY` at top level, `fnox exec -P pi` and
   `fnox get -P pi KEY` give the person's global `[profiles.pi.secrets] KEY`. Without `-P`, the
   project's value wins. Only two things beat the person's profile value: the project's
   `fnox.local.toml` at top level, or the project's own `[profiles.pi.secrets]`.
   `fnox list --sources` names the file each secret comes from, with or without `-P`.
4. **A profile no file names: an error.** `exec`, `get` (even with `--if-missing ignore`), and
   `FNOX_PROFILE` all fail with "Profile 'nosuch' not found" and exit 1. The same happens when it
   is layered (`-P pi,nosuch`) and when no file has any profile. Exit 1 is also what an undeclared
   name gives with `--if-missing error`, so the status can't tell the two apart. `fnox profiles`
   lists the profiles that are defined.
5. **Cost.** Times are per run, from 10 runs × 2 rounds, plain values, with the daemon on and then
   off (`--no-daemon`):

   | | daemon | `--no-daemon` |
   |---|---|---|
   | `fnox exec -- true` | 15–17 ms | 14 ms |
   | `fnox exec -P pi -- true` | 16–18 ms | 14 ms |
   | `fnox get KEY` | 15 ms | |
   | `fnox get -P pi KEY` | 14 ms | |
   | prefix: `get PI__KEY` (a miss), then `get KEY` | 27–33 ms | 26 ms |

   A profile costs nothing extra. The prefix costs one more fnox process (about 13 ms) per
   variable that has no prefixed name. Plain values hide provider latency. With 1Password, the
   daemon's cache decides the cost.

Also found: if a profile exists and no file declares a provider, `fnox get` fails for every
profile, the default included ("Profile 'pi' has no providers configured"). `fnox exec` doesn't
fail. Our files always declare a provider, so this doesn't affect us today. It is pinned in a test
anyway.

### Recommendation: the prefix stays

Profiles do the merging well (1, 2, 5), but they fail the two things decision 4 needs:

- **3 breaks the scope rule.** Inside a project, the person's per-command value beats the
  project's `fnox.toml`, and the project can't fix that from `fnox.toml`. To keep the rule, the
  wrapper would have to ask which file each name comes from (`list --sources`) and drop `-P` for
  those names. The prefix needs the same scope check under 1.3, so profiles save nothing there.
- **4 makes `-P` unsafe on an ordinary command.** Most commands have no profile. Before passing
  `-P <cmd>`, the wrapper would have to know which profiles exist (`fnox profiles`). That answer
  depends on the directory, because a project can define profiles too. Otherwise it would have to
  parse fnox's stderr to tell "no profile" from "no value".
- **The namespace is shared.** fnox's profiles are for environments (`staging`, `prod`, layered
  with `-P a,b`, or picked with `FNOX_PROFILE`). A profile per command would mix the person's
  commands into the same names a project uses for its environments. A project's own `pi` profile
  would also beat the person's.

The prefix is what decision 4 already says. The cost it adds (one `get` per miss) is what plan
section 2's cache of declared names (`fnox list`) removes. The same listing with `--sources` is a
candidate answer to 1.3's question, "which scope does a name come from". That listing depends on
the directory, so the cache must be keyed on the directory's config files (`fnox config-files`),
not just on the generated config.

**The person decided (2026-12-12): the prefix stays; decision 4 stands.**

Section 0 tests: `timeout 300 bats packages/fnox/tests </dev/null`, 14/14 ok. One expectation of
case 3 was changed on purpose and the case failed, so the test can catch a change.

## Section 1: fnox's precedence

These use the same setup as section 0, plus stub providers that log every call: `pass` (fnox's
`password-store` provider) and `op` (its `1password` provider), first on an `env -i` PATH that
can't reach the real op. Each finding is a rule in stack/fnox's AGENTS.md ("Precedence") and a
case in `packages/fnox/tests/precedence.bats`.

1. **A secret with no `provider` when two providers are configured: it resolves through neither.**
   stack/fnox's AGENTS was right and stack/op's invariant 4 was wrong. With one provider (the
   values file's `onepass`), a bare `op://` value resolves through it. A second provider anywhere
   that applies breaks that: a project's `fnox.toml`, or vsm's `imports.d/vsm.toml`, which puts
   providers in the global config on every host. Then `fnox get` warns "Secret 'BARE' not found"
   and exits 0, `--if-missing error` exits 1, `fnox exec` leaves the secret out, and op is never
   called. `default_provider` in any imported file would fix it, but the rule is that every secret
   names its provider. I corrected op's AGENTS (invariant 4) and README.
2. **The same name in two places.**
   - Person's file against a project's `fnox.toml`: the project wins, in its subdirectories too.
     op's README was right.
   - Two imports of the generated config: **the first import wins.** That is the glob order:
     `config.toml`, then `~/.config/fnox/*.toml` by name, then `imports.d/`. fnox's docs agree: "an
     earlier import overrides a later one". It holds for profile secrets too (section 0).
3. **The prefix against a project's value: `fnox list --sources` gives the scope.** It names the
   file each declared secret comes from, without calling a provider. The wrapper treats the
   generated config and its imports as the global scope; it reads them from the generated file,
   so this check needs no fnox call. Any other file belongs to a project, ranked by its directory,
   and a nearer directory ranks higher. Implemented in `_fnox_wrap_run` (section 2).
4. **A project's `[providers.<name>]` replaces the global provider of that name for every secret
   in its tree, the person's included, even when the type differs.** Example: the person's
   `MINE` on provider `acct` (`pass`, `prefix = "global/"`) resolved as `project/mine` under a
   project's `acct` with `prefix = "project/"`. Under a project's `acct` of type `1password`, it
   resolved as `op://projvault/mine/password`. Recorded for vsm's spaces: a project must not name
   a provider after an account unless it means to redirect it.
5. **Onboarding without a shell.**
   - What runs fnox before a shell has run `fnox.sh`: only stack/git's `install.sh` (`_git_gh_env`,
     during onboarding) and `git-account`'s `_gh_env`. Both ran
     `fnox --config ~/.config/fnox/git.toml get GH_TOKEN`.
   - op's onboarding only greps and writes `git.toml`; it never runs fnox.
   - op-ssh.sh, tsm, pcm and rpi-imager run in a shell or under `fnox exec` from a directory.
   - `--config <file>` loads that file, its imports, and the global config. Before any shell,
     the global config is `~/.config/fnox/config.toml`, which has settings only. So the file has
     to carry its own provider. Today it does. When the providers come only from vsm's
     `imports.d/` (03), fnox says "No providers configured".
   - Fixed: both callers now source `fnox.sh` in a child bash, with `ANFS_SHELL=''` so nothing is
     activated. That writes the generated config and points fnox at it. Then they run
     `fnox --if-missing error get GH_TOKEN`.
   - The caller's environment is unchanged, and `git.toml` is no longer required: `GH_TOKEN` can
     live in any values file.
   - Checked by hand in a temp HOME: no generated config, `ANFS_SHELL=zsh` inherited, the provider
     only in `imports.d/`. The token resolved and the config was written.
   - Pinned in `precedence.bats` case 5.

**The `cd` check (from the coordinator): fnox's prompt hook doesn't fetch `env = "exec"` or
`env = false` secrets.** The hook is a zsh precmd hook or a bash `PROMPT_COMMAND`, so it runs at
each prompt, not on `cd` itself. Each run is `fnox hook-env`.

| Where the prompt runs | Stub provider calls |
|---|---|
| home: only the person's `env = "exec"` secrets | 0 |
| project, first prompt: `env = false`, `env = "exec"`, one default-`env` secret | 1 (the default one), exported |
| next prompt, and in `sub/` | 0 more (cached while the config is unchanged) |
| back home | 0, and it is unset |
| into the project again | 1 more |

- With the daemon on, the first `hook-env` starts the daemon (89 ms, then 28 ms) and still
  fetches nothing.
- Your evidence was a slow `*conf` `cd` into `~/.config/fnox`. I couldn't reproduce it with
  today's files. All three of your values files have `env = "exec"` on every secret, and
  `hook-env` in `~/.config/fnox` makes no provider call.
- Two things that would explain it:
  - an `env`-less secret at some point, since a default-`env` secret is fetched on entering the
    directory;
  - **mise's `~/.config/mise/conf.d/fnox.toml`**, which stack/fnox ships. fnox reads any
    `fnox.toml` in the current directory, so in `conf.d/` every fnox command fails ("unknown field
    `tools`"), the hook warns at each prompt, and a wrapped command runs without its secrets. That
    is a failure, not a wait, but it is on a `*conf` path.
- Pinned: `precedence.bats` (the hook's fetches, and the `conf.d` failure).

Proposed, not applied (the person decides):
- **Top-level `env = "exec"` in stack/fnox's shipped `config.toml`.** Tested: in any imported
  file, it makes `exec` the default for every file, projects' included. The hook then fetches
  nothing, and `fnox exec` still passes every secret. A project that wants a value exported
  writes `env = true` itself. This matches the model: secrets resolve only inside wrapped
  commands.
- **Rename `~/.config/mise/conf.d/fnox.toml`** (e.g. `fnox-cli.toml`): mise reads any `*.toml` in
  `conf.d/`, and fnox stops taking it for its own.
- If the person wants no directory secrets in the shell at all, drop `fnox activate` from
  `fnox.sh`. That costs projects' deliberate `env = true` exports (`opm link`'s files use
  `env = "exec"` and `env = false`, so they lose nothing).

## Section 2: `fnox_wrap`

- **`_fnox_wrap_run <cmd> <PREFIX> <VAR>... -- <args>`** makes one `fnox --no-color list
  --sources` call. An awk pass turns it into `<name> <scope>` lines (`_fnox_wrap_declared`). Then,
  for each VAR:
  - If `<PREFIX>__<VAR>` is declared at the same or a nearer scope than `<VAR>`, the wrapper uses
    it. Otherwise it uses `<VAR>` if declared, else skips quietly without a `get`.
  - It runs one `get` per chosen name and exports the value as `<VAR>`.
  - A declared prefixed name that fails warns, naming it ("fnox: PI__KEY did not resolve; pi runs
    without KEY"), and the plain value is **not** used in its place. The person split them on
    purpose.
  - The warning comes once per shell per command and name.
- **The prefix** is computed once in `fnox_wrap`, with no fork: `${(U)cmd}` in zsh, `${cmd^^}` in
  bash, then every character outside `A-Z0-9` becomes `_`. `claude-code` gives `CLAUDE_CODE`.
- **Wrapping again** reads the existing VARs back from the wrapper's body and adds those it
  doesn't have, so the wrapper and `_fnox_next_<cmd>` are made once. Wrapping a command with only
  VARs it already has is still a no-op, and the existing "wrapping again is a no-op" test still
  passes.
- **Unchanged:**
  - an undeclared name is skipped;
  - a failing one warns once;
  - the values reach the command only, in a subshell;
  - nothing goes in argv;
  - without fnox on PATH, the command runs plain.
- **Cost** (fnox 1.52, plain values, 10 runs × 2 rounds, bash 5.3, a stand-in command that does
  nothing). Each command is wrapped with two VARs; `pi` has one prefixed name and `oc` has none.

  | | daemon off | daemon on |
  |---|---|---|
  | unwrapped | 6 ms | 6 ms |
  | main's wrapper (two `get`s) | 33–35 ms | 34–49 ms |
  | this wrapper (`list` + two `get`s), `pi` | 45–54 ms | 49–50 ms |
  | this wrapper, `oc` | 47–55 ms | 47 ms |

  - The `list` adds about 15 ms; a prefixed name adds nothing.
  - On the plan's cache question: a miss is never fetched, because the listing says what is
    declared. So the remaining cost is the `list` itself, which calls no provider.
  - **No cache.** Keying one on "the directory's config files" would mean re-implementing
    fnox's discovery: `fnox.toml`, `.fnox.toml`, `.config/fnox.toml`, `fnox.local.toml`, profile
    files and `root = true`. A mistake there serves a stale scope, and 15 ms doesn't pay for that.
    Open question for the person.
- Tests:
  - `wrap.bats` (stub fnox): the prefix used and exported as `<VAR>`; `claude-code` →
    `CLAUDE_CODE__`; a failing prefixed name not replaced by the plain one; wrapping twice; one
    `list` per call and no `get` for an undeclared name.
  - `scope.bats` (real fnox, bash and zsh):
    - outside a project, pi gets `PI__KEY` and opencode gets `KEY`;
    - inside a project with `KEY`, pi gets the project's, in `sub/` and from `.config/fnox.toml`
      too;
    - a project's own `PI__KEY` beats its `KEY`;
    - a nearer directory's `KEY` beats a parent's `PI__KEY`;
    - the `list --sources` format the wrapper reads.
  - Forcing the prefix to always win made scope cases 2 and 4 fail.

## Section 3: the docs agree

- **stack/fnox AGENTS.md:**
  - layout (the new suites);
  - "Precedence" (rules 1–5 above, each with its test);
  - `fnox_wrap` (prefix, scope, wrapping again, the per-call steps, cost);
  - scripts use the generated config;
  - "Checking" (the real-fnox suites).
- **stack/fnox README:** every secret names its provider and has `env = "exec"`; "One tool's own
  value" (the prefix); wrapping again; a project's provider replaces yours; `list --sources`;
  troubleshooting rows.
- **stack/op:** AGENTS invariant 4 ("every secret names its provider"). README "fnox
  configuration": the bare-value claim corrected; a directory's provider replaces the package
  files'; the hook fetches on entering a directory, not on every `cd`; troubleshooting.
- stack AGENTS.md says nothing about fnox's rules; it is unchanged.

## Tests

- `timeout 300 bats packages/fnox/tests </dev/null`: 30/30 ok
  (`precedence` 7, `profiles` 5, `scope` 5, `wrap` 13).
- `timeout 300 bats packages/op/tests </dev/null`: 45/45 ok. Only op's docs changed.
- stack/git's suites were not run (outside this job's allowed set). Its change is guarded on
  `fnox.sh` and fnox being present, and `onboard.bats` has no fnox on PATH.

## Verification (the person, after the merge)

1. Open a new shell. `gh auth status` and `pi --list-models` work as before, with one Touch ID.
2. `type pi` shows `_fnox_wrap_run pi PI ANTHROPIC_API_KEY --`.
3. Add `PI__ANTHROPIC_API_KEY = { provider = "onepass", value = "op://<vault>/<item>/<field>",
   env = "exec" }` to `~/.config/fnox/pi.toml` and open a new shell. Check that pi alone gets it:
   `pi` works with that key, while `opencode`, if wrapped, still gets the shared one. Check without
   printing either key:
   `fnox list --sources | grep ANTHROPIC`.
4. In a project with its own `fnox.toml` declaring `ANTHROPIC_API_KEY`, pi gets the project's.
