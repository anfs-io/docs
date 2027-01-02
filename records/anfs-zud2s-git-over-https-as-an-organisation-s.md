---
type: item
id: anfs-zud2s
title: "Git over https as an organisation's GitHub App: a credential helper minting installation tokens"
kind: plan
state: draft
unit_id: 9s74kxc69o
tags: [security, fleet]
refs: [anfs-bjxsp, anfs-s4i38, anfs-0mi2s]
name: mesa
created_at: "2026-12-30T14:50:11+08:00"
generated: {by: claude, at: "2026-12-30T14:50:12+08:00"}
---

# Git over https as an organisation's GitHub App: a credential helper minting installation tokens

## Why

starling (anfs-bjxsp) decided that automation never acts as the person: one GitHub App per
organisation (`<org>-anfs`, Contents read and write, Metadata read, installed on all its
repositories), and that automation pulls and pushes over https with a git credential helper
handing git the app's token (its Q3, 2026-12-22). coast (anfs-s4i38) and yoga (anfs-0mi2s) are
the first consumers: rws's nodes (node3, BP1) cannot pull rws's private repos without a person's
GitHub key. The apps wait for sardine (anfs-ftkl4; starling, the person, 2026-12-30): each key is
made straight into its organisation's own store, never 1Password. This item is the helper.

**Needs the person:** answer Q1 to Q3 (below); then the command is built on what merged.

## Spec

1. **What it does.** git over https as an organisation's app, never as the person: a git
   credential helper, one GitHub owner each, configured as
   `credential.https://github.com/<owner>.helper` (an empty value first, which resets the
   system's and the global config's helpers for that URL alone: macOS's osxkeychain never sees or
   stores an app's token). On git's `get` it answers `username=x-access-token`, the installation
   token as the password and `password_expiry_utc`; `store` does nothing (a token is minted,
   never handed in by git); `erase` drops the cached token git names (it got a 401 with it). A
   request for another host or protocol gets no answer.
2. **The token.** A JWT (RS256, `iss` the app's client id, `iat` 60 s back, `exp` 9 minutes on:
   GitHub's limit is 10) signed by the openssl CLI (LibreSSL's and OpenSSL's: base software on
   macOS and Debian, no new runtime; curl and jq as core already uses them), then `GET
   /orgs/<owner>/installation` (the installation id is looked up, not stored) and `POST
   /app/installations/<id>/access_tokens` with the permissions asked for: `{"contents":"read"}`
   unless the host asks for `write` (least privilege: a node only pulls; the app's Contents
   write is for the hosts that push). One token an owner and a permission set, not one a
   repository (`useHttpPath` stays off): the app is installed on all the organisation's
   repositories, so a token a repository would mint once a repository an hour for no reach the
   host lacks anyway.
3. **The key.** Never read by the helper from a file of its own or from 1Password (starling, the
   person, 2026-12-30): a secrets command resolves two names (parade anfs-mrzy0 Q4: tools name
   `<org>/<name>`), `<org>/github-app-client-id` and `<org>/github-app-private-key`, through
   core's secrets contract (`<cmd> get <name>`, as notify.sh's `ANFS_SECRETS_CMD`); sardine's
   (anfs-ftkl4) organisation store is the intended resolver, on this Mac and on a node alike. The
   key goes from the command's stdout to a 0600 file of a private temporary directory for openssl
   alone and is removed when the mint returns; the JWT and the request's body go to curl as files
   there (`-H @file`), never argv; the secrets command's stderr is never relayed.
4. **The cache: 0600 with a TTL, not memory alone.** git runs a helper as a new process for every
   operation, so a token kept only in memory means a mint each fetch: a read of the private key
   (the long-lived secret) and two API calls every time. The token is the lesser secret (an hour,
   narrowed), so it is kept and the key is not: one file a permission set
   (`contents-read.token`: its expiry, the token), 0600 in a 0700 directory of the paths
   register's new `credential` activity (`runtime: credentials/<org>`: tmpfs under
   `XDG_RUNTIME_DIR` on Linux, gone at logout and reboot; on macOS, with no runtime directory, the
   register's state base), reused until 10 minutes before it expires, removed when found expired
   or erased. git's own `credential-cache` (memory, a daemon per user) was weighed: another
   resident process, fed only by `store`, and nothing a non-git caller could use.
5. **Errors** name what is missing, never a value: no secrets command; `no GitHub App for <owner>:
   the secrets manager did not resolve <org>/github-app-client-id (<cmd>: exit N)`; the key
   unresolved, or not an RSA key in PEM; GitHub's refusal with the call, its status and GitHub's
   message (`GitHub refused a token for rws-io's installation 4242 (HTTP 401: Bad credentials)`);
   no answer. The API must be https (http only to the loopback, a test's stub): a JWT never goes
   in the clear.
6. **Which repositories use it.** Every remote under `https://github.com/<owner>/`, matched by
   git per path segment (`rws-io` is not `rws-iox`), for each organisation on the machine whose
   app resolves: `anfs organization list --json` gives each organisation's `origin`, its GitHub
   owner. A source's remote is https by default (`anfs source`); one cloned over ssh (BP1's
   rws/anfs, through `ssh -A`) moves to https. Which git config gets the entries is Q3.
7. **On a headless node** (node3, BP1: no 1Password desktop): sardine's store, read with the
   node's own age key made at `fleet join` (parade Q3), as the coordinator's note of 2026-12-30
   has it. One thing stands in the way, Q2: the organisation's secrets map is to live in its
   operations repository, private, which the node would pull with this very credential.

## How it comes together (diagrams)

**The pieces.** Built (kernel aa20715b): the two libraries. Not built: the command (Q1), sardine's store, fleet join's part (Q2).

```mermaid
flowchart LR
  subgraph machine["A machine: node3, BP1, or this Mac"]
    git["git fetch / push"]
    helper["credential helper\n(git-credential.sh, built)"]
    cache[("token cache\n0600, about 1 hour")]
    cmd["the command (Q1)\ncredential install rws-io\nwrites git config"]
    gcfg["git config (Q3)\ncredential.https://github.com/rws-io.helper"]
    secrets["secrets command\nget rws/github-app-private-key"]
    store[("sardine's store\nrws's secrets, age-encrypted")]
    age["the node's age key\n(made at fleet join)"]
  end
  gh["GitHub API\nrws-io-anfs app"]
  repo["rws-io private repos\n.anfs, anfs-extensions"]

  cmd --> gcfg
  gcfg -.->|tells git to ask| helper
  git -->|needs a password| helper
  helper -->|token still fresh?| cache
  helper -->|else: the key| secrets
  secrets --> store
  age -.->|decrypts| store
  helper -->|signed JWT, then installation token| gh
  git -->|https with the token| repo
```

**One fetch, step by step.**

```mermaid
sequenceDiagram
  participant G as git
  participant H as helper
  participant C as cache
  participant S as secrets command
  participant A as GitHub API
  G->>H: get, host github.com, path rws-io
  H->>C: a fresh token for rws-io?
  alt cached and more than 10 minutes left
    C-->>H: token
  else none or expiring
    H->>S: get rws/github-app-client-id and private key
    S-->>H: client id and key, key kept only in a temp file
    H->>H: sign a JWT valid 9 minutes
    H->>A: find rws-io installation, then ask a token for contents read
    A-->>H: installation token, 1 hour
    H->>C: keep the token, never the key
  end
  H-->>G: username x-access-token and the token
  G->>G: fetch over https
```

**Q2, the chicken and the egg.** The node needs rws's secrets to pull anything private, but the secrets would sit in a private repo it can only pull with them. Rec a: fleet join brings both along.

```mermaid
flowchart TB
  join["fleet join rws/node3\n(the person, at the node)"] --> agekey["node's age key, made on the node"]
  join --> blob["rws's secrets for this node,\nencrypted to that key, copied on"]
  agekey --> ready["helper can resolve the app key"]
  blob --> ready
  ready --> pull["anfs source pull: private repos over https"]
```

## Plan

On the job mesa-build (kernel).

1. **Built and merged** (needs no answer): `lib/anfs/github-app.sh` (the JWT, the installation,
   the token), `lib/anfs/git-credential.sh` (`anfs_gitcred get|store|erase` from variables the
   caller sets: the owner, the organisation, the secrets command, the API, the permissions; the
   cache; `anfs_gitcred_config_set|state|unset <owner> <helper> [--global | --file F]`: set
   refuses a helper of the person's in that scope and leaves it, unset takes only ours and the
   section when nothing else of the person's is in it), the register's `credential` activity.
   Tests: `packages/core/tests/git-credential.bats` against a fake GitHub API
   (`fixtures/github-api.py` on 127.0.0.1, checking each JWT's signature with a throwaway key's
   public half, its iss and times); path.bats for the register.
2. **After Q1:** the command on the library: `credential get|store|erase` (git's form: `!<cmd>
   credential --owner <owner> --org <org>`, git appends the action), `credential install|remove
   [<owner>...]` (the config's plan, `-n`, the rows THING CHANGE STATUS DETAIL; remove its exact
   reverse and the cache), `credential list` (each organisation, its owner, whether its app
   resolves, the config's state); its settings (the secrets command, the API, the permissions) in
   its `.env`; README, the skill's line; `anfs tool validate`.
3. **After Q2 and sardine:** the node's steps (below), then yoga's (anfs-0mi2s) done-when.
4. **After Q3:** where `install` writes on each kind of host; the agents' environment on the Mac
   is silo's `env` (anfs-4tfzx Q5).

The steps for rws's nodes, once answered: sardine gives rws its store and node3 and BP1 their age
keys (`fleet join`); the person creates `rws-io-anfs` (starling's recipe 1 to 4), its key straight
into rws's store as `rws/github-app-private-key`, its client id as `rws/github-app-client-id`; on
each node the command's `credential install rws-io` (its plan first), the secrets command
sardine's; BP1's rws/anfs remote to https; `anfs source pull` (and the updater's next run) pulls
rws/anfs with no person's key.

**Undo:** `git revert` of the job's kernel commit (two libraries no tool calls yet, one register
line, the tests); on a machine, the command's `credential remove` (the config entries and the
cache directory); the app itself, the person's in GitHub (uninstall, delete).

## Questions

1. Where the helper's command lives: a) silo's (anfs-4tfzx) forge tool, as its first slice (its
   name silo's Q1); b) core's `anfs source credential ...`, beside `anfs source pull`, its
   consumer, no new tool; c) another tool's. Rec: a (vrm's forge calls go there too, sbtb7 Q2;
   b would move later).
2. How a node holds its organisation's secrets before it can pull anything private: a) `fleet
   join` puts the node's encrypted secrets on it beside its age key (the owner's machine copies
   them; updates later by fleet); b) the secrets map's repository is public (SOPS keeps the values
   encrypted; names and recipients readable); c) OpenBao on rws's lab over the tailnet, the node
   known by its join. Rec: a (sardine builds it; asked here as its first consumer).
3. Where `install` writes: a node's global git config (one entry an organisation whose app
   resolves); on the person's Mac nothing in the person's config: automation gets the helper
   through its environment (silo Q5) and the person keeps SSH (starling Q3). Rec: yes.

**Decided:** (the person, 2026-12-30) Q1 a (the command is the forge tool's first slice, anfs-4tfzx), Q2 a (fleet join puts the node's encrypted secrets on it beside its age key), Q3 yes (nodes' global git config only; the person's own git config untouched). "Mostly because I want to get it working": a full security review of this mechanism comes before opening night (anfs-n5phd), the person wary of rolling our own security.

**Decided:** (the person, 2026-12-30, refining Q3) on a person's machine, agents' git (their jobs' worktrees, dispatched runs) uses the organisation's App, set in the job's own git config, never globally; the person's own git (their terminal, their global git config) keeps their login, untouched. The person wants their agents working as each organisation without waiting on them (badger anfs-gu7u9: a fleet of one).

## Log

### 2026-12-30

- Plan 1 ff-merged into kernel main (aa20715b, not pushed): git-credential.bats 15/15, path.bats 13/13 (its register lists updated); ownership, layering, calls clean; settings/runner/isolation fails as on main. Job removed. The command waits on Q1
- Spec and Plan written; built and tested lib/anfs/github-app.sh and git-credential.sh against a fake GitHub API (kernel aa20715b on mesa-build); Q1 to Q3 to the person
