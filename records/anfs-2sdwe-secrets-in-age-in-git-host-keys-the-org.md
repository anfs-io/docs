---
type: item
id: anfs-2sdwe
title: "Secrets in age-in-git: host keys, the org's secrets.toml, anfs secret, agents' wraps"
kind: task
state: draft
unit_id: i1bzyccu4i
name: market
created_at: "2026-12-31T15:16:59+08:00"
epic_id: anfs-az85u
generated: {by: claude, at: "2026-12-31T15:17:00+08:00"}
---

# Secrets in age-in-git: host keys, the org's secrets.toml, anfs secret, agents' wraps

## What (sardine anfs-ftkl4, Q1-Q4 and Q10 decided; the epic anfs-az85u)

Agents' secrets without 1Password: age-in-git.
1. An `age` package (age, age-keygen) and `vsm key create`: this host's age key, once, a 0600 file in the paths register's place; `vsm key show` prints the public key only.
2. The organisation's `secrets/secrets.toml` in its `.anfs`: a fnox config, the age provider, the hosts' public keys as readers, values inline as ciphertext.
3. The contract: `anfs secret get <org>/<name>`, `anfs secret exec <names> -- <cmd>`, `anfs secret set <org>/<name>` (the value from the terminal or stdin, never an argument, encrypted to the readers), `anfs secret reader add|remove <org> <host-or-pubkey>` (re-encrypts); exits 0, 1 not found, 69 unavailable, 77 locked, 64 usage; a bare name is the person's own file; never a prompt, never a hang (a timeout).
4. fnox's wraps for opencode and claude read the organisation's file through the contract (after newt anfs-ecylx lands: its bounded, non-interactive resolve stays).
5. For setup and join (the epic's pieces 2 and 3 wire it): one call each, "make this host's key and the organisation's empty file" and "add this host as a reader".

## Built (2026-12-31)

Steps 1-3 and 5: kernel `lib/anfs/secrets.sh` (`anfs secret get|exec|set`, `anfs secret reader list|add|remove`), extensions anfs/age, vsm's `store.sh` (`vsm key create|show|list`, `vsm secret get|exec|set|init`, `vsm reader list|add|remove`) and the adapter `anfs.d/vsm/secret`. Step 5's calls: `vsm secret init <org>` (this host's key and the organisation's file, each when missing) and `anfs secret reader add <org> [age1... --name <host>]`. The person's guide: kernel `docs/guides/secrets.md`.

## Step 4: the wraps through the contract

**Needs the person:** step 4 changes fnox.sh, every interactive shell's wrapper (opencode, pi, gh), so it is the person's go before it merges; and it needs one decision. Rec: the wrapper asks the session's organisation (`ANFS_SPACE`'s first segment) first, through the contract, for each declared variable (`<CMD>__<VAR>`, then `<VAR>` unless `--own`), its value winning over the person's files (the organisation's scope is nearer, as a project's `fnox.toml` is); not found falls through to the person's fnox as now; 69 or 77 says so once and falls through. One call per command, never one per variable (a contract `secret list <org>` of names, then `get` only those the store holds: twenty variables at ~0.4 s each would be eight seconds); newt's bound stays. claude declares no `meta.fnox.wrap` today: its `ANTHROPIC_API_KEY` would be declared with it (`--own`, `CLAUDE__ANTHROPIC_API_KEY`).

- Decided (the person, 2026-12-31): Q1 step 4, yes, as the Rec: the organisation's value first through the contract, one lookup per command, fall through to the person's fnox on 1/69/77, claude declares `CLAUDE__ANTHROPIC_API_KEY` (`--own`). The merge (fnox.sh is live in every shell) is its own go.

## Log

### 2027-01-01

- step 4 merged (the person's go, 2027-01-01): kernel a37f436a, extensions 24057cd; after the rebase core secret.bats, fnox, vsm pass; claude's one fail (hook.bats, wsm.anfs beats ANFS_WSM_ANFS) fails on main too
- Built step 4 (job market-wraps, not merged): kernel ca1fcba7 anfs secret export (several names in one call, NAME=value NUL; 1 when none here); extensions 6dcaf5a fnox 0.5.0 (the session's organisation first through it, its value winning; 1 quiet, 69/77 said once; no-value answers remembered ANFS_FNOX_ORG_TTL=60s, names only), vsm 0.10.0 secret export, claude 0.14.0 wraps claude --own ANTHROPIC_API_KEY. anfs secret list not added: export covers it. Suites: core secret.bats 17/17, vsm 117/117, fnox 67/67 (org.bats 9), claude 133/134 (hook.bats 22 fails on main too); kernel fix suite 57 fails in 21 files, the same 57 without the change.

### 2026-12-31

- Merged: kernel 5481df1c, extensions 1ffef4f (not pushed). Suites: core secret.bats 11/11, vsm 114/114 (store.bats 17), age 3/3, anfs tool validate vsm clean; the kernel fix suite's fails all fail on main too; fnox and store.bats on merged main 75/75. Left open: step 4 (Needs the person).
- Built steps 1-3 and 5 (job market-age: kernel anfs secret, extensions anfs/age and vsm's store); security review below; step 4 left as the item's Step 4 note (newt landed; fnox.sh is every shell's wrapper: the person's go)
  Security review (sharp-edges, security-audit; kernel bb03c3c6's secrets.sh, extensions' vsm store.sh,
  the adapter, anfs/age). Probed and held, each with its test (core secret.bats, vsm store.bats):
  - Key: 0600 in a 0700 directory (umask 077 subshell, age-keygen -o never over a file, chmod after);
    its private half is never printed, copied or an argument (fnox gets FNOX_AGE_KEY_FILE); key show
    and list read the public line only.
  - Values: never in argv (set: printf builtin into fnox's stdin; core's set passes stdin through),
    never in output or the log (tests grep the temp HOME, the stub log of every fnox argv, the
    store); --trace off while one is held; an empty value refused; stdin closed on every read.
  - Names validated before anything runs (org [a-z0-9][a-z0-9_-]*, name [A-Za-z_][A-Za-z0-9_-]*), so no
    name reaches fnox, the TOML or a path unchecked; reader names [a-z0-9._-] and keys the age1 Bech32
    pattern, so no quote or newline enters the recipients block.
  - fnox isolated: every caller FNOX_* unset (tested: a caller's FNOX_AGE_KEY_FILE, FNOX_PROFILE,
    FNOX_CONFIG_DIR change nothing), an empty FNOX_CONFIG_DIR (a file put there is refused, 69:
    it would be fnox's global config), --config, --no-daemon, --non-interactive.
  - Never a hang: core's reads run the adapter in its own process group, stopped with its children
    after ANFS_SECRETS_TIMEOUT (tested: a child holding stdout is killed, 77 within the bound); 0 is
    documented as no limit, anything not a number is 20.
  - Fails closed: no adapter or two adapters is 69 (never a silent pick); an adapter's unknown exit is
    69; a timeout 77; a re-encryption that fails puts the old file back (cmp-tested); the last reader
    stays; a non-reader cannot re-encrypt (77) and changes nothing.
  - The toolkit API never runs them (--grant terminal on all six, tested through __schema): no RPC
    read grant ever returns a value.
  - Errors name the fix, never a value; fnox's and the adapter's stderr are dropped where a tool reads
    (anfs_secret_get) and fnox's are never shown by vsm.
  - gitleaks (the sources' pre-commit) finds no leak in an age store (checked on a real one).
  Accepted, said where the person reads (guide, README): exec's values are in CMD's environment
  (visible to the same user's ps -E, as any exec contract); a removed reader keeps what git holds
  (remove warns: change the values). Kept for the fleet epic:
  1. Anyone who can push to an organisation's .anfs can add a recipient, and the next set encrypts to
     it. set's plan now names every reader the value goes to; a check of who added each reader (git
     log of the recipients, signed commits or a reviewed ruleset) is the fleet epic's.
  2. Two writers at once: the last mv wins (a lost update, never a corrupt file). A lock when two hosts
     write one checkout is unlikely now (one checkout per host).
  3. A crash mid-write can leave .secrets.toml.* beside the store (ciphertext only); not cleaned by a
     trap yet.
