---
plan: vsm/03-item
job: vsm-item
created_at: "2026-12-12T20:23:17+08:00"
summary: stack/vsm 0.2.0 (vsm item ls|add|mv, status's references check and --dir, init's ignore:), stack/op 0.3.0 (the 1password plugin's items, yq instead of jq); tested with the fake plugin and with the 1password plugin against a stubbed op
---

# Log: records/anfs-d2h7-item.md

Worked in `~/work/vsm-item/stack` and `~/work/vsm-item/docs`, branch `vsm-item`. Nothing
installed, pushed or merged. Every test and manual check ran in a temp HOME with every `XDG_*`
inside it. The real fnox (mise's, 1.52.0) ran only there, on plain values, with `HOME` and
`FNOX_CONFIG_DIR` checked first. The real `op` ran only as `op item <cmd> --help` (move, list,
get, create, delete), plus `op --help` and an `op --version` (2.39.0), which touch no account.

## What was built

Commit: stack `ac1ac68` (vsm 0.2.0 and op 0.3.0 together: vsm 0.2 requires the plugin's new
operations, so the two go in one commit).

### 1. The plugin contract: items

| Function | Prints / does | Required |
| --- | --- | --- |
| `ref_parse <ref>` | TSV `vault item rest`: the item as written (a title or an id), the rest after it as written (`[section/]field[?attribute=…]`) | yes |
| `ref <vault> <item> [rest]` | the reference; no rest: the type's default field (`credential`) | yes |
| `item_list <id> <vault>` | one JSON array of `{id, title, category, fields, updated}`; `fields` the labels of the fields that hold something; never a value | yes |
| `item_create <id> <vault> <title> [field]` | the value on stdin; prints the new id | yes |
| `item_move <id> <item id> <from> <to>` | prints the id after the move | with the `item_move` capability |

- `plugin.sh`: the four required; a capability's operation (`vault_stamp`, `item_move`) required
  when the plugin's capabilities say it. `vsm_call` runs every `item_*` operation with tracing
  off, so `vsm --trace` never prints a value a plugin holds.
- **The fake plugin** has all of them, items in `$VSM_TEST_BACKEND/items/<account>/<vault>.tsv`
  (id, title, category, updated, then label and value per field; ids `ITEM<n>` from `next-id`,
  shared with the op stub). It logs every item operation's arguments to `argv.log`
  (`plugin_argv`), which the tests search for the values.
- **The 1Password plugin**: `item_list` is `op item list --vault V | op item get -`, piped
  straight into `yq`, which keeps id, title, category, `updated_at` and the labels of the fields
  with a value: the values never reach a variable, the output or an argument. `item_create` is
  `op item create --vault V --format json -`, an `API_CREDENTIAL` whose JSON template (title, the
  field, its value, escaped in bash) is on op's stdin; op's answer, which has the value, is read
  for `.id` only. `item_move` reads the item's title (`op item get <id> --vault <from>`, into
  yq), runs `op item move <id> --current-vault <from> --destination-vault <to> --format json`,
  takes the new id from op's answer, else looks it up by title in `<to>`.
- **`op item move` in op 2.39** (from its help): exists, alias `mv`, flags `--current-vault`,
  `--destination-vault`, `--reveal`. It "creates a copy of the item in the destination vault and
  deletes the item from the current vault. As a result, the item gets a new ID"; the original
  goes to Recently Deleted. The help does not say whether it prints the item, hence the lookup.

### 2. `vsm item ls [VAULT] [--dir DIR]`

`ITEM STATUS VAULT ACCOUNT FIELDS UPDATED USED_BY`, `--json` adds `id` and `category`, `fields`
and `used_by` are list keys (arrays in JSON). STATUS `ok`, `unused`, `missing` (a reference to an
item the vault lacks; `ITEM` the title or id it names, `used_by` filled). A vault that is missing,
unreachable or of an unknown account is warned of and skipped; an undeclared `VAULT` is 1.

References come from `lib/vsm/refs.sh`: the person's files (every `~/.config/fnox/*.toml`,
`$XDG_STATE_HOME/fnox/imports.d/*.toml`, and the generated config's `import` list), each secret
read with yq (top level, and profiles as `profiles.<p>.<NAME>`), and kept only when a plugin's
`ref_parse` takes its value (so a plain value is dropped as it is read; a value with a tab or a
newline never leaves yq). A reference belongs to the account its provider names, when that is an
account of its type; else (a values file's own `onepass`) to every account of the type. It
matches an item by title or by id.

### 3. `vsm item add NAME --vault V [--field F] [--account A]`

The vault must be declared and there (missing: says `vsm vault create`); a title the vault has is
73; a `/`, tab or newline in the title or field is 64. Plan, confirm (`-y`, `-n`: `-n` reads no
value). The value: at a terminal a hidden prompt, asked twice (two that differ: 1); else all of
stdin, one final newline (and CR) dropped; empty: 1. It goes to the plugin with
`printf '%s' "$_VSM_VALUE" | vsm_call ... item_create` (printf is a builtin: in no process's
argv), tracing off around it, the variable cleared after. Prints the reference and a values-file
line (`<NAME> = { provider = "roteoh", value = "op://…", env = "exec" }`), saying `vsm secret add`
will write it.

### 4. `vsm item mv ITEM --to V [--from V] [--account A] [--dir DIR]`

ITEM is a title or an id. `--to` declared and there; the item is looked for in `--from`, else in
every other declared vault of `--to`'s account (more than one: 2, naming each vault and id; in
`--to` already: 73; nowhere: 1). The target has an item of that title: 73 (its references could
not tell them apart). A type without `item_move`: 69.

The plan: `MOVE`, then a `REWRITE` or `BY HAND` line per reference (file, name, old -> new; a
reference by id shows `<new id>`). `REWRITE` is a person's file whose `~/.config/fnox` link
resolves into the source `~/.config/vsm`'s links lead to; everything else (a project's
`fnox.toml`, another source's file, a plain file) is by hand. After the move, the reference string
is replaced in place (as a TOML `"…"` or `'…'` string; the file's comments and layout stay, its
inode too), a reference by id gets the new id, `Commit it: git -C <source> add <files>` is
printed, every by-hand reference is warned with its exact new value, and `fnox daemon clear` is
advised (not run) when any reference changed.

### 5. `vsm status`: `references`, and `--dir`

The `private vault` check and the new `references` check read the same references (the person's
files; with `--dir`, also the directory's project files). `references` warns, a row per reference
whose vault no declared vault of its accounts has (or whose type has no account), skipping those
already a `private vault` fail. A clean run: `references ok every reference in
~/.config/fnox/*.toml is to a declared vault`.

`--dir DIR` (also on `item ls` and `item mv`): `fnox list --sources` run in DIR with
`FNOX_CONFIG_DIR` an empty temp directory, so fnox names only the directory's project files and
their parents' (with the global config it would list the person's files too; without any it
says "No configuration file found", which vsm takes as none). The `Source File` column is read as
stack/fnox's `fnox.sh` reads it. Without fnox on PATH: 69; not a directory: 64.

### 6. 01/02's open questions

1. **Declined accounts**: `accounts.yml` is a map, `accounts:` and `ignore:` (backend ids). The
   plain list is still read; the next write puts an `accounts:` line before its first entry
   (text, so the header comments stay), then edits with `yq -i`. `init` at a terminal records a
   "no" (`IGNORE  account <url> (...)` in the plan); the declined are not offered, and said
   (`Declined before, not offered (vsm init --all offers them): …`); without a terminal they no
   longer make it exit 64. `--all` offers them again; `--add` takes one (the plan says `declined
   before`) and takes it off the list, which goes when empty. `ignore:` is checked on read
   (a non-list, a non-string entry, an unknown top-level key: errors with lines).
2. **`status --dir`**: section 5.
3. **jq**: none in stack/vsm or the 1Password plugin; op's JSON is read with yq, and so is the op
   stub's input (`tests/vsm-plugin.bash` writes its JSON in bash). vsm's test helper puts a `jq`
   that fails and logs first on PATH (macOS has `/usr/bin/jq`), and both suites grep the code for
   a `jq` call. The yq 4.52 quirk bit once in a probe (`select` then an object with a literal
   gave `{"t":"lit"}`): every filter is `[.[] | select(…)] | map(…)`, and `accounts.yml`'s
   `ignore` is typed before it is iterated, never selected then literal.
4. **Touch ID**: nothing changed. `item ls` adds an `op item list` and an `op item get -` per
   declared vault; `item mv` lists the items of the account's declared vaults to find it.
5. **`depends: [anfs]`**: kept.

### Docs

stack/vsm README (the files, the commands, "References: where vsm reads them", the contract);
stack AGENTS.md (`vsm item list`'s keys, `references` among `status`'s checks); `docs/pde.md`;
stack/op README (what the plugin runs for items) and AGENTS.md (the op facts it relies on, yq not
jq and the quirk, `op item get -` carries values).

## Deviations from the plan, and why

1. **`item ls --account A` is the list's key filter, `--account=A`**, not an option: core's
   list rules refuse an `--opt` named like a key (`account` is a column). It filters after the
   backends are asked, so it saves no `op` call.
2. **`USED_BY` and `pi.toml:ANTHROPIC_API_KEY`**, not `used by` and `pi.toml: ANTHROPIC_API_KEY`:
   a header is one word in `--table`, and a list key's items are split on spaces by
   `anfs_table`. For the same reason **a field label's spaces are `_`** (`valid_from`), and
   `fields` is space-separated in the table, not comma-joined. Open question 1.
3. **The references are read from the files, not taken from `fnox list --sources`** for the
   person's files. fnox lists only the winning definition of a name (the first import), so a
   shadowed reference (the same name in two values files) would be missed, and `item mv` would
   leave it pointing at the old vault. vsm reads every file fnox imports (the generated config's
   list, and the globs it is built from), which covers what fnox lists and the shadowed ones.
   `fnox list --sources` is used where only fnox knows the files: a directory's project config
   (`--dir`).
4. **`--dir` is also on `item ls` and `item mv`**, not only `status`: plan section 4 lists "a
   project's `fnox.toml`" as by hand, which needs a way to name the project.
5. **`ref_parse`'s third field is the rest of the reference as written** (section, field,
   attribute), not just the field, and **`ref` takes it back**: so a rewrite keeps
   `section one/token?attribute=otp` whole.
6. **`item_create` takes the field as optional and prints the id**; vsm passes `--field` or
   nothing, and the plugin's `ref` gives its default field for the plan line.
7. **`item mv` refuses a target vault that has the title already** (73), and a move across
   accounts is not possible (`--from` is looked for in `--to`'s account): `item_move` takes one
   account.
8. **`vsm --trace` runs item operations untraced** (not in the plan): a plugin may hold a value in
   a variable (the fake plugin does, reading its backend file), and `set -x` would print it.
9. **The 1Password plugin reads the item's title before the move** (one more `op item get`), so
   it can find the new id when op prints nothing.

## Tests

From `~/work/vsm-item/stack`:

- `timeout 300 bats packages/vsm/tests </dev/null`: **73/73 ok**, none skipped (48 before).
  New: `item.bats` (16: ls's columns and statuses, `--json`, a vault, filters, `onepass` and
  profile references, `--dir` with the real fnox, fnox missing; add from stdin, `--field`, the
  refusals, `-n`/77, at a terminal twice and differing, `--trace`; mv's plan, rewrites by title
  and by id with layout kept, by hand for another source's file and a project's, ambiguous titles
  and `--from`, the refusals), `status.bats` +2 (`references`; `--dir` with the real fnox),
  `init.bats` +4 (`ignore:` recorded, not offered, `--all`, `--add`; the plain list read and
  rewritten with its comments; the first run records nothing; `ignore:` checked), `plugins.bats`
  +2 (`item_move` required only when declared, 69 without it; an unreadable item list),
  `cli.bats` +1 (no `jq` call) and completion of the map form.
- `timeout 300 bats packages/op/tests </dev/null`: **51/51 ok** (45 before), about 50 s. New in
  `vsm-plugin.bats`: `item_list` drops the values (a fixture with values; asserted absent), and
  makes no second call for an empty vault; `item_create` (the value with a quote and a backslash
  arrives whole, never in op's argv; only the id printed); `item_move` (the id from op's answer,
  and looked up when op prints nothing); `ref_parse`/`ref`; vsm's item commands through op (every
  call names the account, no token, no value in argv); no `jq` call in the plugin or the stub.
  The nested run of vsm's whole suite (73) against the plugin passes.

## Open questions

1. **A list key's items cannot hold a space** (`anfs_table` splits them on spaces), and a header
   is one word. `used_by` and `fields` work around it (`file:NAME`, `_` for a space in a label).
   A way for a list key to carry items with spaces (another separator) would let `used by` read as
   the plan wrote it. A core (`lib/anfs/table.sh`) question, not reported yet.
2. **`op item move`'s output** is not known (the help says nothing); the plugin copes either way.
   The first real `vsm item mv` shows whether op printed the item (no extra `item get` in a
   `-d` run would mean it did).
3. **Concealed values in `op item get --format json`**: the plugin assumes they are there (op
   prints them in JSON) and never lets them out of the pipe into yq; nothing depends on it.
4. **References by vault id** (`op://<vault uuid>/…`) are not matched to a declared vault: vsm
   knows vaults by name. None of the person's files uses one.

## For the person (after the merge)

`ppm install -s vsm op` (the layered-dependency bug), new shell. vsm 0.2.0 needs op 0.3.0's
plugin (it requires `ref_parse`, `ref`, `item_list`, `item_create`): with the old plugin every
vsm command stops naming what it lacks. Then the plan's verification steps.
