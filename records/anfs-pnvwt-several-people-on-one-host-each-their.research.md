---
type: document
kind: research
description: "It can work: Claude Code keeps a login per config directory and Remote Control needs only a claude.ai login per process, so two people's agents can run on one host; the boundary that keeps each person's credentials theirs is an OS user per person, which anfs already supports as one install per user (two nodes on one host), once ports, the ui's loopback trust and seats are made per person."
created_at: "2026-12-31T09:10:54+08:00"
---

# Research: several people on one host, each their own Claude subscription, agent and Remote Control

For [anfs-pnvwt](anfs-pnvwt-several-people-on-one-host-each-their.md).

Read-only, 2026-12-31: Claude Code's docs at code.claude.com and Anthropic's legal pages (fetched
today, Claude Code 2.1.358 installed here, only `claude --help` run); anfs from the kernel and
extensions clones at main and this store. No login, credential, keychain item or token was read.

## 1. The answer

**It can work.** Claude Code documents a login per configuration directory, so one machine can
hold several claude.ai accounts at once; Remote Control needs a claude.ai login and one process per
remote session, so two processes under two directories can each be someone's Remote Control. What
the docs do not say in so many words is "two Remote Control sessions under two accounts on one
machine": that follows from the two facts and needs a ten-minute test with two accounts (Q2).

The boundary is the question, not the mechanism. A config directory per person under one OS user
(b) works, but every agent of that user can read the other person's login and transcripts: nothing
in the OS stops it. An OS user per person (a) is the boundary Linux and macOS give, and anfs
already runs as one install per user. So (a) turns "one shared host" into "two anfs nodes on one
host", which is the distributed design the person already expects to work, with a few per-host
clashes to remove (section 4).

## 2. What Claude Code allows (facts, each cited)

| Fact | Source |
|---|---|
| Several accounts at once: "give each account its own configuration directory ... set the `CLAUDE_CONFIG_DIR` environment variable ... Each directory has its own settings, session history, and claude.ai login or API key." (Console sign-ins without an API key are the exception: stored outside the directory.) | [authentication#log-in-with-multiple-accounts](https://code.claude.com/docs/en/authentication#log-in-with-multiple-accounts) |
| `CLAUDE_CONFIG_DIR`: "Override the configuration directory (default: `~/.claude`). All settings, session history, and plugins are stored under this path ... Useful for running multiple accounts side by side." Set in the shell, user or managed settings; ignored in project and local settings. | [env-vars](https://code.claude.com/docs/en/env-vars) |
| It moves `.claude.json` too: "a different directory for your personal settings, session history, plugins, and `.claude.json` file". Exception: `child-logs/` (Remote Control server logs) "stays in `~/.claude` if you set the `CLAUDE_CONFIG_DIR` variable". | [claude-directory#directory-locations](https://code.claude.com/docs/en/claude-directory#directory-locations), [#application-data](https://code.claude.com/docs/en/claude-directory#application-data) |
| Where credentials live: macOS, the encrypted Keychain (falls back to `~/.claude/.credentials.json`, mode 0600, when the Keychain rejects the write, "such as when it's locked in an SSH session"); Linux, `~/.claude/.credentials.json` mode 0600; Windows, `%USERPROFILE%\.claude\.credentials.json`. With `CLAUDE_CONFIG_DIR`, the file is under that directory "and keys the macOS Keychain entry to that directory too, so a session with a different `CLAUDE_CONFIG_DIR` reads a different entry". | [authentication#credential-management](https://code.claude.com/docs/en/authentication#credential-management) |
| Transcripts and history are plaintext; "OS file permissions are the only protection." | [claude-directory#plaintext-storage](https://code.claude.com/docs/en/claude-directory#plaintext-storage) |
| Remote Control requires a Pro, Max, Ultra, Team or Enterprise plan; "API keys are not supported"; sign in through claude.ai with `/login`; not available through Bedrock, Vertex, Foundry, an `ANTHROPIC_BASE_URL` other than api.anthropic.com, or a Claude apps gateway; unavailable with `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` or `CLAUDE_CODE_DISABLE_FEATURE_FLAGS`. On Team and Enterprise an Owner enables it first. | [remote-control#requirements](https://code.claude.com/docs/en/remote-control#requirements) |
| The long-lived token (`claude setup-token`, `CLAUDE_CODE_OAUTH_TOKEN`) "can't establish Remote Control sessions": each person needs a real `/login` in their own directory. | [authentication#generate-a-long-lived-token](https://code.claude.com/docs/en/authentication#generate-a-long-lived-token) |
| "One remote session per interactive process: outside of server mode, each Claude Code instance supports one remote session at a time." Server mode (`claude remote-control`) serves up to `--capacity` sessions (default 32) under one login. | [remote-control#limitations](https://code.claude.com/docs/en/remote-control#limitations), [#start-a-remote-control-session](https://code.claude.com/docs/en/remote-control#start-a-remote-control-session) |
| Starting with a name: `claude --remote-control "My Project"` (interactive), `claude remote-control --name "My Project"` (server), `/remote-control My Project` (in a session). The title is the name given, else `/rename`'s, else the last message, else `<hostname>-<words>` (prefix: `CLAUDE_REMOTE_CONTROL_SESSION_NAME_PREFIX`). The docs say nothing on which characters a name may hold (a slash, as in `anfs/marketing`). | [remote-control#start-a-remote-control-session](https://code.claude.com/docs/en/remote-control#start-a-remote-control-session), [#connect-from-another-device](https://code.claude.com/docs/en/remote-control#connect-from-another-device) |
| "Auto-connect signs in with your own claude.ai account, so a session it starts appears only in your own account's Claude apps and grants no one else access." `remoteControlAtStartup: true` in user settings turns it on for every session; a project file's `true` is ignored. | [remote-control#enable-remote-control-for-all-sessions](https://code.claude.com/docs/en/remote-control#enable-remote-control-for-all-sessions) |
| The first run asks once: `Enable Remote Control? (y/n)`, and `Trust <directory>? [y/N]` in an untrusted directory; with no terminal it exits with `Workspace not trusted`. | [remote-control#requirements](https://code.claude.com/docs/en/remote-control#requirements) |
| Outbound HTTPS only, "never opens inbound ports"; the transcript is stored on Anthropic's servers while connected. A session that outlives its login disconnects until the person signs in again. | [remote-control#connection-and-security](https://code.claude.com/docs/en/remote-control#connection-and-security), [authentication#renew-an-expiring-login](https://code.claude.com/docs/en/authentication#renew-an-expiring-login) |
| Settings scopes: user `~/.claude/settings.json` (under `CLAUDE_CONFIG_DIR` when set), project `.claude/settings.json`, local `.claude/settings.local.json`, managed (system-wide, per OS). | [settings](https://code.claude.com/docs/en/settings) |

## 3. The terms (cited, not overstated)

- Consumer plans (Free, Pro, Max, Ultra) are under the [Consumer Terms](https://www.anthropic.com/legal/consumer-terms); Team, Enterprise and the API under the [Commercial Terms](https://www.anthropic.com/legal/commercial-terms) ([legal-and-compliance#license](https://code.claude.com/docs/en/legal-and-compliance#license)).
- Consumer Terms, section 2 (Your Anthropic Account): "You may not share your Account login information, Anthropic API key, or Account credentials with anyone else. You also may not make your Account available to anyone else." They do not say an account is limited to one machine, nor forbid two people's accounts on one machine.
- Claude Code's usage policy: "Advertised usage limits for Pro, Max, and Ultra plans assume ordinary, individual usage"; OAuth "is intended exclusively for purchasers of ... subscription plans"; third parties may not "route requests through Free, Pro, Max, or Ultra plan credentials on behalf of their users", nor "collect, store, or intermediate Claude.ai credentials"; it does not "prevent an end user from signing in to the unmodified Claude Code binary with their own Claude subscription, including where a platform hosts Claude Code" ([legal-and-compliance#authentication-and-credential-use](https://code.claude.com/docs/en/legal-and-compliance#authentication-and-credential-use)).
- What this means here: each person signing in with their own subscription, on Anthropic's own flow, in the unmodified binary, is the documented case. anfs must never hold, copy or hand out a person's login (it does not today: the claude adapter reads only `claude auth status --json`'s `loggedIn`). Under (b) one person's agents can read the other's credential file or Keychain entry; whether that is "making the Account available" is not for us to rule on, but it is the shape those sentences warn against, and (a) avoids it. If anfs ever offers hosts to customers (rws), the "Can customers offer Claude Code in their products?" conditions apply (Commercial Terms; each end user authenticates with their own credentials).

## 4. anfs's side today

| Part | What it does now | Under several people on one host |
|---|---|---|
| hrm (kernel `packages/hrm`) | People: `people/<handle>/person.yml` (identities git, github, tailscale; level); seats in `space.yml`'s `hrm.people`, one `owner: true` a space; `hrm show` resolves you from `ANFS_HRM_ME` or git's email. "Not built yet": the dashboard's signed-in person, invite and revoke. | Who a session belongs to has no field: no OS login in a record, and nothing reads seats when an agent starts. |
| agm sessions (`agm session create`, sessions.sh) | Starts the harness's command on the session host "in your login shell's" environment; names it by the space's id; no per-person environment, no `CLAUDE_CONFIG_DIR`; does not pass `meta.harness.start.remote_control` (only mx does; rugby anfs-0pksx is adding Remote Control at launch). | Runs as whoever runs it: fine under (a); under (b) it would need to set the person's directory. |
| herdr (the session host) | One core per OS user (`HC_SESSION=anfs`), launchd on macOS, systemd user with linger on Linux (its `check`); `start --env-file` already gives a session a fixed environment. | Per OS user already: (a) needs nothing; (b) could pass `CLAUDE_CONFIG_DIR` through `--env-file`. |
| The coordinator lease | One session a space, `$ANFS_STATE_HOME/leases/<space id>/coordinator.json`: a file in one user's state. | Under (a) each person's install has its own leases; a space must be in one person's install only, or two coordinators can claim it (one per user). |
| The claude package | `meta.harness` paths fixed at `~/.claude` (skills, `CLAUDE.md`, settings); wsm.d's settings writer writes hooks and the guard to `$HOME/.claude/settings.json`, ignoring `CLAUDE_CONFIG_DIR`. | (b) breaks the guard: a session in another config directory runs without agm's hooks or guard. (a): nothing. |
| anfsd, nats, the ui, dsmd | User services; fixed default loopback ports as settings (`ANFS_NATS_PORT=47222`, `ANFS_UI_PORT=9292`, anfsd's RPC and hooks ports); the ui treats any request from 127.0.0.1 as the person's and tailnet requests by `Tailscale-User-Login` against `ANFS_UI_WRITERS`. Headless runs (dispatch) use the host user's default Claude login. | (a): a second user's install clashes on the ports unless its settings differ, and every local user's browser reaches the other's ui on loopback as "the person" (candy anfs-ip65w: "a second local user reaches the loopback ports ... and the ui on loopback (no auth: writes)"). |
| The stated rule | candy anfs-ip65w: "one person per host is the supported configuration" until sand anfs-ca45b (ring 0 under its own identity). events SPEC §4: self-asserted actors are "acceptable only on one person's development host". | This item changes that rule: the person's decision (Q1). |
| Homebrew | cross-platform: one admin user owns the brew prefix; other users run the tools and never write it; ppm says what the owner must install. | (a) is already the supported install shape for a second user. |
| Fleet | badger anfs-gu7u9: "one operator a node"; a fleet device is a person's (`fleet/devices/<person>/`); a node is held by an organisation. spider anfs-0v0i6: a person's skills and AGENTS.md travel with them to their devices, "a shared node does not" install them. tango anfs-ceeb: NATS accounts per organisation. | A shared host is one node with several people: the node's operator is one (the admin user); each person's install on it is theirs. spider's "a shared node does not" needs a rule for a person's own OS user on a shared node (Q7). |

## 5. The options compared

| | (a) An OS user per person | (b) One OS user, a config directory per person or per space | (c) A container or VM per person |
|---|---|---|---|
| Isolation | The OS's: own HOME, files, Keychain (macOS) or 0600 credentials (Linux), processes, transcripts. Root and the admin still see all. | None between people: the same uid reads every directory, credential and transcript; an agent can be told to. A config dir per space for one person is fine (that is what the docs show it for). | Strong (a VM) to medium (a rootless container under one uid shares the kernel and, if mounted, the host's files). |
| Claude login | Each user `claude` then `/login` (or `agm harness login claude`) once; macOS Keychain per user, Linux `~/.claude/.credentials.json`. | `CLAUDE_CONFIG_DIR` per person; Keychain entry per directory on macOS, a file per directory on Linux. | Inside: a file (no Keychain); Claude Code documents a dev container that keeps the login in a volume ([authentication#log-in-to-claude-code](https://code.claude.com/docs/en/authentication#log-in-to-claude-code)). |
| Remote Control | Each user's sessions on their own account; the name per space. | Works per directory (one process each); every process can see every directory. | Works (outbound HTTPS only). |
| What anfs must change | Ports per install (a setting each, or derived from the uid); the ui's loopback trust (a socket only its user can open, or a login); a space installed in one person's install only (wsm refuses a space whose seats do not hold that user's person); hrm's record names the OS login; the two installs on one host joined by a bus link like two nodes (dresser anfs-74cd8's leaf, over loopback). | `agm session create` sets the harness's config directory from the session's person; the claude package's paths, its settings writer and `agm apply` follow `CLAUDE_CONFIG_DIR` into every directory in use; anfsd's headless runs pick a directory per route; the ui says whose agent. | A session host inside the container or VM (agm runs herdr there), the space's repositories mounted or cloned in, the bus reached from inside; a VM per person is a fleet node per person. |
| Effort | Medium: mostly settings and two checks; the cross-install link is fleet's work already planned. | Small to start, then a long tail (every place that assumes `~/.claude`), and the boundary never comes. | Large (a container session host is new); a VM is the fleet path, nothing to add now. |
| What breaks | Two users' installs on one Mac: a user not logged in at the GUI may not run launchd agents (to verify on macOS; Linux uses linger, which herdr already checks). | The guard and hooks in any directory but `~/.claude`; anyone's agent reading the other's login; costs and limits mixed in one user's runs. | The person's own tools and skills (spider) must be in the image; the phone reaches the agent only through Remote Control. |
| EC2 (Debian) | The normal shape: `adduser` each person, linger on, their own install; one admin owns brew (Linuxbrew) and system packages. | Possible; not a boundary on a host strangers share. | pmm VMs inside an EC2 instance need nested virtualisation (not checked per instance type); containers (podman) work; an instance per person is fleet's distributed case. |
| This Mac | Possible (a second macOS account), but this Mac is Roteoh's and one person's (two-machines memo); not the target. | The quick way for one person's two subscriptions (Roteoh's and their own). | Not for the use case. |

## 6. Recommendation

(a), an OS user per person, as the supported shape for a host several people share, Debian
first (EC2), macOS later. It reuses what exists: an install per user, herdr per user, hrm's people,
the bus link between installs that fleet and dresser are building. The first steps are small and
CLI-first: hrm's record names a person's OS login; wsm and agm check a space's seats against the
user they run as; each install's ports come from its settings with a clash check; the ui stops
trusting loopback on a host with more than one person. (b) stays what Claude Code's docs offer it
for: one person's several accounts (a config directory per space), never two people's. (c) is
fleet's (a VM per person is a node) and needs nothing now.

Not for Friday: Melissa works on her own laptop, one person on one host; rugby (anfs-0pksx) carries
her Remote Control at launch and the name.
