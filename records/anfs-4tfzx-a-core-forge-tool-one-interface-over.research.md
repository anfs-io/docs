---
type: document
kind: research
created_at: "2026-12-22T03:25:36+08:00"
description: "Make the forge tool core, vsm-shaped: a plugin per forge type, configuration per org; GitHub first"
generated: {by: claude-code, at: "2026-12-22T03:23:29+08:00"}
---

# Research: A core forge tool: one interface over GitHub and GitLab, app tokens through a git credential helper

For [anfs-4tfzx](anfs-4tfzx-a-core-forge-tool-one-interface-over.md). Read on 2026-12-22, nothing
changed in any repo. **(v)** marks a fact checked on the forge's or git's own docs that day;
**[unverified]** what was not, to check before building on it.

## What was read

- anfs-bjxsp (the last two sections: the per-org app proposal and the person's answers),
  anfs-pydub (`<org>/.anfs`, `anfs src add <owner>`), anfs-5sio4 (SSH prompts),
  records/ip0qz2bvxy-push-credentials.md (the earlier options), anfs-c3tc's research (credentials by proxy).
- stack/packages/git: package.yml (gh, git-filter-repo, fnox's `GH_TOKEN` wrap, the onboarding
  steps identity, github, publish), README, `git-account` (accounts in `account.<host>.user`, the
  ssh key on each, gh adding it on github.com), install.sh (`gh auth login --web`, `gh repo
  create` for the person's settings repo), `git.sh` (`gacp`, `git-reorg`, `gh-create-repos`),
  the nvim plugins.
- stack/packages/vsm (README "Plugins: the contract", lib/vsm/plugin.sh) and stack/packages/1password
  (`meta.vsm.backend`, `links: [.local/lib/vsm.d/1password/]`).
- core/packages/pcm (wraps podman; core/podman installs it), core/packages/tsm (`TSM_SECRETS_CMD`:
  `get NAME`, `exec -- CMD`, run in the config's directory), core AGENTS.md (layering; policy is
  configuration; `<tool>.d/` extensions; vrm "names no forge"; hrm's invites not built; anfsd's
  run environment), core's `distro/lib/anfs/sources.sh` (`anfs src add <owner>` resolves to
  `https://github.com/<owner>/.anfs`; `anfs src ssh` rewrites only `https://github.com/*`).
- On this Mac (2026-12-22): remotes are `git@github.com:`; the only credential helper is
  Homebrew's system `osxkeychain`; no commit signing is configured.

## pcm or vsm: which shape

pcm wraps one engine (podman) with no plugin: docker is not supported, so nothing varies. vsm has
one interface and a plugin per backend type, shipped by the backend's package, with capabilities
for what only some backends do, and its accounts as configuration. Forges vary the way backends
do:

| | GitHub | GitLab | Gitea / Forgejo |
| --- | --- | --- | --- |
| Automation identity | a GitHub App, installed on the org (v) | a group or project access token, which creates a bot user (v) | a user's or org's access token [unverified] |
| Short-lived credential | installation token, one hour (v), minted from a JWT signed with the app's key, at most ten minutes (v) | tokens expire by date, a day at least (`expires_at`, YYYY-MM-DD) (v); OAuth apps' tokens last two hours [unverified] | scoped tokens, no expiry [unverified] |
| Narrowing per request | `repositories`/`repository_ids` (up to 500) and `permissions`, never wider than the installation (v) | a new project token per repo and scope set, revoked after use; creating one needs the Owner role (v) | none per request [unverified] |
| git over https | user `x-access-token`, the token as password (v) | any user name with a token; `oauth2` for OAuth [unverified] | the token as password [unverified] |
| Setup | the manifest flow, or the web UI | an Owner makes the first token | an admin makes a token |
| Commits through the API | signed by GitHub, Verified, when made as the app (v) | [unverified] | [unverified] |
| Tier | any | group tokens need Premium on gitlab.com, any tier self-managed (v) | any |

What differs is code, not values: so a plugin per type, configuration per instance (host, API
base for GitHub Enterprise Server or a self-hosted GitLab, owner, the app's ids). That is vsm's
shape: a type is a plugin, an account is configuration.

## What moves, what stays

Nothing existing in stack/git is the toolkit acting for an organisation; all of it is the person
acting as themselves (gh logged in as the person, the person's ssh key, the person's settings
repo). So nothing moves, and the new tool is new code:

| Stays in stack/git | Why |
| --- | --- |
| gh, fnox's `GH_TOKEN` wrap, git-filter-repo | the person's CLI and token |
| `git account` | the person's accounts and ssh key (later perhaps read from hrm's `identities.github`, not now) |
| onboarding: identity, github, publish | the person's name, sign-in and settings repo |
| `git.sh` (`gacp`, `git-reorg`), nvim plugins, the global ignore | the person's editor and shell |

Clean cut: `gh-create-repos` (makes `<org>/<name>-space` and `-ppm`) names a layout that no longer
exists; drop it. No `core/git` package: git is anfs's bootstrap prerequisite already, and a core
package named `git` would shadow stack's by source precedence. stack/git does not depend on the
new tool, nor it on stack/git.

## The tool: core/fgm

`fgm` is a working name (the forge manager, after pcm, pmm, vsm); Q1 asks.

**Layering.** Core may name GitHub: the rule bars stack and agent harnesses, and core already names
Tailscale (tsm) and github.com (`anfs src add`, setup's host keys). Core names no secrets tool: the
key comes through a secrets command, as tsm's.

**Plugins**, as vsm's: a forge type's package ships `~/.local/lib/fgm.d/<package>/<type>.sh`
(`links: [.local/lib/fgm.d/<package>/]`, `meta: {fgm: {forge: <type>}}`), registering with
`fgm_plugin github` and defining `fgm_<t>_<op>`. A first contract:

| Function | Does | Required |
| --- | --- | --- |
| `capabilities` | `short_lived` (minted per request, expiring by itself), `revoke`, `app_manifest`, `api_commit` | yes |
| `token <forge file> <job> <repo>...` | mints the job's credential for those repos; prints TSV `expiry_utc` then the token on stdout, to fgm only | yes |
| `git_user` | the user name git sends (`x-access-token`) | yes |
| `check <forge file>` | the key reads, the app and installation exist, the installation covers the jobs' repos, the app's permissions cover the jobs' (and which it has beyond them) | yes |
| `app_import <owner> ...` | the app's ids, from the forge, into the forge file | yes |
| `app_new <owner>` | the manifest flow | with `app_manifest` |
| `revoke <token>` | revokes before expiry (GitHub: `DELETE /installation/token` [unverified]) | with `revoke` |
| `repo_create <owner> <name> [--private]` | as the app | yes |
| `env_names` | the variables `fgm exec` sets (`GH_TOKEN`; GitLab's `GITLAB_TOKEN`) | yes |

GitHub's plugin is `core/github` (Q3), the reference implementation; GitLab's later, in any source.
A fake plugin backs the tests, which check (as vsm's do) that no token is in any output, argument
or log.

**The forge file**, one per organisation, in its `<org>/.anfs` (Q2):

```yaml
# forges/github.com.yml in anfs-io's .anfs (no secret here)
type: github
owner: anfs-io
app:
  name: anfs-io-anfs
  id: 123456            # filled by fgm app import
  client_id: Iv1.xxx
  installation_id: 789
  key: ANFS_IO_APP_KEY  # the name the secrets command resolves, in this source's directory
jobs:
  push:    {repos: ["*"], permissions: {contents: write}}
  release: {repos: [system, stack, homebrew-tap], permissions: {contents: write}, bypass: true}
  invite:  {permissions: {members: write}}
```

The app's permissions must cover the union of the jobs'; `fgm app check` says when they do not, and
which the app has beyond them. `bypass: true` is a note that the app is a ruleset bypass actor
for that job's repos (rulesets accept GitHub Apps as bypass actors, "always" or "for pull requests
only" (v)); setting that is the blueprint's (anfs-bjxsp, 5), not fgm's.

**Commands:**

| Command | |
| --- | --- |
| `fgm ls` | `FORGE TYPE OWNER APP JOBS STATUS`, every active source's forge files |
| `fgm show <owner>` | one forge: the app, its jobs, its check |
| `fgm app import <owner> [--app-id] [--installation-id]` | the app the person made in the web UI (decided for anfs-io): ids into the forge file; says to put the key in the secrets store under its name |
| `fgm app check [owner]` | the plugin's check |
| `fgm app new <owner>` | later: the manifest flow, the key handed to the person's secrets tool on stdin |
| `fgm job ls [owner]` | the jobs |
| `fgm credential get\|store\|erase` | git's helper protocol (`git-credential-fgm`, so `credential.helper = fgm`) |
| `fgm env --job J [--owner O]` | the `GIT_CONFIG_COUNT/KEY_n/VALUE_n` that turn the helper on for one process tree |
| `fgm exec <owner> <job> [--repo R] -- CMD` | the token in CMD's environment only (`GH_TOKEN` for gh, curl) |
| `fgm repo create <owner>/<name> [--private]` | as the app (needs the org's administration permission [unverified]) |
| `fgm token revoke [--all]` | revoke what the cache holds and empty it |

`fgm.env`: `FGM_SECRETS_CMD` (or anfs.env's, Q4), `FGM_TOKEN_REUSE` (default 50m, at most 60m),
`FGM_DEFAULT_JOB` (empty: no job, no token).

## The credential helper

git's own rules (v, git-scm.com gitcredentials and git-credential):

- `credential.<url>.*` matches when the URL is a prefix by path segment: `https://github.com/anfs-io`
  matches `https://github.com/anfs-io/stack.git`, not `https://github.com/anfs-iox/...`. So the
  helper is scoped per organisation by URL.
- Without `credential.useHttpPath`, git sends no path to helpers; with it, the repo's path. fgm
  sets it in the same scope, to narrow the token to one repo.
- An empty `helper =` resets the list: the scope starts with it, so macOS's `osxkeychain` (set in
  Homebrew's system gitconfig here) never sees or stores an app token. That a scoped empty value
  resets the list for that URL only is to be proved in a test [unverified].
- A helper may answer `password_expiry_utc`; `git credential fill` ignores an expired one. `quit=1`
  stops git asking anyone else or prompting.
- The helper cannot tell a fetch from a push (it gets protocol, host and path), so the job's
  permissions decide: a read-only job for fetch-only automation.

How fgm answers `get`: find the forge file for host and owner; the job from `FGM_JOB` (set by
`fgm env`); none: answer nothing (git falls through to SSH or fails). Else reuse a cached token
for (host, owner, job, repo) still ten minutes from expiry, or mint one narrowed to that repo and
the job's permissions; answer `username=x-access-token`, `password`, `password_expiry_utc`.
`store`: ignored. `erase` (git got a 401): drop that cache entry.

The cache: `$XDG_RUNTIME_DIR/fgm` on Linux, a 0700 directory under the per-user `$TMPDIR` on macOS,
files 0600, never under `~/.cache` (backed up, synced). Never logged: the key goes from the
secrets command to openssl on a pipe, the JWT and token to curl on stdin (`-H @-`), never argv;
`anfs_debug` names the job and repo, never a value; events carry the job, never the token.

Turning it on, per context:

| Context | How |
| --- | --- |
| anfsd's runs | today every helper is reset and `GIT_TERMINAL_PROMPT=0`: a run whose rule names a job also gets `fgm env --job J`'s lines; else none (the safe default) |
| an agent in the person's own session | the harness's adapter (stack/claude's) applies `fgm env`, which also adds `url.https://github.com/<owner>/.insteadOf git@github.com:<owner>/`, so the agent's git goes over https as the app; the person's shell is untouched |
| the dev VM | `fgm env` in its agents' environment; the VM's fgm gets tokens from the host's over `anfs rpc` (a verb fgm declares), so the key never enters the VM (anfs-c3tc's stance) |
| CI | not needed: Actions has its own token, and trusted publishing (anfs-bjxsp, 2) |

SSH stays for the person's own pushes and fetches: remotes stay `git@`, the helper is https only,
and the 1Password approvals for the person are anfs-5sio4's other directions (approval duration,
forwarding into the VM for the person's own use).

Signing: an app's commits made through the API (GraphQL `createCommitOnBranch`, REST contents) are
signed by GitHub and shown Verified, when the request is the app's and carries no custom author,
committer or signature (v: GitHub's signature verification docs and its 2021-09-13 changelog).
Commits pushed with git over https carry whatever the local commit has: unsigned, here. That
matters only once a ruleset asks for signed commits (Q7).

## `anfs src add <owner>`

It stays core/anfs's and does not call fgm (fgm is optional; `anfs src` must work on a bare
bootstrap). The hard-coded `https://github.com` becomes `ANFS_SRC_FORGE` in anfs.env (policy is
configuration), read by fgm as its default forge too, and `anfs src ssh` rewrites the same host,
not only github.com. A GitLab organisation is then `anfs src add https://gitlab.com/<org>/.anfs`,
or the bare owner on a host whose setting is gitlab.com. Whether GitLab accepts a project path
starting with a dot is [unverified] (anfs-pydub noted it).

## Later forges

GitLab: its plugin keeps a group access token (Owner-made, `api` scope) as the org's key in the
secrets store, and mints a project access token per job and repo, expiring the next day and revoked
when the cache drops it (`revoke`); no `short_lived`. An OAuth application with two-hour tokens is
the alternative [unverified]. Rotation of the org's token is GitLab's `self_rotate` (v). Gitea and
Forgejo: a plugin over their token API, no `short_lived`, no narrowing; whether that is acceptable
is a decision for when one is needed.

## GitHub facts checked (2026-12-22)

| Fact | Source | |
| --- | --- | --- |
| Installation tokens last one hour; `repositories`/`repository_ids` (up to 500) and `permissions` narrow them, never wider than the installation | docs.github.com, REST "Create an installation access token for an app" | (v) |
| The JWT is RS256, `iss` the client id (or app id), `exp` at most ten minutes, `iat` 60 s back | docs.github.com, "Generating a JWT for a GitHub App" | (v) |
| git over https: `x-access-token` and the token | docs.github.com, "Authenticating as a GitHub App installation" | (v) |
| API commits signed and Verified, as the app, with no custom author/committer/signature | docs.github.com, "About commit signature verification"; changelog 2021-09-13 (createCommitOnBranch) | (v) |
| GitHub Apps can be ruleset bypass actors, "always" or "for pull requests only" | docs.github.com, "Creating rulesets for a repository" | (v) |
| Manifest flow: POST to `github.com/organizations/<org>/settings/apps/new`, `POST /app-manifests/{code}/conversions` returns `id`, `pem`, `webhook_secret`; all within an hour; `public: false` accepted | docs.github.com, "Registering a GitHub App from a manifest" | (v); a private app through it, and a loopback `redirect_url`, [unverified] |
| Terraform's GitHub provider cannot create apps, can manage an installation's repos | registry page did not render | [unverified] |
| `DELETE /installation/token` revokes a token | | [unverified] |
| Repo creation in an org by an app needs the administration permission | | [unverified] |
| Rate limits on minting installation tokens | | [unverified] |
