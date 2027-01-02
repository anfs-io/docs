---
type: document
kind: review
description: "For the GitHub Apps first: an organisation's store is a fnox age file in its .anfs (secrets/secrets.toml), read by each host's own age key through core's secrets contract (get, exec, four exit codes); the App's key made by the manifest flow straight into it; rws's App on this Mac is the first slice, the rest of sardine kept for the fleet epic"
created_at: "2026-12-31T08:33:30+08:00"
---

# Review: an organisation's own store, narrowed to what the GitHub Apps need first

For [anfs-ftkl4](anfs-ftkl4-vsm-redesigned-for-three-actors-a-fleet.md) (sardine).

The person (2026-12-31): the organisations' GitHub Apps soon, so agents push without the person's
locked ssh key; rws's first need (two pushes wait on it). The chain: this review, then silo
(anfs-4tfzx, the forge tool, its first slice the credential helper) and mesa (anfs-zud2s, the
helper: Q1 a, Q2 a, Q3 decided, its libraries built, kernel aa20715b). starling (anfs-bjxsp)
decided one App per organisation, automation never as the person, each App's key made straight
into its organisation's own store, never 1Password. parade (anfs-mrzy0) decided the rules this
builds on: an organisation's secret never in a person's vault (Q1); layered, age-encrypted files
in the organisation's repository for every organisation (Q2 d); a node's bootstrap credential its
own age key (Q3); tools name `<org>/<name>` (Q4); vsm with an organisation scope (Q5).

Read only: no code changed, no value read, no secrets tool run. Read on 2026-12-31: the four
items, parade's review, silver's (anfs-t11yo) Q14 and Q16 and their amendments, hunter
(anfs-3ycw0), vsm (extensions `packages/vsm`, 0.9.4), core's `notify.sh` and
`git-credential.sh`, tsm's secrets settings, fleet's README, wombat (anfs-imyze). GitHub's
manifest flow checked on docs.github.com; fnox's age provider on fnox.jdx.dev. Facts not checked
against a running system are marked (v).

## What exists

- **vsm is the person's.** Accounts, vaults, items and the values file
  (`~/.config/fnox/secrets.toml`), a plugin per secrets manager (1Password, Bitwarden), fnox's
  providers generated. It has no organisation scope, no `get` and no `exec`; `secret` is a noun
  already (`secret create|ls`). It already ships `~/.local/lib/anfs.d/vsm/` (its `renames.tsv`),
  the directory core reads a package's own files from. hunter (`vsm setup` failing on Bitwarden)
  is the person's scope and does not touch this slice.
- **Core's secrets contract exists in three shapes**: notify.sh's `$ANFS_SECRETS_CMD get <name>`
  (the environment first, the command's stderr never relayed), tsm's `ANFS_TSM_SECRETS_CMD`
  (`get` and a re-exec under `exec --`), and mesa's `GC_SECRETS` (`<cmd> get`, asked for
  `<org>/github-app-client-id` and `<org>/github-app-private-key`). No exit codes are defined: a
  failure is any non-zero.
- **fnox is every host's resolver** (parade §4) and is installed here. Its `age` provider (v,
  fnox's docs) keeps each value inline in a `fnox.toml` as age ciphertext, encrypted to every key
  of the provider's `recipients` (age, ssh-ed25519 or a plugin's), decrypted with an identity from
  `FNOX_AGE_KEY`, the provider's `identity` or `key_file`, or `FNOX_AGE_KEY_FILE`; `fnox set`
  encrypts with the public recipients alone.
- **An organisation's repository that holds instances** is found through wsm (`wsm repo find
  <dir>`, wombat); a package declares its directory (`meta.instances: [{directory, holder}]`), the
  default holder `.anfs`. rws flags none yet; anfs flags `anfs/technical/infra`.
- **Nothing makes a host's age key**: `age` and `age-keygen` are not installed here, and fleet's
  join writes no key.

## 1. What "an organisation's own store" is, concretely

The rule is parade's: the organisation's secrets, age-encrypted, in a repository the organisation
owns, readable by the hosts and people it names. What is left is the format, where the file is and
where each host's key is.

| | What it is | For | Against |
|---|---|---|---|
| **a. fnox's age provider** | one `secrets/secrets.toml` in the organisation's repository: a provider per set of readers (`[providers.rws-push] type = "age"`, `recipients = {...}`), each secret's value its ciphertext; the names readable, the values not | no new resolver: fnox is already on every host and gives `get` and `exec`; a reader set is a provider, so parade's `readers:` is the file itself; encrypting needs only public keys, so a command on any machine can add a secret; changes reviewed in git | fnox's schema, not ours: parade's `rotate:` needs a place beside it (later); unknown keys may be refused (v); a reader removed means re-encrypting that provider's values (`fnox set` again) and rotating them |
| **b. SOPS with age** | a YAML file a scope, `.sops.yaml` rules by path | the common format (tofu's SOPS provider reads it: pastry later); `sops updatekeys` re-encrypts | one more tool on every host (Homebrew has it; Debian's package (v)); fnox reading SOPS files unchecked; two resolvers on a host |
| **c. Plain age files, one a secret** | `secrets/<name>.age`, a recipients file a scope | the smallest format; only `age` | a map of names and readers of our own, and our own get, set and re-encrypt: code fnox already has |
| **d. The OS keychain** | macOS's login keychain; Linux's Secret Service | nothing to install on a Mac; Touch ID | a host's, not an organisation's: nothing shared or reviewed; no Secret Service on a headless Debian node without a session; the keychain is tier 3 for agents; no second reader |
| **e. A vault service** | OpenBao (rws runs one on node2) | reads audited; tools write and mint | a network, an unseal and a token to reach it: the chicken and the egg of a node's first pull (mesa Q2); parade keeps it for where tools write or mint (rws's cim, ctm), not every organisation |
| **f. A hosted manager account per organisation** | 1Password or Bitwarden for teams | an app for people | parade rejected it (Q2): a seat a person and organisation, an outside service holds every value, a node still needs a token on disk |

**This Mac.** rws's file is `secrets/secrets.toml` in rws's `.anfs` (rws-io/.anfs, cloned here as
the source `rws/anfs`): Q2. The Mac's own age identity (Q3), one for the host whatever the
organisations, a 0600 file in a 0700 directory of the paths register's state base (never `~/.ssh`,
never loaded into an agent), is a recipient of each organisation's provider it reads. vsm's
adapter resolves `rws/github-app-private-key` by running `fnox get` in that `secrets/` directory
with an empty global fnox config (as `vsm item ls --dir` already does, so the person's own values
file and providers are never mixed in) and `FNOX_AGE_KEY_FILE` the host's identity. No Touch ID, no
1Password, no person: an agent's git gets it unattended.

**A headless node (node3, BP1).** The same file and the same adapter: fnox and age on Debian, the
node's own identity in the same register path, made on the node (Q3) and recorded in `node.yml`'s
`identities:` at `fleet join` (parade Q3). The node cannot pull rws's private `.anfs` before it
has the App's key, so mesa's Q2 a holds: `fleet join` copies the node's ciphertext on beside its
key; later pulls are the App's. A TPM (systemd-creds) or the Mac's Secure Enclave (an age plugin,
v) can wrap the identity later, merlin's (anfs-n5phd) to weigh; a plain 0600 file now, as the bus
key is.

**Rec: a**, in the organisation's `.anfs` (Q1, Q2). parade's "SOPS" becomes fnox's age format;
SOPS only when a consumer needs its format (pastry's state encryption, perhaps).

## 2. The secrets contract: the helper's only way in

silver's Q14 (now sardine's) and Q16, made exact, as the one interface every core tool uses and
the only way the credential helper reaches the App's key:

- **`<cmd> get NAME`**: the value on stdout (one final newline allowed), nothing else; stdin not
  read; stderr says why it failed, never a value, and callers never relay it (notify.sh's rule).
- **`<cmd> exec [NAME...] -- CMD [ARG...]`**: CMD run with the named secrets in its environment;
  its exit is CMD's. How `<org>/<name>` becomes a variable's name is the fleet epic's (the helper
  needs only `get`).
- **Exit codes** (core's own, so a caller can say what to do): 0 the value; **1 not found** (no
  such name in any store this host reads, or this host is not one of its readers); **69
  unavailable** (no secrets manager installed, or its store missing here: `wsm install` the
  organisation's source); **77 locked** (the manager needs a person or a key: an identity missing
  or unreadable, a person's manager signed out); **64** usage.
- **Names**: `<org>/<name>` is an organisation's (parade Q4), a bare name the person's (their
  values file). An agent's unattended run asks only its organisation's names (parade Q9).
- **Which command** (silver Q16 a): `ANFS_SECRETS_CMD` in `anfs.env` when set (the machine's
  override, silo Q4's one setting); else the one adapter a package ships at
  `~/.local/lib/anfs.d/<package>/secret` (vsm's: `vsm secret get|exec`); two adapters and no
  setting is an error naming both; none is 69. Core discovers, never names vsm. One core function
  gives every tool the command (notify.sh, tsm, the helper's `GC_SECRETS`); weasel (anfs-3bcqh)
  moves the path with the rest of `anfs.d` later.

The helper changes nothing of its own: the forge tool's `credential get` sets `GC_SECRETS` from
that function and maps 1, 69 and 77 to its `GC_WHY` (`rws's App key: not found in rws's store;
this host is not one of its readers (vsm secret reader add rws)`).

## 3. Making an App's key straight into the store

GitHub's manifest flow (docs.github.com, "Registering a GitHub App from a manifest"): a form
POSTed to `https://github.com/organizations/<org>/settings/apps/new` with a JSON `manifest` and a
`state`; the owner clicks Create; GitHub redirects to the manifest's `redirect_url` with a
one-hour `code`; `POST /app-manifests/<code>/conversions` (no authentication) returns the App's
id, slug, client id, client secret, webhook secret and its private key (`pem`). Installing it is a
separate step.

| | The person's hands | The command | Where the key has been |
|---|---|---|---|
| **a. The manifest flow** | signed in to GitHub as the organisation's owner (their password and 2FA, in their browser): click Create, then Install on All repositories | builds the manifest from starling's recipe (`<org>-anfs`, `public: false`, Contents write, Metadata read, the webhook inactive), serves a one-use page on 127.0.0.1 that posts it, opens the browser, takes the redirect and checks `state`, converts the code, pipes the pem and the client id into the store (`vsm secret set rws/... ` from stdin, encrypted to the readers' recipients), drops the client and webhook secrets (unused; GitHub makes new ones on demand), opens the install page, then mints a token to prove the chain | the command's memory and a pipe; never a file, a clipboard, a terminal or argv |
| **b. The web recipe and a .pem read once** | starling's recipe 1 to 4 by hand, then one command | `vsm secret set rws/github-app-private-key --from-file <pem> --remove`: reads it, encrypts it, removes the file | `~/Downloads` until removed: Time Machine, iCloud's Downloads sync and Spotlight may have it by then; APFS removal is not erasure |
| **c. Pasted** | the recipe, then copy the pem into a hidden prompt | reads the prompt | the clipboard, and any clipboard history |

Not checked: whether GitHub takes `http://127.0.0.1:<port>/` as a manifest's `redirect_url` (v;
Probot's own setup runs the flow against localhost). If it does not, b is the fallback, the
command the same but the key's way in.

```mermaid
sequenceDiagram
  participant P as the person (browser)
  participant F as forge tool: app create rws-io
  participant G as GitHub
  participant S as rws's store (vsm, fnox age)
  F->>F: manifest rws-io-anfs, a one-use state
  F->>P: opens 127.0.0.1 page that posts the manifest
  P->>G: Create GitHub App (owner's login, 2FA)
  G->>F: redirect to 127.0.0.1 with code and state
  F->>G: POST /app-manifests/code/conversions
  G-->>F: id, client id, pem (client and webhook secrets dropped)
  F->>S: set rws/github-app-client-id, rws/github-app-private-key (stdin, encrypted to readers)
  F->>P: opens the install page
  P->>G: Install on all repositories
  F->>G: mint a contents read token (proves it; the token never shown)
```

**Rec: a**, b its fallback (Q5).

## 4. The first slice: agents on this Mac push to rws-io as rws's App

The smallest thing that works: one organisation (rws), one reader (this Mac), one secret pair,
`get` only, the push still the person's go but run by the agent as the App (Q7). Readers beyond
this Mac, nodes, the other four organisations and the rest of sardine come after it.

In order (P: the person's; A: an agent's, in a job; C: a command the person runs, its plan first):

1. **P**: answer Q1 to Q8 (and silo Q1, the forge tool's name: Q6).
2. **A** (kernel, core): the contract's function (`ANFS_SECRETS_CMD`, else the one
   `anfs.d/<package>/secret`), its exit codes in core's docs; notify.sh and tsm on it. Tests in a
   temp HOME with a fake adapter.
3. **A** (extensions, vsm): the organisation scope's minimum: `vsm key create` (this host's age
   identity, its public half printed), `vsm secret reader add|ls <org> [host]` (a recipient in the
   organisation's provider), `vsm secret set <org>/<name>` (stdin only) and `vsm secret get|exec`
   through fnox in the organisation's `secrets/` (found by `wsm repo find secrets`;
   `meta.instances: [{directory: secrets, holder: .anfs}]`), the `anfs.d/vsm/secret` adapter, the
   exit codes; a new `age` package (Homebrew, Debian's apt) for `age-keygen`. Tests with a fake
   fnox and a throwaway age key.
4. **A** (the forge tool, silo's first slice on mesa's libraries): `credential get|store|erase`;
   `credential install --job <job> <owner>` (each worktree of the job: `extensions.worktreeConfig`
   on its clone, then in that worktree's config alone the helper and
   `url.https://github.com/<owner>/.insteadOf git@github.com:<owner>/`, Contents write: mesa's
   refined Q3; the person's own worktrees and global config untouched) and `credential remove`;
   `app create <owner>` (section 3, a) and `app check <owner>`. Tests against mesa's fake GitHub
   API, its conversions endpoint added, and a fake browser posting the loopback.
5. **P**: the go for the packages on this Mac (`ppm install age`, vsm's and the forge tool's
   updates: the plan shown first).
6. **C**: `vsm key create` (this Mac's key) and `vsm secret reader add rws` (its recipient in rws's
   `secrets/secrets.toml`, in the `rws/anfs` clone, committed there with `--commit`).
7. **P**: `<forge> app create rws-io`: in the browser, Create, then Install on All repositories.
   The key and client id land in rws's store; nothing to delete.
8. **C**: `<forge> app check rws-io` (a token minted, never shown) and `vsm secret ls rws`.
9. **P**: push `rws/anfs` (the store's commit) with their key, the last push that needs it for rws.
10. **A** (rws's coordinator, in each job that waits): `<forge> credential install --job <job>
    rws-io`; on the person's go (Q7), `git push` as `rws-io-anfs[bot]`. Done when both of rws's
    waiting pushes are on GitHub with no 1Password prompt.
11. **P**, then: steps 6 to 9 for anfs-io, roteoh, cnfs-io and lgat-io in one sitting (starling,
    2026-12-30); the nodes (coast, yoga) when fleet join copies their ciphertext (mesa Q2 a).

**Undo**: `<forge> credential remove --job <job>`; `vsm secret reader remove`, the store's commit
reverted; the App uninstalled and deleted in GitHub (the person's); the job's commits reverted.

## Kept for the fleet epic

The three actors (fleet owner, individual with a laptop and a phone, end user) and vsm's redesign
for them; OpenBao where tools write or mint (parade Q2 d's second layer; trumpet, syrup, alley);
an operator's and a break-glass recipient (none needed now: a lost App key is a new one made in
GitHub); rotation and audit in the map (parade Q8); `exec`'s variable names; the node's copy at
join (mesa Q2 a, built with fleet join); retiring the space scope (parade Q6) and the first move
off the person's account (Q7); a TPM or Secure Enclave for the host's identity (merlin's review);
hunter's Bitwarden bug (the person's scope); hemlock (anfs-y6ptp).

## Questions

The first slice's first.

1. The store's format: a) fnox's age provider, one `secrets/secrets.toml` an organisation, a
   provider a set of readers; b) SOPS with age; c) plain age files, one a secret. Rec: a.
   Reverses: parade Q2's "SOPS" (age stays).
2. Where an organisation's secrets file lives: a) its `.anfs` (the default holder, as fleet's and
   people's; every reader already clones it); b) a repository it flags (`instances: true`, rws's
   infra); c) a repository of its own (`rws-io/secrets`), narrowest access. Rec: a; an
   organisation may flag another later (wombat).
3. A host's age identity: one a host for every organisation, a 0600 file in the register's state
   base, made by a) vsm (`vsm key create`), b) dvm beside the bus key, c) fleet join only; the
   `age` package for `age-keygen`; a TPM or Secure Enclave later. Rec: a. Reverses: parade Q3's
   "made at fleet join" becomes "recorded at fleet join" (this Mac reads rws's secrets without
   being rws's fleet node).
4. The contract: `get NAME`, `exec [NAME...] -- CMD`; exits 0, 1 not found, 69 unavailable, 77
   locked, 64 usage; `<org>/<name>` the organisation's, a bare name the person's; the command
   `ANFS_SECRETS_CMD`, else the one `~/.local/lib/anfs.d/<package>/secret` (silver Q16 a). Rec:
   yes.
5. Making an App's key: a) the manifest flow, the key from GitHub's answer straight into the store,
   the client and webhook secrets dropped; b) the web recipe and the .pem read once and removed;
   c) pasted. Rec: a, b the fallback if GitHub refuses a loopback redirect.
6. The first slice builds the forge tool as silo recommends: silo Q1 `fgm`, Q2 one forge file an
   organisation, Q3 GitHub's plugin as `core/github`. Rec: yes (silo's Q1 to Q3 at their Recs).
7. An agent's push as the App: a) unattended, its job's branches only; b) each push the person's
   go, run by the agent as the App (no key, no prompt, from the phone); c) unchanged, the person's
   own key. Rec: b now; a once rulesets guard default branches.
8. Readers of rws's App key in the first slice: this Mac alone; nodes added at their join; no
   operator or break-glass recipient yet (a lost key is regenerated in GitHub). Rec: yes.
9. The rest of sardine (Kept for the fleet epic, above) waits for the fleet epic, reviewed then.
   Rec: yes.
