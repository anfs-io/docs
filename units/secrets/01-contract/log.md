---
plan: secrets/01-contract
branch: secrets-01 (stack, docs)
date: 2026-12-12
---

# Log: secrets/01-contract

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

Decision 4 and `fnox_wrap` are unchanged, pending the person's decision.

## Tests

- `timeout 300 bats packages/fnox/tests </dev/null`: 14/14 ok (5 new in `profiles.bats`, 9 in
  `wrap.bats`). One expectation of case 3 was changed on purpose, and the case then failed, so the
  test can catch a change.
