---
type: item
id: anfs-i8o2
title: "Bitwarden, a second backend"
kind: plan
state: done
unit: vsm
aka: [vsm/05]
created: 2026-12-12
objective: "A second backend, Bitwarden, works through vsm and fnox end to end, so the plugin contract is proven on two backends and onboarding (setup/06) can offer either"
v1_status: "done 2026-12-15 (stack 12c839b 5aa601f: vsm 0.8.0, bitwarden 0.3.0; log.md); live login and unlock by the person (log.md, the live test)"
---

# Plan 05: Bitwarden, a second backend

The person, 2026-12-12: a Bitwarden package integrated into vsm, so onboarding has two options for
credentials and vsm and fnox are exercised on more than one backend. The person creates an
account and puts a credential in it.

## What there is

- **fnox 1.52 has two Bitwarden provider types:** `bitwarden` (the password manager, through the
  `bw` CLI) and `bitwarden-sm` (Secrets Manager, through `bws`, with machine accounts). Their keys:
  check (`fnox provider add --help`, fnox's docs), as secrets/01 did for 1password.
- **`bw`** (brew `bitwarden-cli`): `bw config server <url>`, `bw login` (password, or `--apikey`
  with `BW_CLIENTID`/`BW_CLIENTSECRET`), `bw unlock` → a `BW_SESSION` token. No biometric unlock
  in the CLI: unlocking asks for the master password (or `--passwordenv`/`--passwordfile`).
- **`bws`** (Secrets Manager): a machine-account access token (`BWS_ACCESS_TOKEN`), projects and
  secrets. Bitwarden's cloud has a free tier (an organization's Secrets Manager); Vaultwarden
  does not implement Secrets Manager (check before relying on it).

## The server: bitwarden.com, or self-hosted

- **bitwarden.com** (or bitwarden.eu): free account, no operations. Fastest to build the plugin
  against.
- **Self-hosted, as a container:**
  - **Vaultwarden**: community, open source (AGPL), one small container (SQLite), works with `bw`
    and the apps. No Secrets Manager (so no machine accounts: vsm's "remote identity" would be a
    personal API key plus the master password, weaker).
  - **Bitwarden's own server**: the official `bitwarden/self-host` single container ("lite"),
    needs an installation id and key from bitwarden.com/host; heavier; Secrets Manager included
    only with a license.
  - Either as a pcm container (`stack/containers/vaultwarden`). Both need **HTTPS** (the apps and
    `bw` require it): on our setup, `tailscale serve` gives it a real certificate on the tailnet,
    so self-hosting waits on `units/tsm.md`, or uses a local CA (Caddy).
- **Decided (with the person, 2026-12-12): bitwarden.com only. No self-hosting, no Vaultwarden.**
  The plugin is built and tested against bitwarden.com (both `bw` and `bws`).

## How vsm's concepts map (to settle)

| vsm | 1Password | Bitwarden (proposal) |
| --- | --- | --- |
| account | an account (`op --account`) | a server + login (`bw config server`; one `BW_SESSION`/`BITWARDENCLI_APPDATA_DIR` per account) |
| vault | a vault | an organization's **collection** (a personal vault has only folders, which aren't access-controlled; a collection is) |
| private vault (decision 7) | Private, Personal, Shared | the personal vault (items with no organization) |
| stamp | the vault's description | none native: vsm's YAML (decision 11) |
| remote identity | a service account | a Secrets Manager machine account (`bws`): its secrets live in **projects**, not collections. Open: does a dev "vault" map to a collection (`bw`) or a project (`bws`)? |
| reference | `op://vault/item/field` | fnox's `bitwarden` value form (check: item id or name, field) |

## What it builds (sketch)

- **`stack/bitwarden`** (plumbing, decision 13): `brew: [bitwarden-cli]` (and `bws` if 05 uses it;
  Linux the same), the shell completion, settings (the server URL per account), and the vsm plugin
  `~/.local/lib/vsm.d/bitwarden/bitwarden.sh` implementing the contract (accounts, account_info,
  vault list/create, private_vaults, ref_vault/ref_parse/ref, item list/create/move, provider).
- **Unlocking:** how the plugin and fnox get a session without asking for the master password
  every call (bw's own session, cached by fnox's daemon; `fnox`'s `bitwarden` provider options).
- **Tests:** a stubbed `bw` (and `bws`), vsm's suite rerun against the plugin (as stack/1password does).

## The person's steps (before the plan starts)

**Bitwarden's new names (web vault, seen 2026-12-14):** an *organization* is now a **shared
vault** (Settings → Add plan; Free: 2 users, 2 shared folders), and a *collection* is a **shared
folder**. The API and the `bw` CLI may still say organization and collection: check when the plan
starts. The Free plan's limit of 2 shared folders caps how many vsm vaults one Bitwarden account
holds on it (e.g. dev and ops).


1. Create an account at vault.bitwarden.com (free). Note the master password in 1Password.
2. Create an **organization** (free plan) and in it a **collection**, e.g. `rjayroach-dev`; put one
   test credential in it (e.g. a "Login" or "Secure note" named `test` with a dummy value). This is
   what vsm's "vault" maps to.
3. Optional, for the remote-identity question: in the organization, turn on **Secrets Manager**
   (free tier), make a project `rjayroach-dev` with one test secret, and a **machine account**
   with read access to it. Keep its access token in 1Password.
4. For the CLI: Account settings → Security → Keys → **API key**: note `client_id` and
   `client_secret` in 1Password (lets `bw login --apikey` run without the browser).

**Done by the person, 2026-12-14:** account; shared vault `rjayroach` (Free); shared folder
`rjayroach-dev` with a Secure note `test`; the API key (`client_id`, `client_secret`) noted.
Step 3 (Secrets Manager, a machine account) not done.

**Each backend bootstraps itself** (the person, 2026-12-14: a newcomer has Bitwarden or 1Password,
not both). Bitwarden's own credentials never live in another backend: interactive use is `bw
login` / `bw unlock` (email, master password, 2FA; a session key for the shell); unattended use
(agents, jobs) takes the API key (`BW_CLIENTID`, `BW_CLIENTSECRET`) once, at onboarding, into the
OS keychain (macOS Keychain, libsecret; fnox's keychain provider), never a plain file. The
person keeping theirs in 1Password today is their own safekeeping, not part of the flow. Tested on
the VM from `clean`, which has no 1Password: the Bitwarden-only newcomer.

## Decided (the person, 2026-12-14)

1. A vsm vault is a Bitwarden **shared folder**, through `bw` (Secrets Manager projects, `bws`,
   maybe later as another `purpose`; `bws` is not in Homebrew).
2. Remote identity: the API key, in each machine's own OS keychain; not Secrets Manager machine
   accounts (revisit if per-machine revocation matters).
3. Unlock: the master password typed once a session (`bw unlock`); only the API key is kept (OS
   keychain); the master password never.
4. Having both 1Password and Bitwarden installed is a normal case, not a problem; the rule is only
   that neither bootstraps the other.
5. **Split:** first `stack/bitwarden` with `brew: [bitwarden-cli]`, `depends: [fnox, vsm]`,
   `meta.vsm.backend: bitwarden` and its onboarding declarations (login email, unattended or not,
   the API key's client id and secret, the shared folder), so onboarding's gum `--collect` can
   offer and ask it (built with setup/06's prototype). Then this plan: vsm's plugin and the real
   `bw` integration (login, unlock, keychain, reading items).
   **The first half built 2026-12-14** (stack 6676dfb, bitwarden 0.1.0; setup/06's anfs-i8o2-bitwarden.log.md):
   the package and its step's questions (`bitwarden-email`, `-unattended`, `-client-id`,
   `-client-secret` hidden and never written to answers.yml, `-folder` default `{user}-dev`);
   applying it is a stub. Open for this plan: how the secret reaches the step at apply (setup/06
   log, open question 1).

6. **Q1 of 2026-12-15 (where a Bitwarden vault goes): option A.** One fnox provider per declared
   Bitwarden vault; `vaults.yml` keeps the vault's `collection: <id>`; vsm's plugin contract gets a
   provider-per-vault capability, and the provider is passed to `ref_parse`. vsm's decision 6
   (a provider per account) is amended for this type (a stack/vsm change, not core).
7. **Q2 of 2026-12-15 (the session): option A, as a session agent like 1Password's.**
   `bitwarden unlock` runs `bw unlock --raw` (bw asks for the master password itself) and keeps the
   session as the standard `BW_SESSION`, for agents and jobs too (not one shell), in the OS
   keychain; fnox reads it through its keychain provider as a config secret, the plugin the same
   way. It ends like Bitwarden's own clients': at `bitwarden lock` (runs `bw lock`, deletes it),
   after a timeout (default 12h, 1Password's CLI hard limit; a setting), and at logout or reboot
   (macOS: cleared at login, so it never outlives the boot; Linux the same with libsecret).
   `bitwarden status`: locked or unlocked, and until when. The master password is never stored;
   the API key only logs in again without 2FA.

## Open questions (were TBD 2026-12-12; answered above)

1. TBD: vault = collection (`bw`) or project (`bws`), or both by `purpose` (dev in collections, ops
   in projects)?
2. TBD: remote identity through Secrets Manager machine accounts only?
3. TBD: unlocking with the master password (`bw` has no Touch ID): typed once per session, or kept
   in the macOS keychain (fnox's `keychain` provider)?

## Found when the plan started (2026-12-15): two questions for the person

Checked against `bw` 2026.11.2 (`bw <cmd> --help`, `bw status`; installed with `ppm install -s
stack/bitwarden`, never logged in) and fnox 1.52 (its docs, and its `bitwarden` provider run in a
temp HOME against a stub `bw` that logs argv and environment). The CLI still says organization and
collection (`bw list collections|org-collections|organizations`, `--collectionid`,
`--organizationid`, `bw edit item-collections`, `bw move <id> <orgId>`). Building stopped here:
both answers change what the plugin does, and the first amends vsm's decision 6.

**What fnox does** (seen, not read):
- A reference is `value = "<item>[/<field>]"`: the item by name (or id when the provider has a
  `collection`), the field `password` by default, else `username`, `notes`, `uri`, `totp` or a
  custom field's name; an item name cannot hold `/`. **No vault in it**: the vault is the
  provider's `collection = "<collection id>"` (fnox runs `bw get item <name> --collectionid <id>`).
- Provider keys: `backend` (`bw`|`rbw`), `folder`, `collection`, `organization_id`, `profile`.
  `profile = "<p>"` makes fnox run bw with `BITWARDENCLI_APPDATA_DIR` = bw's own directory plus
  `" <p>"` (macOS: `~/Library/Application Support/Bitwarden CLI <p>`): one directory, one login,
  per account.
- The session: `FNOX_BW_SESSION`, else `BW_SESSION`, from the calling process's environment on
  every call, daemon or not (a cached value is not served to a call without one); or a config
  secret `BW_SESSION = { provider = …, value = … }`, which fnox resolves first (tested with a
  plain provider: works, after logging an error). fnox passes it to bw as `--session <key>`, in
  bw's argv (fnox's doing; visible in `ps`).
- `bw login --apikey` (`BW_CLIENTID`/`BW_CLIENTSECRET`) logs in without 2FA but leaves the vault
  **locked**: reading anything still needs `bw unlock` (the master password, or a session key
  from one).

**Question 1: where a Bitwarden vault goes, since fnox's reference has none.** vsm's decision 6 is
one fnox provider per account, and vsm reads the vault from the reference (`ref_vault`,
`ref_parse`: the private-vault check, `item ls`'s USED_BY, `secret ls`, `item mv`'s rewrite).
- **A (recommended): one provider per declared Bitwarden vault.** `vaults.yml` keeps the vault's
  `collection: <id>` (decision 3 already names it as bitwarden's own key; `vault add`/`create`
  fill it); vsm writes `[providers.<account>-<vault>]` (or the vault's name) with `collection`
  and `profile`; a secret names that provider and `value = "<item>/<field>"`; vsm's contract gains
  a provider-per-vault capability and passes the provider to `ref_parse`. Every vsm check keeps
  working. Changes stack/vsm (not core) and decision 6 for this type.
- **B: decision 6 as it is**, one provider per account with no `collection`, references by item
  id (`<uuid>/<field>`, unambiguous across the account). vsm cannot tell a reference's vault:
  the private-vault check, USED_BY, `secret ls`'s statuses and `item mv`'s rewrite do not cover
  Bitwarden secrets (or the plugin asks bw per reference, an unlock for every `vsm status`).

**Question 2: unattended use needs the session kept, not only the API key.** Decisions 2 and 3
keep only the API key; but an API-key login leaves the vault locked, so with only the API key
nothing unattended can read a secret.
- **A (recommended): `bw unlock`'s session key in the OS keychain until locked.** A helper of
  this package (`bitwarden unlock`: bw asks the password itself, never vsm) stores the key in the
  keychain (macOS `security -i` on stdin, Linux `secret-tool store` on stdin: never argv, never a
  file); fnox reads it as the config secret `BW_SESSION` through its `keychain` provider, the
  plugin the same way; `bitwarden lock` runs `bw lock` and deletes it. Typed once, valid for
  everything (agents, jobs) until locked; the master password never kept. The API key (keychain
  too) only re-logs in without 2FA.
- **B: the session only in the shell** (`export BW_SESSION=$(bw unlock --raw)`): nothing kept;
  only commands started from that shell get secrets; agents and jobs started elsewhere get none,
  so "unattended" means "from the person's unlocked shell".
