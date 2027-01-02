---
type: item
id: anfs-4tfzx
title: "A core forge tool: one interface over GitHub and GitLab, app tokens through a git credential helper"
kind: plan
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [security]
name: silo
refs: [anfs-bjxsp, anfs-pydub, anfs-5sio4, anfs-c3tc]
created_at: "2026-12-22T03:25:36+08:00"
generated: {by: claude-code, at: "2026-12-22T03:23:25+08:00"}
---

# A core forge tool: one interface over GitHub and GitLab, app tokens through a git credential helper

The person, 2026-12-22 (anfs-bjxsp, question 4): should git become a core tool that gives one
interface over forges, as pcm wraps podman or as vsm takes its backends as plugins, with GitHub
and GitLab as plugins or configuration? It must carry what anfs-bjxsp decided: one GitHub App per
organisation, declared in `<org>/.anfs`; automation pushes and pulls over https through a git
credential helper handing git short-lived, narrowed app tokens; the app's key read only from the
organisation's secrets store through a configured secrets command.

This is an evaluation: nothing here is decided, and no code was changed. The detail (what was
read, the design, the GitHub facts checked on the web and what is unverified):
[the research](anfs-4tfzx-a-core-forge-tool-one-interface-over.research.md).

## In short

- **Yes, a core tool, shaped like vsm, not pcm.** pcm wraps one engine; forges differ in code
  (how a credential is minted, the API, the app setup), so each forge type is a plugin, and each
  organisation's forge is configuration in its `<org>/.anfs`. Called `fgm` here (the forge
  manager) until the person names it.
- **It does not wrap git or gh.** git stays git; gh and the person's identity stay in stack/git.
  The tool adds only what git lacks: who automation is on a forge (a job's narrow, short-lived
  credential), and the few forge calls the toolkit itself needs (repo create, the app's check).
- **GitHub is core's own plugin**: core may name GitHub, as it names Tailscale in tsm and
  github.com in `anfs src add <owner>`; the layering rule bars stack and harnesses, not forges.
  GitLab and Gitea are later plugins in any source.
- **The credential helper is off unless a job is named.** Automation gets it through
  `GIT_CONFIG_*` in its environment (anfsd's runs, a harness's sessions, the dev VM); the person's
  own clones keep SSH and are never handed the app's token.

## Recommendations

1. **Make it core, a new package `core/fgm`**, with a plugin contract as vsm's
   (`~/.local/lib/fgm.d/<package>/<type>.sh`, `fgm_plugin <type>`, `fgm_<t>_<op>`, capabilities),
   and GitHub's plugin in its own core package (`core/github`), so a host without GitHub installs
   none and GitLab's is a peer, not a special case. No `core/git` package: git stays the bootstrap
   prerequisite it is, and two packages named `git` in core and stack would shadow each other.
2. **Nothing existing moves out of stack/git.** It keeps gh (and fnox's `GH_TOKEN` wrap),
   git-filter-repo, `git account`, the identity, github and publish onboarding steps, `git.sh`,
   the nvim plugins and the global ignore: all of it is the person acting as themselves. Clean cut
   in the same change: `gh-create-repos` goes (it makes `-space`/`-ppm` repos, a layout that no
   longer exists); `git-reorg` stays the person's.
3. **One forge file per organisation in its `<org>/.anfs`** (`forges/<host>.yml`, e.g.
   `forges/github.com.yml`): `type`, `owner`, the app's ids (no secret), the secret's *name*, and
   the jobs (a name, the repos, the permissions it may ask for). It replaces the two files of
   anfs-bjxsp's proposal (`github/app.yml`, `github/jobs.yml`) with one that GitLab's plugin reads
   the same way. fgm reads every active source's forge files, keyed by host and owner; two sources
   declaring one owner is an error.
4. **Commands** (the research has each): `fgm ls`, `fgm show <owner>`; `fgm app import <owner>`
   (record the app the person made in GitHub's web interface, as decided) and `fgm app check`;
   `fgm app new` (the manifest flow) later; `fgm job ls`; `fgm credential get|store|erase` (git's
   helper, linked as `git-credential-fgm`); `fgm env --job J` (the `GIT_CONFIG_*` lines for
   automation); `fgm exec <owner> <job> -- CMD` (a token in one command's environment, for gh or
   curl); `fgm repo create`; `fgm token revoke`. No command prints a token to a terminal.
5. **The helper**: matched per organisation by URL prefix
   (`credential.https://github.com/<owner>.helper`), `useHttpPath` on so it sees the repo, an
   empty `helper =` first so macOS's osxkeychain never stores an app token; it mints a token
   narrowed to the one repo and to the job's permissions, answers with `password_expiry_utc`, and
   ignores `store`. Tokens cached in a per-user runtime directory (0700/0600), reused until ten
   minutes before they expire (at most 50 minutes of the hour), dropped on `erase`; never in argv,
   logs, events or output.
6. **Secrets**: `FGM_SECRETS_CMD` in `fgm.env`, the same two-verb contract as tsm's
   `TSM_SECRETS_CMD` (`get NAME`, `exec -- CMD`), run in the organisation's source directory so
   its own fnox config (or OpenBao's later) resolves the org's key. Core names no secrets tool.
   Putting the key there is the person's, with their tool (`vsm item add` reads stdin).
7. **SSH stays for the person.** Remotes stay `git@`; for an agent in the person's own session the
   harness's adapter applies `fgm env`, which adds `url.https://github.com/<owner>/.insteadOf
   git@github.com:<owner>/` with the helper, so the agent's git goes over https as the app and the
   1Password prompts stop for agents; the person's own pushes still go through 1Password (the
   rest of anfs-5sio4). anfsd's runs keep their empty helper unless the rule names a job.
8. **The dev VM never holds the org's key.** Its helper asks the host's fgm for a token over the
   toolkit API (`anfs rpc`, a verb fgm declares), as anfs-c3tc keeps real credentials on the host.
9. **`anfs src add <owner>` stays core/anfs's and does not call fgm**: its default forge
   (`https://github.com`) becomes a setting in `anfs.env` that fgm reads as its default too, and
   `anfs src ssh`'s github.com-only rewrite reads the same setting.
10. **Build order**: core/fgm with the contract and a fake plugin's tests; core/github (token,
    credential, check, import); anfs-io's forge file and the release job for vrm's tap push
    (anfs-bjxsp's "anfs-io first"); then `fgm env` in anfsd and in stack/claude's adapter; the
    VM's rpc verb; GitLab when an organisation needs it.

## Questions

**Needs the person:** answer the questions below.

1. The name: `fgm` (the forge manager, after pcm, pmm, vsm), or `git forge ...` as a git
   subcommand as stack's `git account` is, or another?
2. One forge file per organisation (`forges/github.com.yml`, app and jobs together), instead of
   anfs-bjxsp's `github/app.yml` and `github/jobs.yml`?
3. GitHub's plugin as its own core package (`core/github`), or inside core/fgm?
4. One secrets setting for every core tool (`ANFS_SECRETS_CMD` in anfs.env, tsm's moving to it in
   the same cut), or one per tool (`FGM_SECRETS_CMD` beside `TSM_SECRETS_CMD`)? Recommended: one,
   since it names the same tool on a host.
5. The helper only through `GIT_CONFIG_*` for automation (recommended), or also in the global git
   config on hosts that are automation only (the dev VM, a CI runner)?
6. The dev VM's tokens from the host over `anfs rpc` (recommended), or a key in the VM read
   through a service account?
7. Commits: should agents' commits on protected branches be made through the API (GitHub signs
   them as the app's bot), or pushed with git as now, unsigned? This matters once a ruleset asks
   for signed commits; today this Mac signs nothing.
8. anfs-bjxsp's question 2 is still open (agents' identity): one job per agent kind, or one bot
   with the agent in trailers? The tool supports either; the forge file differs.
9. GitLab: on gitlab.com its group access tokens need Premium and last at least a day. Is GitLab
   wanted soon (which organisation), or is it enough that the contract leaves room for it?
