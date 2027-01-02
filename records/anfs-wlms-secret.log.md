---
plan: vsm/04-secret
job: vsm-secret
created_at: "2026-12-12T21:26:41+08:00"
summary: the values file is ~/.config/fnox/secrets.toml (rjayroach/fnox 0.1.1, stack/fnox 0.4.5); vsm 0.4.0 (vsm secret add|ls; any command writes stale fnox providers); fnox 0.4.6 (idle_timeout 8h, paired with VSM_CACHE_TTL)
---

# Log: records/anfs-wlms-secret.md

Worked in `~/work/vsm-secret/{stack,rjayroach,docs}`, branch `vsm-secret`. Nothing installed,
pushed or merged; no `ppm install|remove`. Every test and manual check ran in a temp HOME with
every `XDG_*` inside it. The real fnox (mise's, 1.52) ran only there, on plain values and stub
providers. The real `op` never ran. The person's `~/.config`, `~/.local/state` and the live
checkouts were not touched (core's `link.sh` was read and sourced in a temp HOME, nothing more).

## What was built

### 0. The values file gets a standard name

- **rjayroach** `6d53193` (fnox 0.1.0 → 0.1.1): `git mv` `rjayroach.toml` → `secrets.toml` in
  `packages/fnox/home/.config/fnox/`; its header says why the name is standard (one source per OS
  user) and that `vsm secret add` writes it. The entries are unchanged.
- **stack** `5495297` (fnox 0.4.5): fnox's README ("Your secrets: secrets.toml"), AGENTS (the
  layer table, the paragraph on the name, the test layout), `config.toml`'s and `fnox.sh`'s
  comments; nvim's, op's and git's READMEs point at `secrets.toml` and `vsm secret add`. No
  `<source>.toml`, `rjayroach.toml` or `rws.toml` is left in stack.
  - `values.bats`: the values file is written in a source's fnox layer and linked as ppm links it.
    The two two-sources cases are one now: "two sources shipping secrets.toml: the higher one's
    replaces the lower one's whole" (the higher layer's file is the link; one import; the lower's
    names do not resolve; `list --sources` shows only the higher's). fnox suite 51 → 50 cases.
  - `fnox.sh`'s generated header comment changed, so every machine's generated config is rewritten
    once at the next shell (fnox's daemon then fetches each value once more).
- **The old link.** ppm's `meta_cleanup_stale` (core `installer.sh`) runs on every install of a
  layer and unlinks the tracker's files the layer no longer ships, through `anfs_unlink`, when they
  still point into the package (dangling included). Checked by sourcing core's `link.sh` in a temp
  HOME with a copy of the rjayroach checkout: a dangling `~/.config/fnox/rjayroach.toml` pointing
  into `packages/fnox/` is removed. So `ppm install -s rjayroach/fnox` should leave no dangling
  link (verification step 2 confirms it).
- vsm writes `<source>/packages/fnox/home/.config/fnox/secrets.toml` (section 1).

### 1. `vsm secret add NAME [--for CMD] [--item ITEM] [--vault V] [--field F] [--account A]`

stack `b421cbd`, then `bdb8e89` (vsm 0.4.0). New `lib/vsm/secrets.sh` (the values file,
the wraps file, the prefix, the insert and its check).

- **The source**: `vsm_source` (the one `~/.config/vsm`'s links lead into, else `VSM_SOURCE`, else
  the one user source); the file `<source>/packages/fnox/home/.config/fnox/secrets.toml`.
- **The line**: `NAME = { provider = "<account>", value = "<reference>", env = "exec" }`, inserted
  after the `[secrets]` table's last entry (comments and blank lines after it, and later tables,
  stay where they are); no `[secrets]` table: one appended. Written in place (`printf > file`), so
  the inode `~/.config/fnox/secrets.toml` links to is kept. No file yet: it is made with a header,
  and `packages/fnox/package.yml` (`version`, `author`) when missing; the output says
  `Then link it: ppm install <source>/fnox`. A `~/.config/fnox/secrets.toml` leading elsewhere is
  warned of. `Commit it: git -C <source> add <files> && ... commit`.
- **Checked before anything changes**: the new text in a temp file, read by the real fnox when it
  is on PATH (`fnox --config <tmp> list`, in an empty directory with an empty `FNOX_CONFIG_DIR`,
  its output never shown: its errors quote file lines), then by yq: the entry is exactly
  provider/value/`exec`, and every other entry and table is unchanged. yq alone is not enough: it
  takes a table defined twice, which fnox refuses ("duplicate key"; tested). A failure leaves the
  file alone and prints the line to add by hand (1).
- **NAME**: `[A-Z_][A-Z0-9_]*` without `__` (64). `--for CMD` (letters, digits, `-`, `_`, `.`):
  `<CMD>__NAME`, CMD upper-cased, other characters `_` (`claude-code` → `CLAUDE_CODE__`).
- **The reference**:
  - `--item ITEM` (title or id): in `--vault` (declared, there), else looked for in every declared
    vault that is ok or unstamped (`--account` narrows); none: 1; in two: 2, naming vault and id.
    The reference names it by title, by id when the title is not unique in the vault or has a `/`.
    Its field (`--field`, else the type's default from `ref`, read back with `ref_parse`) must be
    among the item's field names (1, listing them).
  - No `--item`: a new item in `--vault` (required: 64), titled as the declared name (`NAME`, or
    `<CMD>__NAME`); that title in the vault already: 73, with the `--item` command to use instead.
    The value through `item add`'s path, now `_vsm_item_create` (shared): a hidden prompt asked
    twice at a terminal, else stdin; `printf` into the plugin's stdin; `--trace` off around it.
    The item is made after the confirm, then the file written.
- **Refused**: a name any of the person's fnox files declares (top-level) already: 73 (the
  person's scope; a project's `fnox.toml` is another). A vault the plugin lists in
  `private_vaults` (Private, Personal), even a declared one: 1 (decision 7; added, see
  deviations).
- **Warns** when no installed package declares NAME for any command, or for CMD
  (`$XDG_STATE_HOME/fnox/wraps`): nothing would get it.
- Plan and confirm (`-y`, `-n`: reads no value, changes nothing; without a terminal and `-y`: 77).
  `--json`: `anfs_result` with `secret`, `for`, `item`, `vault`, `account`, `reference`, `file`,
  `created`.

### 2. `vsm secret ls [--dir PATH]`

- `SECRET STATUS FILE ITEM FOR`, `--json` adds `reference`, `account` (the secret's provider as
  written), `scope` (`person`, `project`); `for` is a list key. The rows: every secret of the
  person's files (and `--dir`'s project files) whose value is a reference of a loaded type, read
  by `refs.sh` as `item ls` reads them; profiles' secrets left out.
- **Which definition wins**: every name every file declares (plain values too, so a project's
  plain `ANTHROPIC_API_KEY` still shadows yours), ranked as `fnox.sh`'s `_fnox_wrap_declared`
  ranks files (0 for the person's, else the project directory's length + 1; `.config/fnox.toml`
  counts as its parent); the highest rank, then the first file in fnox's import order. `refs.sh`
  now keeps the files it read (`VSM_R_FILES`).
- **FOR**, as `_fnox_wrap_run` picks: for a command C reading V (the wraps file), `<PREFIX(C)>__V`
  when declared at a rank at least V's, else V. So `pi` is FOR `PI__ANTHROPIC_API_KEY` and not
  for `ANTHROPIC_API_KEY` when both are yours; inside a project declaring `ANTHROPIC_API_KEY`,
  pi and opencode are FOR the project's, and your `PI__…` is `unwrapped` there.
- **STATUS**: `shadowed` (not the winning definition), else `missing` (a declared vault of its
  account lacks the item, or the vault is missing from the backend), else `unwrapped` (no command
  gets it), else `unchecked` (its vault is not declared, or could not be listed), else `ok`.
- Each end shows the other: `item ls`'s `USED_BY` (`secrets.toml:NAME`) and `secret ls`'s
  `ITEM`. stack AGENTS.md has the keys.

### 3. Follow-ups from secrets/03

1. **Any vsm command writes stale providers** (`vsm_providers_refresh`, backend.sh): `account ls`,
   `vault ls|create|add`, `stamp`, `item ls|add|mv`, `secret add|ls` and `status`, after reading
   `accounts.yml`. Missing or not what `accounts.yml` and the settings give: written, and said
   once on stderr (`Wrote ~/.local/state/fnox/imports.d/vsm.toml: fnox's providers were stale,
   ...`; stdout stays the list or the JSON). Not written, and `vsm status` keeps its `providers
   fail` row: no `~/.config/vsm/accounts.yml` (not linked yet: writing would drop every
   provider), no account, an account whose type has no plugin here (it would drop that
   provider), a plugin or a setting that fails, `-n` (said: `-n: not written`). `init` and
   `config set|unset` write it as before. `vsm status` then shows `providers ok` after one run.
2. **`idle_timeout` 4h → 8h**: stack `c6a346c` (fnox 0.4.6), in stack/fnox's shipped
   `config.toml`, with the comment saying why. README "The cache" documents the pair (8h each; a
   shorter idle ends every value at the first long break, whatever vsm set), AGENTS "The cache"
   too. `cache.bats` pins it: the shipped config's `idle_timeout` equals `vsm.env`'s
   `#VSM_CACHE_TTL=8h`, and the real fnox's daemon loads the shipped config (two gets, one fetch).
   vsm's README says 8h.
3. **A project's secrets fetched once per project**: accepted; recorded in fnox's README ("The
   cache": "once per project, then cached there") and AGENTS.
4. **opencode's service and the desktop app**: nothing changed, nothing seen; no BACKLOG entry.

## Commits

- rjayroach: `6d53193` fnox 0.1.1 (section 0).
- stack: `5495297` fnox 0.4.5 (section 0); `b421cbd` vsm 0.4.0 (1, 2, 3.1); `c6a346c` fnox 0.4.6
  (3.2, 3.3); `bdb8e89` vsm: the private-vault refusal (still 0.4.0, unreleased on the
  branch).
- docs: this log; the plan's status; `records/dzgujhsh3o-vsm.md`'s plan list.

## Tests

From `~/work/vsm-secret/stack`, after the last commit:

| Suite | Result |
| --- | --- |
| `timeout 400 bats packages/vsm/tests </dev/null` | 93/93 ok, none skipped (78 before), 55 s |
| `timeout 400 bats packages/fnox/tests </dev/null` | 51/51 ok (51 before: values.bats one case fewer, cache.bats one more), 23 s |
| `timeout 400 bats packages/op/tests </dev/null` | 54/54 ok (its nested run of vsm's 93 against the 1password plugin passes), 69 s |

New or changed:
- vsm `secret.bats` (15): add by item (the exact file after: header, a comment, a trailing comment
  block and a profile table kept; the inode kept; `item ls` shows the other end; `status` lists it
  uncommitted); `--for` naming (`opencode`, `claude-code`), by id, `--field`; the first file and
  the layer's `package.yml`, `ppm install` said, not run; a name declared already (in
  secrets.toml, in another file of yours; a project's is not this scope); bad name or command, no
  item, two items, a field it lacks; a new item from stdin (value never in output, argv or the
  file), `--for` titles; `--vault` needed, a title there, `-n`, 77; at a terminal, `--trace`; the
  wraps warnings; a file fnox would refuse left alone (real fnox); `ls` with every status and the
  `for` filter; `--json` keys; `--dir` with the real fnox; the private vault.
- vsm `providers.bats` +1 (any command writes missing/stale providers once; `-n`; stdout clean;
  not before `accounts.yml` is linked) and the cache case reworked (an environment setting is
  written by the next command); `status.bats`' providers case reworked (missing and stale written
  by status; a type with no plugin stays stale and fails); `helper.bash`'s `providers_current`
  for `item.bats` and `vault.bats`, whose cases read a command's whole output; `cli.bats` lists
  `secret`.
- fnox `values.bats` (two cases into one: the higher source's `secrets.toml`), `cache.bats` +1.

## Deviations from the plan, and why

1. **A new item's title is the declared name** (`OPENAI_API_KEY`, `PI__OPENAI_API_KEY`): the plan
   names no title for it. The name is unique in the person's files, so the title is too, and the
   reference reads as what it is. `--item` with an existing item takes any title.
2. **`--account`** on `secret add`, as `item add` has it: the vault's account when two declare it.
3. **Two statuses more in `secret ls`**: `unchecked` (the item cannot be looked for: an undeclared
   or unreachable vault; calling it `missing` would be wrong) and `shadowed` (`--dir` and two
   files of the person's make it real; core's lists use `shadowed`).
4. **Plain values and profiles' secrets are not rows** of `secret ls`: a plain value points at no
   item, and fnox's wrapper reads the default profile. Plain values still count for which
   definition wins.
5. **`secret add` refuses a private vault** (decision 7), not in the plan's section 1: a person
   could declare Private in `vaults.yml`, and `secret add` is the command that would write the
   reference `vsm status` then fails on.
6. **The real fnox checks the new values file** when it is on PATH (plus yq): yq accepts TOML
   fnox refuses, so yq alone could let `secret add` break every fnox call.
7. **The providers rewrite is said on stderr** with `anfs_info` (not `anfs_warn`, not stdout): a
   list's stdout and `--json` must stay clean.

## Open questions

1. **The new item's title**: the declared name (deviation 1), or a `--title` (`OpenAI`) for
   people who browse the vault? Easy to add.
2. **`vsm status`'s `providers` detail** still says "vsm init writes it again" for the cases the
   automatic write leaves alone (a type without its plugin): right for those, but it could name
   the reason (no plugin for type X).
3. **The rewrite costs a fetch**: a rewritten `vsm.toml` changes fnox's config content, so every
   cached value is fetched once more (a Touch ID if op's session lapsed). Only when the file was
   stale, which is the point; noted.
4. **`secret ls` shows the person's own and a project's**, not another source's file loaded beside
   `secrets.toml` (any `~/.config/fnox/*.toml` is read, so it does show; it is just not called
   out). Fine while one source per OS user holds the file.

## For the person (after the merge)

1. `ppm install -s fnox vsm op rjayroach/fnox` (op's code did not change; installing it keeps the
   layered dependency in step). Then `ls -la ~/.config/fnox/`: `config.toml` and `secrets.toml`
   (a link into `rjayroach/packages/fnox/`), and **no `rjayroach.toml`**: ppm unlinks a file a
   layer no longer ships. If a dangling `rjayroach.toml` is still there, `ppm install -f
   rjayroach/fnox`, or remove the link by hand (`rm ~/.config/fnox/rjayroach.toml`: it is a link,
   the file is in git as `secrets.toml`).
2. A new shell (the generated config's import list changes: `secrets.toml` instead of
   `rjayroach.toml`).
3. `fnox list --sources`: `GH_TOKEN`, `AVANTE_ANTHROPIC_API_KEY`, `ANTHROPIC_API_KEY`,
   `NVIDIA_API_KEY`, each from `~/.config/fnox/secrets.toml` (names only).
4. `grep idle_timeout ~/.config/fnox/config.toml`: `"8h"`. A running daemon keeps its old
   timeout until it exits: `fnox daemon stop` and `fnox --if-missing error daemon stop` once.
5. `vsm status`: one line on stderr if the providers were stale (then not again); every row ok.
6. `vsm secret ls`: the four secrets, each `ok` with its commands (`GH_TOKEN` gh;
   `ANTHROPIC_API_KEY` opencode pi; `AVANTE_ANTHROPIC_API_KEY` nvim; `NVIDIA_API_KEY` opencode
   pi), or `unwrapped` for a name no installed package declares.
7. The plan's checks: `vsm secret add OPENAI_API_KEY --item <an item>` (no `--vault` needed when
   one declared vault has it; `--field` if its field is not `credential`), then `vsm secret ls`:
   `ok`, for opencode and pi. `vsm secret add NVIDIA_API_KEY --for opencode --item <another>`:
   `OPENCODE__NVIDIA_API_KEY`, for opencode alone, and `NVIDIA_API_KEY`'s row loses opencode.
   Each says what to commit: `git -C ~/.local/share/anfs/sources/rjayroach add
   packages/fnox/home/.config/fnox/secrets.toml && git -C … commit`. Then `opencode service
   restart` through the wrapper so its service has the new key.
8. `vsm item ls`: the two items' `USED_BY` show `secrets.toml:OPENAI_API_KEY` and
   `secrets.toml:OPENCODE__NVIDIA_API_KEY`.
