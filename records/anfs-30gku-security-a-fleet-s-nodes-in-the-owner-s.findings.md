---
type: document
kind: findings
description: Proposes the security tag for 81 open items and opening-night for 64 (25 of them both), and ten items still to file, from a sweep of the 557 open items (2026-12-30)
created_at: "2026-12-30T03:53:10+08:00"
---

# Security and opening night: the tags proposed, and the gaps

The person (2026-12-30) named anfs's first public release **opening night** (docs `GLOSSARY.md`)
and asked that security items be tagged `security`. This is a proposal: no item's fields were
changed. bellows (this item) already carries `security`, `fleet` and `opening-night`.

How it was swept: `wim list` (1084 items, 557 open: not done, not dropped); every open item's
title read; the bodies of all 557 scored for security, secret, credential, token, grant, key,
signing, trust, permission, auth, sandbox, scope; `dsm search` for security, secret, credential,
signing, trust, permission, public, licence, transcript, pinning, opening night; then each
candidate's goal read. Items already tagged `fleet` stay so: the two tags add, never replace.

## 1. `security` (81)

| Id | Alias | Title | Why |
|---|---|---|---|
| anfs-30gku | bellows | Security: a fleet's nodes in the owner's .anfs, the case against reviewed | Tagged already: what a node's record exposes in a shared `.anfs` |
| anfs-qopfp | sailor | Agents ssh to fleet hosts with their own key and a narrow account, not the person's 1Password | Agents act as the person through the person's ssh key today |
| anfs-0mi2s | yoga | BP1 pulls rws/anfs unattended: watch the updater with it unpullable, then the GitHub App | A host's own credential for a private repo, not the person's forwarded agent |
| anfs-xd0jk | talc | Publishers apart from operation: .anfs private, published package repos public, subscribed alone | Draws the line between what an organisation publishes and what stays private |
| anfs-kb17o | summit | A space works only in repositories its organisation owns; cim moves to an rws repository | An enforced boundary between organisations' repositories and documents |
| anfs-74cd8 | dresser | A bus link across two fleets: LGAT's Mac a leaf of Roteoh's hub, scoped to the organisation lgat | The bus's scopes across organisations: what a leaf may read and publish |
| anfs-7qwxj | eclipse | Security documents: the tiers, grants and trust, a consumers' page and a developers' standard | The security model written down, for consumers and developers |
| anfs-gdrxe | bowling | Review the four open security designs with eclipse, at the keyboard | The person's review of the security designs together |
| anfs-ca45b | sand | Security architecture: a small trusted core (ring 0) and userland, enforced by process boundaries | The trust boundary between core and third-party packages |
| anfs-ccw7p | rivet | Evaluate: security-audit skills for the policy branch (anfs-m1y4f), psm vs the web | Which security audit runs on anfs's own code |
| anfs-ip65w | candy | anfsd in production: what limits it (scale, security, operations) and the items to make it ready | anfsd's security limits once it runs an organisation's hosts |
| anfs-3nxei | mason | Guide: sharing a space across machines and organisations (on, off, uses, limits, security) | The user guide's security part for joins |
| anfs-rj986 | trophy | The ui plugin for joins, after the CLI walk-through and a review of the uses and security | What the ui may allow for joins waits on a security review |
| anfs-3djxi | crown | Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls | Nothing verifies an update today: signing and the updater's trust |
| anfs-bjxsp | starling | Automation never acts as the person: an app per organisation, trusted publishing, break-glass | Automation's own identity, trusted publishing, break-glass |
| anfs-4tfzx | silo | A core forge tool: one interface over GitHub and GitLab, app tokens through a git credential helper | App tokens held by a credential helper, never in a URL or a file |
| anfs-bj4pp | cork | Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate) | Signing and provenance of what anfs ships |
| anfs-eg9ko | valve | Pin and upgrade: channels, the machine's pins, anfs upgrade, and the ui's automatic-upgrade switch | The updater's trust: a machine on a release, not whatever main says |
| anfs-unabz | meatball | A lock of what a machine resolved: each source's commit, to reproduce or roll back a machine | Pinning what a machine runs, and a way back from a bad source |
| anfs-tb0df | taco | Deferred: from the addressing review: trust, organisations off GitHub, cross-org delegation, knobs | Adding an organisation runs its install scripts: the trust it takes |
| anfs-c3tc | crocus | Agent credentials by proxy: VMs get placeholders, the host injects the real values | Agents' secrets never enter a guest |
| anfs-i7wc | tuna | The sandbox is the boundary: boxed dispatched runs for every harness | The boundary for unattended runs, the same for every harness |
| anfs-g5i69 | bonfire | Evaluate: NVIDIA OpenShell vs our command policy, pmm VMs and pcm boxes (incorporate, lift) | Agent isolation compared with our command policy |
| anfs-zu0n9 | terrier | Policy enforced in each harness: anfsd applies the merged policy per harness | The command policy enforced, not only declared |
| anfs-30w1u | shelf | anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says | A child space can loosen approvals anfsd should hold tight |
| anfs-jk4ju | wildfire | anfsd reads approvals: at the top of space.yml only: drop runtime@27565cf's policy.approvals | Approvals read from two places: one may loosen the other |
| anfs-qddyy | monkey | Run profiles: a space declares what a run may use; a run starts with one, picked never invented | Least privilege for runs (roles' one remaining job) |
| anfs-97sld | tortoise | Runs through herdr can reach herdr-core's socket: no HC_* in a run, the socket among its secrets | A sandbox escape through herdr's socket and mods |
| anfs-ne9ln | cobalt | A help sweep ran a bare agm resume: a command that changes the machine ran without asking | An agent changed the machine without the person's go |
| anfs-r43pk | cocoa | A space governs its own repositories: a subspace's guard is delegated to its own space.yml | A parent space's guard reaching into a child's repositories |
| anfs-udrnk | chestnut | A job's own anfsd and bus in its sandbox, so a trial ui or an RPC test never meets the live one | A job's sandbox reaches the live anfsd and bus |
| anfs-djhbn | spindle | anfs.log's start line records a secret given as an option | A secret kept in the clear in anfs.log |
| anfs-sakp8 | crow | Containers on a Mac can forge tailnet identity headers via host.containers.internal | Any container can impersonate a tailnet user to a host service |
| anfs-z9lwe | parlor | postgres, valkey and glitchtip publish on 0.0.0.0 by default: on a Mac that is the LAN | Databases open to the LAN by default |
| anfs-eosq3 | lockbox | ui-kit: a form posted without JavaScript gets a 403 (Origin null under no-referrer) | The ui-kit's origin (CSRF) check: the fix must keep it tight |
| anfs-3u87v | guppy | ui auth (Tailscale identity, passkeys later) and a browser CLI for agents (chrome-devtools-axi) | The ui has no login today |
| anfs-4ojg | ladder | anfs-ui: who may write from the tailnet (phone read-only?) | The phone's requests look local, so they may write |
| anfs-qu9s8 | onyx | tsm in core: the tailnet's serves from the CLI and a ui plugin, a secure configuration checked | The tailnet's policy is allow-all; a secure configuration checked |
| anfs-dwzba | bittern | A write through RPC says who: the ui's viewer in each call, and in approval.given's actor | The toolkit API's grants carry no who; tokens never rotate |
| anfs-ceeb | tango | Owners on the tailnet and the bus: tags and NATS accounts per owner, a shared agents account | The bus's accounts and the tailnet's tags per owner |
| anfs-5g2cf | teacher | The hub attests host: an event sourced from a leaf's stream is that leaf's, whatever it says | A leaf can forge events as the hub |
| anfs-1pu8y | tofu | Layer publisher users scoped by space: cnfs publishes into cnfs's spaces only, never anfs-dev | A bus user may publish into any space |
| anfs-nxnc8 | mayfly | Agents and SSH across a fleet: no hang, ask the other host, narrow keys, every remote call seen | Narrow keys and every remote call seen |
| anfs-u8krt | plaza | dvm 0.1: leaves join a hub for named spaces: invite, join, approve, with git and public keys only | Joining with public keys only, approved by the hub |
| anfs-m5qb3 | millpond | dvm's device in code: the anfs device command, the devices/ kind, DEVICE_<device> accounts, keys | Each host's bus account and keys as records |
| anfs-pz4sy | collie | Integration tiers: a person and a host into an anfs organisation, from portal guest to operator | What each level of access to an organisation grants |
| anfs-zzmqe | hinge | A second human co-creates: consultant by default, employee and trusted as presets | A second person's permissions, least by default |
| anfs-ox8dn | singer | hrm: people as source resources, a space's seats, identity resolution, then invite and revoke | Invite and revoke: access that can be taken back |
| anfs-zm2r | stool | Review sudo for organization users on their own machines (passwordless, scoped, or none) | Privilege on an organisation's machines |
| anfs-5sio4 | thunder | SSH signing and pushes without a prompt every few minutes, for the Mac and the dev VM | Commit signing and its keys forwarded to a VM |
| anfs-umsto | cliff | Harness sign-in: detect an expiring Claude Code login, sign in from the ui without a terminal | A harness's login handled through the ui |
| anfs-mm0od | saffron | Deferred: retroactive policy changes (redacting what was already readable) | Redaction of what was already readable |
| anfs-n6t6q | yogurt | Audit: an off-host, append-only copy of each host's event log; a rewritten month file detected | A tamper-evident audit log |
| anfs-xvox | biscuit | Dev VMs that know the project: credentials carried in, tooling detected | Credentials carried into a VM, not copied |
| anfs-067x | crimson | pmm image export/push of an installer image: its install state and the ssh key | An exported image could carry its install's password and key |
| anfs-zfmk | empire | psm's npx `version` reads an unverified key | A skill's version read from an unverified key |
| anfs-bk802 | herring | psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin | Audits shown before a third-party skill is installed |
| anfs-0pj3 | syrup | fnox on OpenBao: the vault provider with bao, AppRole login, cim's Proxmox token moved in | Machine secrets in OpenBao |
| anfs-2ee4 | pastry | Tofu state encryption on OpenBao transit: a key per cim site, per ctm tenant; break-glass | Infrastructure state encrypted, a key each |
| anfs-j9te | alley | OpenBao in production: the key from 1Password, recovery keys, restore drill, audit | The secrets store's own keys and recovery |
| anfs-1sw5 | polo | simplify, or keep flexible (a review) | The secrets layer's shape (secrets unit) |
| anfs-ftkl4 | sardine | vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user | The credentials tool, redesigned for its actors |
| anfs-qnx7 | trumpet | vsm openbao plugin (a vault is a KV v2 mount) | vsm's OpenBao backend |
| anfs-wlms | azure | vsm secret, and secrets/03's follow-ups | vsm's secret command |
| anfs-zp6a | juice | vsm secret trace | Checking which value a wrapped command really gets |
| anfs-3ycw0 | hunter | vsm setup fails on the Bitwarden backend after the renames | The credentials tool broken on one backend |
| anfs-qxvzc | sorrel | vsm: after writing the providers file, fnox's imports list is stale until a new shell | The credentials tool's providers stale |
| anfs-xx79 | stapler | Upstream (fnox): the Bitwarden session in bw's argv | A session key visible in `ps` |
| anfs-zq6a | gong | vsm/05's leftovers (Bitwarden) | How the Bitwarden client secret reaches onboarding |
| anfs-uue6h | orbit | Web Push keys on this computer: the VAPID pair in the secrets manager and ANFS_SECRETS_CMD | Push keys kept in the secrets manager |
| anfs-z9ih | doodle | anfs rpc runs a declared tool through fnox exec (its meta.fnox.wrap) | Secrets given to a tool run over RPC |
| anfs-uhva | oven | space setup: what partitia needs (fnox 1Password provider per space, non-interactive, shell… | A secrets provider per space, non-interactive |
| anfs-f1fr3 | sushi | pim: encrypted remote state, a key per organisation (before the first real saved plan) | Infrastructure state encrypted, per organisation |
| anfs-2a522 | rhythm | pim: each organisation's tofu runs isolated (a container or user per organisation) | One user reads every organisation's state today |
| anfs-hhfll | crescent | pim: approvals bound to the plan's hash, with expiry; destroy and replace always the person's | An approval that cannot be reused for another plan |
| anfs-il4q | honey | ctm rpc: the tenant socket, verb list, tenant/actor checks, audit events | Tenant and actor checks on ctm's API |
| anfs-1wpy | stockade | ctm console later: ctm verifies the forwarded token, other sites over ssh, own VM | The console's forwarded token verified |
| anfs-g0fl | rumba | Identity provider evaluation and the console's auth (OIDC login, sessions, tenants, audit) | Login, sessions and audit for the console |
| anfs-btd9k | tin | Deferred: organisations as tenants in the ui: sign-in through each organisation's authentik | Sign-in per organisation |
| anfs-9ttmb | autumn | Deferred: Traefik as the front door (own domain, wildcard TLS, authentik forwardAuth) | TLS and forwardAuth in front of the ui |
| anfs-wqx0l | jukebox | Terraform/OpenTofu well-architected auditor: scanners, a pillar review, mapped controls (eval) | Security scanners and controls for infrastructure code |

## 2. `opening-night` (64)

What a stranger meets: the install and its trust, onboarding, the consumers' docs, the publisher
split, a clean public surface. Items tagged `fleet` are left out unless a stranger's single
machine needs them (bellows is the person's own tag).

| Id | Alias | Title | Why |
|---|---|---|---|
| anfs-30gku | bellows | Security: a fleet's nodes in the owner's .anfs, the case against reviewed | Tagged already: the person's, before the public uses it |
| anfs-xd0jk | talc | Publishers apart from operation: .anfs private, published package repos public, subscribed alone | The publisher split: what the public may subscribe to |
| anfs-kb17o | summit | A space works only in repositories its organisation owns; cim moves to an rws repository | Strangers' organisations kept to their own repositories |
| anfs-7qwxj | eclipse | Security documents: the tiers, grants and trust, a consumers' page and a developers' standard | A stranger reads what an agent may do alone |
| anfs-gdrxe | bowling | Review the four open security designs with eclipse, at the keyboard | The designs settled before the public runs them |
| anfs-ca45b | sand | Security architecture: a small trusted core (ring 0) and userland, enforced by process boundaries | "Critical once third parties we do not know use anfs" |
| anfs-3djxi | crown | Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls | Strangers install what we sign, not whatever main says |
| anfs-bjxsp | starling | Automation never acts as the person: an app per organisation, trusted publishing, break-glass | Releases published by automation, not the person's account |
| anfs-bj4pp | cork | Evaluate: goreleaser, a Homebrew tap, signing and provenance vs vrm and install.sh (incorporate) | The public install path, its signing and provenance |
| anfs-eg9ko | valve | Pin and upgrade: channels, the machine's pins, anfs upgrade, and the ui's automatic-upgrade switch | A stranger's machine stays on a release |
| anfs-tb0df | taco | Deferred: from the addressing review: trust, organisations off GitHub, cross-org delegation, knobs | Adding an organisation runs its scripts: said and guarded |
| anfs-i7wc | tuna | The sandbox is the boundary: boxed dispatched runs for every harness | Unattended runs boxed on strangers' machines |
| anfs-zu0n9 | terrier | Policy enforced in each harness: anfsd applies the merged policy per harness | The policy enforced, not only declared |
| anfs-30w1u | shelf | anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says | Approvals cannot be loosened by a child space |
| anfs-97sld | tortoise | Runs through herdr can reach herdr-core's socket: no HC_* in a run, the socket among its secrets | A known sandbox escape closed |
| anfs-ne9ln | cobalt | A help sweep ran a bare agm resume: a command that changes the machine ran without asking | Help never changes a stranger's machine |
| anfs-djhbn | spindle | anfs.log's start line records a secret given as an option | Onboarding's secrets kept out of the log |
| anfs-sakp8 | crow | Containers on a Mac can forge tailnet identity headers via host.containers.internal | Any container a stranger runs could impersonate them |
| anfs-z9lwe | parlor | postgres, valkey and glitchtip publish on 0.0.0.0 by default: on a Mac that is the LAN | Loopback by default on a stranger's Mac |
| anfs-3u87v | guppy | ui auth (Tailscale identity, passkeys later) and a browser CLI for agents (chrome-devtools-axi) | The ui needs a login before the public runs it |
| anfs-4ojg | ladder | anfs-ui: who may write from the tailnet (phone read-only?) | The phone's writes decided |
| anfs-qu9s8 | onyx | tsm in core: the tailnet's serves from the CLI and a ui plugin, a secure configuration checked | A secure tailnet configuration checked, not assumed |
| anfs-dwzba | bittern | A write through RPC says who: the ui's viewer in each call, and in approval.given's actor | Writes attributed; tokens rotated |
| anfs-ftkl4 | sardine | vsm redesigned for three actors: a fleet owner, an individual with a laptop and a phone, an end user | The end user's credentials layer |
| anfs-bk802 | herring | psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin | Strangers install third-party skills with their audits shown |
| anfs-ernu | vector | get.anfs.io live: the installer Worker deployed, a released version by default | The install line strangers paste |
| anfs-yctw | aspen | Bootstrap Cloudflare for anfs.io: account, R2 state, token, DNS under tofu | What get.anfs.io and the site stand on |
| anfs-mu2l | rhubarb | Host anfs.io: the Astro site on Cloudflare, deployed on merge | The public site hosted |
| anfs-j9ru | twilight | anfs.io content: what anfs is today, and how to install it | The site tells today's anfs, not the early story |
| anfs-c5s5e | atom | Epic: anfs and anfs-ui from the tap, ppm restructured, a stable SDK, then the Partitia engine | Install from the tap: the milestone |
| anfs-k61py | horn | Three formulas: core (libraries, ppm, stm), anfs and fleet, each with an extensions repo | The tap's formulas (in part replaced by rooster) |
| anfs-2onie | sandbar | anfs-core formula rewrites lib/anfs/VERSION that the 0.52.0 tarball carries: installs fail | A brew install fails today |
| anfs-59reh | wren | Fresh install on BP1: setup says anfs-agents is not brewed, tag read as a commit, ppm check named | A fresh install's first-run errors |
| anfs-v8s0y | tempo | A tool under macOS's bash 3.2 says the anfs library is missing | Every stock Mac has bash 3.2: a misleading first error |
| anfs-51cm0 | frigate | anfs/tmux fails to install where the package root is not the home: tpm finds no tmux.conf | Installs fail on a layout other than ours |
| anfs-j7g6q | dusk | Preflight: what a machine already has, for developers, novices and the installer | install.sh looks before it writes on a stranger's machine |
| anfs-pkhqf | bottle | Evaluate: what anfs's install assumes, and how careful installers check first (preflight) | What the install assumes, checked |
| anfs-46eb9 | tractor | XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work | Nothing written outside XDG in a stranger's home |
| anfs-ignk0 | siskin | sweep.sh: after an implode, a standalone report of anything anfs left, and --clean to move it aside | Uninstall leaves nothing, and says so |
| anfs-ur4x | garland | anfs onboard's apply walk, for a newcomer | Onboarding's apply step for a newcomer |
| anfs-jba9g | narwhal | Guided user onboarding: a first conversation that sets up a non-technical user's work | The first conversation for a non-technical user |
| anfs-5993 | ember | Onboarding as a wizard in the ui: anfs onboard's steps as forms | Onboarding without a terminal |
| anfs-6uzof | rowan | core/docs: consumers' docs in core, always current; architecture, concepts, guides, reference | The consumers' docs |
| anfs-6j6jt | grapevine | core/docs: a skill for consumer docs, then an audit that documents organisations, spaces, policy | Docs for organisations, spaces and policy |
| anfs-9s6kb | bison | Eval: Starlight (Astro) for core/docs, published at docs.anfs.io and served in the ui under /help | The docs published where strangers find them |
| anfs-sxirx | locust | End users' repositories and releases: keeping their sources and stores up when a format changes | Strangers' own repositories survive a format change |
| anfs-mku3m | gold | Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door | The public names settled before they are public |
| anfs-lje1i | chisel | Releases of anfs: a manifest, edge and stable, the release manager's cycle with auditors | Edge and stable: what the public installs |
| anfs-s1gc3 | lime | vrm: releases as source resources, a reconciled freeze in stages, plugins for the steps after it | The release tool that cuts opening night |
| anfs-s0vys | zephyr | Named releases: work staged toward a release by name, beside epics | Opening night is the first named release |
| anfs-ov2uo | dingo | Release gate: unbacked claims, and the leftovers of chorus | Internal leftovers and unbacked claims out of the public release |
| anfs-6g8un | footpath | Layering debts: where core names stack or a harness, each with the core contract and stack adapter | Core naming our own packages and harnesses |
| anfs-7vre | fudge | anfsd's unavailable reason for job: still names anfs-dev/dev | An internal-only package named in shipped code |
| anfs-k0ski | buffet | Framework and content: generic packages set up drop-in folders, opinions move to an example source | The person's opinions out of the generic packages |
| anfs-fblv4 | postcard | ovm moves to rjayroach's source; a person's links into a space become wsm's, outside space.yml | A personal tool out of the published extensions |
| anfs-5hi9 | comet | Review pjm: what it is, where it lives (rjayroach's source), keep, move or remove | A personal tool reviewed before it is published |
| anfs-1ez1 | candle | `anfs-admin` (`anfs-io/admin-anfs`, private) | anfs.io's own infrastructure apart from the toolkit |
| anfs-pydub | rooftop | One organisation, one repo: anfs-dev and anfs-admin merge into anfs-io/.anfs | What of anfs-io is private, settled with talc |
| anfs-x11ls | clover | Audit anfs's top-level commands: whole-of-anfs stays, the rest moves to its kind's tool | The public command surface trimmed |
| anfs-glhg | whirlwind | Telemetry: knowing how anfs is used once it's released, with an opt-out | The install line's telemetry note needs it; opt-out |
| anfs-bu4y | knapsack | Install the GitHub issue forms (dsm format github) into the governed repos | Strangers file issues on the public repos |
| anfs-530r | baker | anfs report files to GitHub with the bug form's headings | A stranger's anfs report lands as a usable issue |
| anfs-g491y | vetch | Deferred: tool language per tool (bash, Ruby, Rust) for an open-source release | Deferred by the person to the open-source release |
| anfs-vlxf0 | locket | Evaluate: what anfs is before it is packaged: the product, machine management, and content | What is packaged for the public |

The two tables share 25 items: `security` and `opening-night` both (the first 25 of table 2).

## 3. What has no item yet

Proposed titles, one item each, all `opening-night`.

1. Secrets out of transcripts: harnesses' transcripts, the event log and reports never hold a secret, checked and redacted
2. Public repos scanned before opening night: history for secrets and personal data, internal hosts and names
3. Licences: anfs's licence chosen, a LICENSE in every public repo, third parties' notices
4. SECURITY.md: how a stranger reports a vulnerability, the versions supported, our answer time
5. The public tap: formulas install from released, signed tarballs only, no private source named
6. Internal-only paths out of what ships: the person's names, hosts, tailnet and anfs-dev, a release-gate check
7. Third-party software anfs installs pinned and checked: curl scripts, npx skills, mise tools, images
8. Contributing to anfs: CONTRIBUTING, a code of conduct, how a pull request from a stranger is reviewed
9. Opening night, the epic: its gate, its checklist and the items it holds (zephyr's first named release)
10. Default exposure on a stranger's machine: every service on loopback until asked, a check in anfs validate

Items 1, 2, 4, 5, 6, 7 and 10 are `security` as well as `opening-night`; parlor, onyx and crow are
cases of 10, and dingo and fudge of 6.
