---
type: item
id: anfs-d2h7
title: "vsm item, and 01/02's open questions"
kind: plan
state: done
unit_id: dzgujhsh3o
created_at: "2026-12-12T19:48:11+08:00"
objective: "`vsm item` lists, adds and moves the items in the person's declared vaults, each beside the fnox references that use it; vsm status catches references to undeclared vaults; and vsm 01/02's open questions are closed"
---

# Plan 03: vsm item, and 01/02's open questions

The unit: `records/dzgujhsh3o-vsm.md`, decision 12 (`vsm item` beside `vsm secret`). The unit's old plan 03 is
split (with the person, 2026-12-12): **03-item** here, now, since nothing in it depends on the
layout of the person's values files; **04-secret** (`vsm secret add|ls`, writing the values file)
after `records/9s74kxc69o-secrets.md` 03.

## Context: read these first

- `records/dzgujhsh3o-vsm.md` (decisions 7, 10, 11, 12; the contract and commands tables), and the logs
  `records/anfs-yp0x-core.log.md`, `records/anfs-51nf-1password.log.md` (the code as built, open questions).
- stack/vsm: `home/.local/bin/vsm`, `home/.local/lib/vsm/{backend,files,plugin,source}.sh`,
  `tests/` (`helper.bash`, the `fake` plugin), README.
- stack/op: `home/.local/lib/vsm.d/op/1password.sh`, `tests/vsm-plugin.{bash,bats}` (which reruns
  vsm's suite against the real plugin with a stubbed `op`).
- stack/fnox's AGENTS.md: precedence, and `fnox list --sources` (names each secret's file; calls no
  provider; secrets/01).
- core's AGENTS.md: "The Command Line", "Lists and --json", tool rules
  (`records/hrm27yxj8v-tool-compliance-review.md` in docs).

## 1. The plugin: items

| Function | Does |
| --- | --- |
| `<type>_item_list <account> <vault>` | one JSON array: `id`, `title`, `category`, `fields` (labels only), `updated`. Never a value: the plugin drops them before printing (1Password: `op item list --vault`, then `op item get` per item piped through a filter that keeps labels; or `op item list --format json` if it carries enough) |
| `<type>_item_create <account> <vault> <title> <field>` | the value on stdin, never argv; category the backend's API-credential kind (1Password: `API_CREDENTIAL`, field `credential`) |
| `<type>_item_move <account> <item> <from> <to>` | 1Password: `op item move` (check it exists in op 2.39 and what it keeps: the id changes). A backend without a native move: create then delete, in its plugin, and only delete after the create is confirmed |

- Capabilities (decision 11): `item_move` is declared when native; vsm says when a plugin has
  none and stops.
- The fake plugin gets all three, with items kept in its fixture files.

## 2. `vsm item ls [VAULT] [--account A]`

- Every declared vault (or the one named), through the plugin. Columns, core's list rules:
  `item`, `status`, `vault`, `account`, `fields` (labels, comma-joined), `updated`, `used by`.
- `used by`: from the fnox configs the person's shell uses (the generated config, so every file it
  imports), via `fnox list --sources` plus the references' `op://<vault>/<item>/<field>` (read the
  toml for the reference, never resolve it). Shown as `<file>: <NAME>` (`pi.toml: ANTHROPIC_API_KEY`).
  Match on vault and item title (and id, if a reference uses one).
- Status: `ok` (used), `unused` (nothing references it). A reference to an item the vault doesn't
  have is a row too: `missing`, with `item` the referenced title and `used by` filled.
- `--json`: an array of those, `fields` and `used by` as arrays.
- How references are parsed lives in vsm (decision 11: the backend's reference form is the plugin's
  `ref_vault`; add a `ref_parse` returning vault, item, field if the 1Password plugin needs it).

## 3. `vsm item add NAME --vault V [--field F]`

- The vault must be declared. The value from a hidden prompt at a terminal (`read -s`, asked
  twice), or from stdin when piped. Never argv, never echoed, never logged.
- Plan and confirm (`-y`, `-n`), as `vault add` does. Refuses a title the vault already has.
- Prints the reference to put in a values file (`op://V/NAME/credential`), and says that
  `vsm secret add` (04) will write it.

## 4. `vsm item mv ITEM --to V [--from V]`

- Both vaults declared; `--from` needed only when the title is in more than one declared vault.
- The plan shows: the move, and every reference it rewrites (file, name, old → new), found as in 2.
- Rewrites references only in files in the person's source checkout that vsm can find (the link's
  target); a reference in a file vsm can't write (a project's `fnox.toml`, another source) is listed
  as "rewrite by hand". Edits with a minimal text replacement of the `op://…` string, so comments
  and layout are kept; says what to commit, as `vault add` does.
- A reference that used the item's id is rewritten to the new id.
- After the move: `fnox daemon clear` advice (a cached old reference), printed, not run.

## 5. `vsm status`: references to undeclared vaults

- A new check, `references`: every `op://` reference in the person's fnox files whose vault is not
  in `vaults.yml` is a `warn` naming file, name and vault (today `GH_TOKEN` in `rjayroach`).
- `--dir PATH` (01's open question 3): also check the fnox config that applies in PATH (its
  `fnox.toml` and parents, as `fnox list --sources` there shows). Default: the person's files only.

## 6. 01/02's open questions (decided with the person, 2026-12-12)

1. **Declined accounts:** `vsm init` records a refusal in `accounts.yml` under a top-level
   `ignore:` list of backend ids (the file becomes a map: `accounts:` and `ignore:`; read the old
   plain-list form too, and rewrite it on the next write). `init` no longer offers them, and without
   a terminal no longer exits 64 for them. `vsm init --all` offers them again.
2. **`status --dir`**: section 5.
3. **jq:** the 1Password plugin parses op's JSON with yq (core always installs it); no jq anywhere
   in stack/vsm or the plugin. Mind the yq 4.52 quirks secrets/02 hit (a literal after an empty
   `select` still prints; no `if/then`).
4. **Touch ID:** the person saw no extra prompts. No caching.
5. **`depends: [anfs]`** on stack/vsm: kept (dependencies are declared).

## Out of scope

- `vsm secret` (04, after secrets/03); writing a values file beyond rewriting references in `mv`.
- The cache lifetime setting (secrets/03 adds `VSM_CACHE_TTL`).
- Spaces, ssh.

## Test Spec

- stack/vsm (`tests/`, the fake plugin): `item ls` columns, `ok`/`unused`/`missing`, `--json`,
  `used by` from a fixture fnox config (with `fnox list --sources` stubbed or the real fnox in the
  temp HOME on plain values); `item add` from stdin, refusals (undeclared vault, existing title),
  the value never in argv (`ps`-free check: the fake plugin records its argv); `item mv` plan,
  rewrite of a reference in a source file, "by hand" for an outside file, id references; `status`
  `references` warn and `--dir`; `init`'s `ignore:` and the old list form; no `jq` in the code (a
  grep test).
- stack/op: the plugin's three item functions against the stubbed `op` (vsm-plugin.bash), values
  dropped from `item_list` output (a fixture with a value; assert it is absent); yq instead of jq;
  the suite that reruns vsm's tests against the real plugin still passes.
- Run only: `timeout 300 bats packages/vsm/tests </dev/null` and
  `timeout 300 bats packages/op/tests </dev/null`. Never the whole stack suite, cim or pmm. Never
  the real `op`.

## Verification (the person, after the merge)

1. `ppm install -s vsm op`, new shell.
2. `vsm item ls`: Anthropic `ok` (used by nvim.toml and pi.toml), NVIDIA `ok`, github `unused`
   (GH_TOKEN reads the one in `rjayroach`).
3. `vsm status`: a `references` warn for `GH_TOKEN` in `rjayroach`.
4. `vsm item mv github --to rjayroach-dev --from rjayroach` would need `rjayroach` declared; or
   point GH_TOKEN at `rjayroach-dev/github` by hand, then `vsm status` is clean. (The person's
   call; secrets/03 also handles it.)
5. `vsm init`: decline nothing new; it doesn't ask again about accounts declined before.
