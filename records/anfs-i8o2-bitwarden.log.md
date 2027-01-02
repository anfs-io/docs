---
plan: vsm/05-bitwarden
job: vsm-05
created_at: "2026-12-15T06:31:28+08:00"
summary: stack 12c839b (vsm 0.8.0, 1password 0.7.2: a fnox provider per vault, vault record) and 5aa601f (bitwarden 0.3.0, git 0.4.1: vsm's bitwarden plugin, the bitwarden tool, the session in the keychain and its agent); live login and unlock left to the person
---

# Log: records/anfs-i8o2-bitwarden.md

Worked in `~/work/vsm-05/stack`, branch `vsm-05` off main f9705dd (cli/09's last stack commit);
main did not move, so the rebase was a no-op; fast-forwarded into the live checkout, the worktree
and branch removed. Not pushed. Core untouched. No `bw login`/`unlock`, no keychain write, no
real `op`: every test in a temp HOME with every `XDG_*` inside it, bw a stub, the keychain files
(`BITWARDEN_TEST_KEYCHAIN`), the service manager a stub. On the machine: only `bw --version` and
`bw status` (unauthenticated) and `bw <cmd> --help`. `ppm install bitwarden` (0.3.0) was **not**
run: it would write and load the agent's service; the person does it in the live test.

## What was built

### stack/vsm 0.8.0 (12c839b): a provider per vault (decided 6)

- **The contract**: capability `vault_provider` (requires the op `vault_record`). vsm then writes
  no account provider for that type, but `[providers.<account>-<vault>]` per declared vault (the
  name lower-cased, other characters `-`), from `provider <id> <ttl> <max> <vault> key=value...`,
  the keys being the vault's own in `vaults.yml` (`vault_keys`). A vault whose keys are missing,
  a duplicate name or a failing plugin: a comment. `ref_parse <ref> <provider> [vault]`: for a
  `vault_provider` type a value is read only through a declared vault's provider, and vsm gives
  the vault.
- `vsm vault record <vault>`: the plugin's `vault_record` keys into the source's `vaults.yml`
  (yq, comments kept), then the providers. `vault add` and `vault create` record after making or
  finding the vault (plan line `RECORD`). `vsm status`: `warn` for a vault whose keys are not
  recorded.
- `secret add` writes the vault's provider; `item mv` rewrites the provider (`NAME  old: ref ->
  new: ref`), in the secret's own entry only (`vsm_entry_rewrite`, `[secrets]` or
  `[profiles.<p>.secrets]`).
- README (providers, the contract, `vault record`, testing), records/dzgujhsh3o-vsm.md decision 6 amended.

### stack/bitwarden 0.3.0 (5aa601f)

- **The plugin** (`~/.local/lib/vsm.d/bitwarden/bitwarden.sh`): an account is a bw login by
  profile (`default`: bw's own directory; else `<bw's directory> <profile>`, fnox's `profile`);
  a vault is a shared folder (an organization's collection); `vault_create` makes it in the
  account's one organization with its maker as a managing member (none or several
  organizations: says to use the web vault); `item_create` makes a Login (password, username,
  notes, else a hidden custom field), base64 JSON on bw's stdin; `item_move` swaps collections
  within one organization (`bw edit item-collections`, the id kept); private vault "My vault";
  no stamp. Every bw call: `--nointeraction`, the session in bw's environment only.
- **The library** (`~/.local/lib/bitwarden/session.sh`): profiles, the keychain (through fnox's
  keychain provider on a private config in `$XDG_STATE_HOME/bitwarden/keychain/`, service
  `anfs-bitwarden`; an ended entry is overwritten with `locked`, as fnox cannot delete), the
  record (`$XDG_STATE_HOME/bitwarden/session`: profile, since, until, boot), lock, fnox's import.
- **The tool** `bitwarden`: `status` (detail view: account, profile, state, until, left, server,
  agent, api_key), `unlock`, `lock`, `login [--apikey] [email]`, `logout`, `apikey set|rm`,
  `agent`, `config`. Settings: `BITWARDEN_SESSION_TTL` (12h), `BITWARDEN_PROFILE` (default),
  `BITWARDEN_SERVER`.
- **install.sh**: post_install writes `imports.d/bitwarden.toml` and the agent's service (core's
  `service.sh`: `io.anfs.bitwarden` / `anfs-bitwarden.service`, `bitwarden agent`) and loads it;
  post_remove locks, removes both. The onboard step stays a stub (out of scope), its text now
  "not applied yet (bitwarden login, then bitwarden unlock)"; git 0.4.1's onboard test follows.

## How unlock and the session work

1. `bitwarden unlock` (needs a terminal: 77 without) runs `bw unlock --raw` with no `BW_SESSION`
   in its environment; bw prompts for the master password itself. The key goes on fnox's stdin
   into the keychain (`fnox set BW_SESSION --provider keychain`), the record gets its end
   (now + `BITWARDEN_SESSION_TTL`, or 0 for `none`) and this boot's id, `imports.d/bitwarden.toml`
   is written if it differs, then `bw sync`. Unlocking another profile locks the first.
2. **Readers**: fnox's providers get `BW_SESSION` from the config secret
   `{ provider = "anfs-bitwarden-session", value = "BW_SESSION", env = false, if_missing =
   "ignore" }` (no command gets it in its environment; while locked, other secrets still
   resolve). vsm's plugin calls `bitwarden_session`: a shell's `BW_SESSION`, else the kept one if
   it is this profile's and not ended.
3. **Ends**: `bitwarden lock` (`bw lock`, the entry ended, the record removed, `fnox daemon
   clear`); the timeout (the agent checks every 30 s; any reader also treats it as ended and
   locks); logout (the agent's TERM trap locks); restart (the agent locks at start, i.e. login;
   and a record from another boot, `kern.boottime` / `boot_id`, reads as ended, agent or not).
4. The master password is never stored. The API key (`apikey set`: the secret hidden or from
   stdin) is kept in the keychain and given only to bw's environment by `login --apikey`; it logs
   in without 2FA and leaves the vault locked.

## Decisions made here

- The keychain is reached through fnox's keychain provider, not `security`/`secret-tool`: fnox
  then owns the entry it reads (no macOS prompt for its own item), and Linux goes through the
  Secret Service by fnox's code. Delete is "overwrite with `locked`".
- "Cleared at login" is the agent locking at start (RunAtLoad), plus the boot id check, so a
  session never outlives the boot even with the agent gone.
- `login` (at a terminal) keeps the session as `unlock` does; `--apikey` leaves it locked.
- Bitwarden's private vault is "My vault"; vsm's tests of private vaults by kind are tagged
  and left out of the nested run, covered by the plugin's own tests.

## Found

- **vsm's test helper ran the fake plugin for everyone**: `tests/helper.bash` unset every
  `VSM_*`, `VSM_TEST_PLUGIN` too, so stack/1password's "vsm's suites with the 1password plugin"
  (since vsm/02) had been running the fake plugin. Fixed (kept, exported); 1password then had 2
  real failures (init's plan text), fixed by parametrising (`test_remote`).
- `anfs tool check bitwarden`: one `fail`, `onboard` (the product's name is the tool's): BACKLOG.

## Tests

Named files only, each with `timeout` and `</dev/null`:

- `bats packages/vsm/tests`: 93/93 (fake plugin). With `VSM_TEST_PLUGIN` = 1password's: 93/93;
  bitwarden's with `--filter-tags` (its `PLUGIN_SKIP_TAGS`): 73/73.
- `bats packages/1password/tests`: 54/54 (its nested run now really uses the 1password plugin).
- `bats packages/bitwarden/tests`: 31/31 (17 tool/hooks/library, 14 plugin incl. the nested
  vsm run and the real fnox loading the per-vault providers and the session's keychain secret).
- `bats packages/git/tests/onboard.bats` (`ANFS_REPO` = core): 24/24.
- `anfs tool check`: vsm all ok; bitwarden all ok but `onboard` (above).
- No failure on main to compare: none failed.

## Leftovers

In BACKLOG ("vsm/05's leftovers"): onboarding's apply step; one session at a time; what was not
tried live (bw's prompt inside `$(...)`, the keychain on Linux, a macOS prompt after a fnox
upgrade, collections on the Free plan, membership); the agent locking on any restart of itself
(a reinstall locks a live session). Upstream: fnox's `--session` in bw's argv.

## Live test (the person)

Run in order on the Mac. Each step: what you should see.

1. `ppm install bitwarden` — installs 0.3.0, prints "Bitwarden: bitwarden login, then bitwarden
   unlock ...". `launchctl print gui/$(id -u)/io.anfs.bitwarden | grep -E 'state|pid'` shows
   `state = running` and a pid. `cat ~/.local/state/fnox/imports.d/bitwarden.toml` shows the
   `anfs-bitwarden-session` provider and the `BW_SESSION` secret.
2. `bitwarden status` — `State: logged out`, `Agent: running`, `API key: none`.
3. `bitwarden login you@example.com` — bw asks the master password and 2FA; then "Logged in and
   unlocked you@example.com until HH:MM". `bitwarden status`: `State: unlocked`, `Until`, `Left:
   12h` (or 11h59m).
4. `ps -A -o args | grep -c '[b]w .*--session'` while nothing runs: 0 (the brackets keep grep from counting its own command line). `env | grep -c BW_SESSION`:
   0 (no shell has it). `cat ~/.local/state/bitwarden/session`: profile, since, until and boot
   lines only, no key.
5. In the web vault, make an organization if there is none (Free: up to two collections). Then
   `vsm init` (the login appears as account `default`, `bitwarden.com`), and
   `vsm vault add <you>-dev --purpose dev -y` — plan lines `CREATE` and `RECORD`; `vaults.yml`
   in your source gets `collection: <uuid>`; "Commit it". In the web vault the collection shows,
   you a manager. (Two organizations: vsm says to make it by hand, then `vsm vault add` finds it.)
6. `printf %s 'test-value' | vsm item add VsmTest --vault <you>-dev -y` — prints
   `VsmTest/password`; the web vault shows a Login `VsmTest` in the collection.
   `vsm secret add VSMTEST_KEY --item VsmTest --vault <you>-dev -y` — writes
   `VSMTEST_KEY = { provider = "default-<you>-dev", value = "VsmTest/password", env = "exec" }`.
7. A new shell, then `fnox get VSMTEST_KEY | wc -c` — 10 (the value's length; never print it).
   macOS may ask once to let fnox read the keychain item: allow it (if it asks every time, say
   so: that is a finding).
8. `vsm item ls <you>-dev` — `VsmTest  ok ... password ... secrets.toml:VSMTEST_KEY`.
   `vsm status` — every row ok (or `uncommitted` warn until you commit).
9. `bitwarden lock` — "Locked". `bitwarden status`: `State: locked`. `fnox get VSMTEST_KEY`
   fails (bw is locked), and other fnox secrets still resolve.
10. `BITWARDEN_SESSION_TTL=2m bitwarden unlock` — "until HH:MM" two minutes on; wait ~2.5 min:
    `bitwarden status` shows `locked` (the agent locked it; `tail ~/.local/state/bitwarden/agent.log`
    says "the session ended (timeout): locked").
11. `bitwarden unlock`, then log out of macOS and back in (or reboot) — `bitwarden status`:
    `locked`.
12. Optional, unattended: `bitwarden apikey set --client-id user.<…>` (the secret asked hidden),
    `bitwarden logout`, `bitwarden login --apikey` — "Logged in as … with the API key; locked",
    no 2FA asked; `bitwarden unlock` next.
13. Clean up: `vsm` has no item rm: delete `VsmTest` in the web vault, remove the
    `VSMTEST_KEY` line from your `secrets.toml`.

Report back anything that differs, especially steps 3 (bw's prompt visible), 7 (keychain
prompt), 5 (collection made and visible) and 10-11 (the agent).

## Live test, 2026-12-15 (the person)

- Steps 1-4 ok (step 4's grep counted itself: fixed to the bracket form). Step 5: `vsm init`'s
  default-account question was read as naming the account (now a select list: BACKLOG / live-fixes);
  the default is back on the 1Password account, the Bitwarden login named `bitwar`. A first
  `vault add` without `--account` found the existing 1Password vault; with `--account bitwar` the
  collection was made and recorded.
- Step 6 ok (`item add`, `secret add` with `--account bitwar`).
- Step 7 failed: fnox 1.52's `bw get --collectionid` (`unknown option`), fixed in fnox 1.53.0
  (released 2026-12-15); mise's 24 h minimum release age holds it until 2026-12-16 15:31 +08. Steps
  7-9 then; 10-11 (the agent) can run before.
