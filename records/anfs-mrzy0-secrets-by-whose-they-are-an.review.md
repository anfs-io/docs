---
type: document
kind: review
created_at: "2026-12-30T06:02:16+08:00"
description: "Whose a secret is decides where it lives: an organisation's in SOPS/age in its operations repository (OpenBao where tools write or mint, minted credentials where offered), the person's in vsm's backends; tools name <org>/<name>"
generated: {by: claude, at: "2026-12-30T06:02:16+08:00"}
---

# Review: secrets by whose they are, and a store each organisation owns

For [anfs-mrzy0](anfs-mrzy0-secrets-by-whose-they-are-an.md) (parade).

The person (2026-12-30): vsm and its 1Password and Bitwarden plugins come down to the person's own
credentials; with fleet and organisations, an organisation's secrets need another strategy. Read
only: no code changed. No value was read: files that hold or may hold one are named only
(rjayroach's `packages/fnox/home/.config/fnox/secrets.toml` and `packages/tsm/.../fnox.toml`,
every `*.env`, OpenBao's `state/`, cim's `secrets/`). Read on 2026-12-30 against kernel and
extensions as linked on this Mac, anfs/technical's `infra`, and this store.

## 1. What exists today, by whose secrets they are

Four holders appear in what anfs has: the person, an organisation, a host (a fleet node, or a host
before fleet), and an agent. Today only the person's have a home that was designed; the others sit
in the person's 1Password account, in a tool's state on one host, or nowhere.

### 1.1 The person's own (rjayroach)

| Secret | Stored | How a tool gets it |
|---|---|---|
| Logins and passwords | 1Password account `personal` (vsm's `accounts.yml`: the default, `remote: true`) and Bitwarden account `bitwar` | the person, in the apps |
| Tool API keys (Anthropic, NVIDIA, OpenAI), `GH__GH_TOKEN` | items in the vaults `rjayroach-dev`, `rjayroach-ops` (1Password) and `rjayroach-dev` (Bitwarden), declared in `vaults.yml`; references in `~/.config/fnox/secrets.toml`, a link into rjayroach's `.anfs` `packages/fnox` | fnox's wrapper per command (`meta.fnox.wrap`, `$XDG_STATE_HOME/fnox/wraps`), provider per account from vsm (`imports.d/vsm.toml`), Touch ID once, fnox's cache 8h (`ANFS_VSM_CACHE_TTL`) |
| ssh key (git push, every ssh) | 1Password's ssh agent (`~/.ssh/config.d/99-op.conf`) | ssh, through 1Password's approval |
| GitHub account | the person's one account, owner of every organisation (starling, anfs-bjxsp) | gh and git |
| Service-account token items | the Private vault (1Password README, "Vault layout") | the person reads them; opm forwards one |
| The Bitwarden session | the login keychain, entry `anfs-bitwarden` / `BW_SESSION` | fnox's keychain provider, vsm's plugin |
| Harness logins (Claude Code's subscription) | the harness's own place (the keychain) | the harness |

This is what vsm is built for (its unit's objective: "the person's secrets"), and it works: one
values file of references, a provider per account, a plugin per backend, nothing secret in argv.

### 1.2 An organisation's

| Organisation | Secret | Stored | How a tool gets it |
|---|---|---|---|
| anfs | Cloudflare API token, R2 access key id and secret (aspen) | item `cloudflare-anfs-io` in a vault `shared`, in a 1Password account the reference does not name | pim's target (`infra/targets/cloudflare/target.yml`: `op://shared/cloudflare-anfs-io/credential`) through `ANFS_PIM_RESOLVER`, empty today, so no plan gets past validated (cheese, anfs-w1k16); wrangler through `infra/cloudflare/fnox.toml`'s `[providers.onepass]`, no `account` |
| roteoh | Google Workspace admin (GAM: `oauth2.txt`, `oauth2service.json`, `client_secrets.json`) | the gam package's wrapper reads three 1Password references from `GAM7_OP_*`; its README's example puts them in `Private` | copied into temp files per call |
| the person's tailnet (every organisation's hosts on it, a tag each: tango, anfs-ceeb) | the Tailscale OAuth client (joins); jar's API client (policy, DNS, devices) | tsm: `ANFS_TSM_SECRETS_CMD` (`get NAME`, `exec --`), a `fnox.toml` beside rjayroach's tailnet config; jar's target: `TAILSCALE_OAUTH_CLIENT_ID` and `_SECRET` by reference | tsm re-execs under the secrets command; pim's resolver |
| rws | cim's Proxmox API token, the NAS's API key, Grafana's admin password and token | made by cim on the site host: `~/.local/state/anfs/tools/cim/sites/<site>/secrets/` (0600) | `ANFS_CIM_PROXMOX_API_TOKEN` from the environment first (fnox, planned), else the file |
| rws | OpenBao on node2 (dnae, done): KV `machine`, transit, AppRole roles `cim` and `ctm`, audit on | Raft on node2; its seal key, root token and snapshot token in `state/` beside the data; the seal key not yet off the host (alley, anfs-j9te) | `bao` with AppRole (syrup, anfs-0pj3, not built) |
| a space (lgat's, by opm) | a 1Password service account per space, reading its vault and `shared` | the account in the person's 1Password; its token item in Private | forwarded over ssh, one token a connection (ADR op-001), declared per directory |
| every organisation | its GitHub automation, CI, registry publishing | none yet: starling's app per organisation and trusted publishing are decided, not made; BP1 pulls rws's private repository through the person's forwarded agent (yoga, anfs-0mi2s) | the person's key |
| any | a pcm service's own (postgres roles, cloudflared's tunnel token, glitchtip's) | `state.env` per host (generated), `local.env` (the host's overrides); `.env.schema` marks them `@sensitive` | varlock, wrapped in `fnox exec` when a `fnox.toml` is there |

### 1.3 A host's

| Secret | Stored | |
|---|---|---|
| its bus key (a NATS user nkey) | `~/.local/state/anfs/tools/dvm/bus.nk`, 0600; the public half in dvm's record | made once, its own: the right shape |
| the toolkit API's tokens, anfsd's hooks token | `~/.local/state/anfs/tools/anfsd/` | made once, never rotated (bittern, anfs-dwzba) |
| ssh host key, tailnet node key | sshd's, tailscaled's | the host's own |
| its bootstrap credential | nowhere: decided as a concept (badger, 2026-12-23: one per node, for its secrets tool; with 1Password a service account's token); `node.yml`'s `secrets:` is later | |
| a credential to pull a private repository | none (yoga): two private repositories a node under oboe | |

### 1.4 An agent's

An agent has no secrets of its own. agm's sandbox redirects anfs's XDG homes only: HOME, the
keychain, 1Password's agent and the tailnet stay live, so an agent session reaches every secret
the person's session reaches (the fnox wraps, gh, ssh as the person: sailor, anfs-qopfp). Decided
or planned: one agents' key pair by hand (sailor), credentials by proxy for VMs (crocus,
anfs-c3tc), no secret in transcripts or the event log (arrow, anfs-c1lgf).

### 1.5 How a tool reaches a secret: six ways

fnox's wrapper (`meta.fnox.wrap`); a project's `fnox.toml` (`fnox exec`); pim's resolver (`<cmd>
<reference>` prints the value); tsm's and core's secrets command (`ANFS_TSM_SECRETS_CMD`,
`ANFS_SECRETS_CMD`: `get NAME`, `exec --`); cim's environment-else-file; pcm's varlock with
`fnox exec`. silver (anfs-t11yo) counted three shapes of one contract; sardine (anfs-ftkl4) keeps its
Q14 (one command, `get NAME` and `exec -- CMD`, exit codes for not found and locked) and Q16 (a
discovered adapter, `ANFS_SECRETS_CMD` the host's override) in view.

## 2. The gaps

1. **An organisation's secrets sit in the person's account.** anfs's Cloudflare token, roteoh's
   GAM credentials (by the package's example), the tailnet's clients, every space's service
   account, and OpenBao's seal key once copied (alley's plan: the person's Private vault). The
   organisation does not hold them: if the person's account is locked, lost or left, every
   organisation loses them at once; nothing says which organisation a value belongs to.
2. **A reference that names no account.** `op://shared/...` with `[providers.onepass]` and no
   `account` resolves in whichever 1Password account signed in last: against vsm's decision 4 and
   the 1password package's invariant 4. Which account holds `shared` is written nowhere.
3. **A second admin.** hinge (anfs-zzmqe) and singer (anfs-ox8dn) bring a second person; the only
   way to give them an organisation's secrets is to share the person's vault, and the only revoke is
   rotating everything they could read.
4. **A new fleet node.** It gets its first secret by hand: the person's forwarded agent (BP1), a
   forwarded service-account token (op-001), or a token pasted onto disk. Nothing records which
   node holds which credential, or revokes one node alone.
5. **A node at boot without a person.** A headless node has no 1Password app and no Touch ID: a
   service-account token on disk or nothing. OpenBao's static seal boots unattended, with the key
   beside the data. The updater cannot pull a private repository (yoga). Only the bus key works.
6. **Rotation.** None is planned in a tool. Cloudflare's README says "create, replace the field,
   delete the old"; the toolkit API's tokens never rotate; nothing knows a secret's age, its
   expiry (a Tailscale auth key's 90 days) or what to rotate when a person or a node leaves.
7. **Audit.** Reads are audited only by 1Password (the person's account's log, not the
   organisation's) and by OpenBao (its own); nothing lists an organisation's secrets, who may read
   each, or which tool on which node reads it. `vsm item ls` covers the person's declared vaults.
8. **Agents act as the person.** Under the sandbox an agent holds the person's secrets; starling's
   rule (automation never acts as the person) has no secrets side yet.
9. **Six ways to reach a secret** (1.5), and tools that name a manager's syntax in their own
   records (`op://` in a pim target), so moving a secret between stores means editing every tool's
   record.

## 3. Options for an organisation's secrets

| | What it is | For | Against | What anfs has |
|---|---|---|---|---|
| **a. A hosted manager the organisation owns** | a 1Password Teams/Business account or a Bitwarden organisation per organisation, vaults (collections) per purpose, service accounts for nodes | people invite and revoke; a web and phone app; an audit log on business plans; the least to build | a seat cost per organisation and person; an outside service holds every value; a node still needs a token on disk; service-account rate limits; no transit or minting; Roteoh consulting for several organisations means an account each | everything: vsm's accounts (several, each a provider), the 1Password and Bitwarden plugins (Bitwarden's collection is vsm's vault already), op-001's forwarding, opm's service accounts |
| **b. OpenBao on the fleet** | a fleet service of the organisation: KV, transit, AppRole, OIDC for people | owned; unattended (AppRole); every read audited; transit for tofu state (pastry, sushi); tools write and mint (ctm's tenant tokens) | a service to run, back up and unseal; the seal key needs another home (break-glass); one node is one point of failure; an organisation with no fleet node (anfs today) has nowhere to run it | the `openbao` container, cim's `pcm-openbao` kind, node2 running; syrup (fnox's provider), trumpet (vsm's plugin, anfs-qnx7), alley, pastry: drafted |
| **c. SOPS with age in the operations space's repository** | values encrypted in git, a file per scope, recipients per file: the fleet nodes that need it and the organisation's operators (`.sops.yaml` rules by path) | no server; a node decrypts at boot with its own key, no network, no person; changes reviewed in the diff; fits oboe (instances in the space's repository) and badger (references only beside the fleet); a second admin is one recipient added | no audit of reads (git is the audit of writes); removing a recipient means re-encrypting and rotating, history keeps old ciphertext; a tool writing secrets at run time (ctm, by the hundred) fits badly; every operator's key reads what it is a recipient of; the repository stays private (talc, anfs-xd0jk; rooster's public check), as ciphertext made public can be kept and broken later | fnox's `age` provider (avta's research: encrypted values in a fnox toml); avta already lifted SOPS/age "for bootstrap and break-glass"; whether fnox reads a SOPS file: unchecked |
| **d. Minted, scoped credentials** | one root credential, held in a, b or c, mints short-lived narrow ones: a Tailscale OAuth client's tagged auth keys, a GitHub App's installation tokens (an hour), trusted publishing (OIDC, none held), OpenBao's dynamic secrets | little to rotate or leak; each node and job gets only its scope | not every provider can (a Cloudflare API token is static; Google's service-account key has domain-wide delegation); the root still needs a, b or c | tsm takes an OAuth client; starling decided the apps and trusted publishing; jar's target takes an OAuth client |
| **e. Today's: the person's 1Password, service accounts per space** | as 1.2 | works now | every gap in 2 | opm, op-001 |

They combine: c is the only option that works at a node's first boot without a person or a
network, b the only one that audits reads and lets tools write and mint, d the one that shrinks what
there is to keep, a the one with a person-facing app. The recommendation (Q2) is c for every
organisation, b where an organisation runs tools that write or mint secrets (rws), d wherever a
provider offers it, and a not adopted.

## 4. Where vsm, fnox and the backends land, and what a reference looks like

- **vsm stays the person's tool** for the person's scope, with the 1Password and Bitwarden plugins
  beside it: the person's accounts, vaults, items and values file, as built. Its `kind: space`
  vaults, opm's scope lifecycle (a service account per space) and op-001's token forwarding go: a
  space's secrets are its organisation's (Q6). Its `accounts.yml` and `vaults.yml` are the
  person's, never an operations repository's (hemlock, anfs-y6ptp, settles where in the person's
  sources).
- **The organisation's secrets are a record of its operations space's repository**, beside
  `fleet/` and `deployments/` (the repository whose `holds:` names `secrets`: wombat, anfs-imyze;
  an organisation's own repository, summit, anfs-kb17o): a map of names, each with its store and reference, its readers
  (fleet nodes, people) and its rotation, and the SOPS files themselves. Who manages them is Q5:
  vsm with an organisation scope (sardine's fleet owner), reusing its plugin contract, with an
  `age`/SOPS backend and trumpet's OpenBao one.
- **fnox stays each host's resolver**, the adapter of core's one secrets contract (sardine Q14,
  Q16): the person's values file and the organisation's rendered map both become fnox
  configuration on the host (a generated import, as `vsm.toml` is).
- **1Password and Bitwarden stay plumbing for the person's manager.** Neither holds an
  organisation's secret, a node's bootstrap credential or OpenBao's seal key.

**A reference that keeps tools manager-agnostic.** A tool's record names a secret by the
organisation and a name, never a manager's syntax:

```yaml
# a pim target (today: CLOUDFLARE_API_TOKEN: "op://shared/cloudflare-anfs-io/credential")
credentials:
  CLOUDFLARE_API_TOKEN: anfs/cloudflare-api-token
```

The organisation's map, in its operations space's repository, says where the name is kept:

```yaml
# secrets/secrets.yml (a sketch: the shape is Q4's)
cloudflare-api-token:
  store: sops                         # sops | openbao | minted
  ref: secrets/cloudflare.sops.yaml#api_token
  readers: {nodes: [mbp2], people: [rjayroach]}
  rotate: 180d                        # a period, or: on a reader leaving; minted: none
tailnet-oauth-client:
  store: sops
  ref: secrets/tailnet.sops.yaml#client_secret
  readers: {nodes: [mbp2, bp1, node3, node2]}
  mints: tailnet auth keys, tagged per node
```

A host resolves `anfs/cloudflare-api-token` through core's contract (`get NAME`, `exec -- CMD`),
whose adapter (fnox) reads the map and the store; a value moved from SOPS to OpenBao changes one
line of the map, no tool's record. The person's own secrets keep their plain names
(`ANTHROPIC_API_KEY`, `PI__ANTHROPIC_API_KEY`) in the person's values file: an unqualified name is
the person's, an organisation-qualified one the organisation's.

## 5. Questions for the person

The frontier first. Q1 decides what the rest build on.

1. **The rule: whose a secret is decides where it lives.** Four holders: the person, an
   organisation, a host (its own identity: its bus key, its bootstrap key), and no secret of an
   agent's own: an agent uses its organisation's automation identity (starling's app, sailor's
   key), never the person's. An organisation's secret is never in a person's vault, and a person's
   never in an organisation's store. Rec: yes.
2. **The organisation's store.** a) a hosted manager account per organisation; b) OpenBao on each
   organisation's fleet; c) SOPS with age in its operations space's repository; d) layered: c for
   every organisation (the default, the boot and break-glass layer), b where an organisation runs
   tools that write or mint secrets (rws: cim, ctm, already its store), minted credentials wherever a
   provider offers them. Rec: d. Reverses: alley's (anfs-j9te) "the key from 1Password" and avta's
   "keep 1Password as the seal key's home": the seal key's copy goes into rws's SOPS file, to its
   operators.
3. **A fleet node's bootstrap credential is its own age key.** Made at `fleet join` (0600 in the
   node's state, never leaving it; a TPM later where there is one), its public half in `node.yml`'s
   `identities:`, a recipient of the files it needs; with OpenBao, its AppRole secret id is in its
   SOPS file. A node is revoked by removing its recipient and rotating what it read. Rec: yes (it
   makes badger's 2026-12-23 decision concrete; "with 1Password a service account's token" goes).
4. **Tools name an organisation's secret, never a reference.** `<org>/<name>` in a tool's record
   (pim's targets, fnox.toml's in an operations or infra repository), resolved through the
   organisation's map (`secrets/secrets.yml` in the operations space's repository: store,
   reference, readers, rotation). The person's own keep plain names. Rec: yes.
5. **Who manages an organisation's secrets.** a) vsm with an organisation scope (sardine's fleet
   owner): its plugin contract, plan and never-a-value rules, an `age`/SOPS backend and trumpet's
   OpenBao; b) a new noun of fleet's (`fleet secret`); c) a tool of its own. Rec: a: one tool, two
   scopes, the files kept apart by whose they are; the 1Password and Bitwarden plugins serve the
   person's scope only.
6. **Retire the space scope.** opm, vsm's `kind: space` vaults, op-001's token forwarding and oven's
   per-space service account (anfs-uhva) go once nodes have their own key: a space's secrets are its
   organisation's. Rec: yes. Reverses: ADR op-001 (superseded by a new ADR), vsm's decision 2's
   "spaces later".
7. **The first move.** anfs's Cloudflare token and R2 keys, the tailnet's clients, roteoh's GAM
   credentials (when GAM is set up for roteoh) and OpenBao's seal key copy go to their
   organisations' stores, each rotated as it leaves the person's account; until then, infra's
   `fnox.toml` names its account (vsm's decision 4). The moves and rotations are the person's (tier
   3, each its own go). Rec: yes, after Q2 to Q5 are built.
8. **Rotation and audit are recorded, not remembered.** Each secret in the map has `rotate:` (a
   period, or a trigger: a reader leaving, a node retired) and validate warns when one is due;
   reads are audited where the store can (OpenBao), writes by git; the toolkit API's tokens gain a
   rotation (bittern). Rec: yes.
9. **Agents.** Unattended runs read only their organisation's secrets, through the run's profile
   (monkey, anfs-qddyy), never the person's values file; a session the person runs keeps the
   person's. Rec: yes.
10. **sardine (anfs-ftkl4).** This review is its review step: sardine keeps the build (vsm for its
    three actors, the contract of its Q14 and Q16), blocked by this item. Rec: yes.
11. **The words, after Q1 to Q5** (domain-modeling, one question each then): *organisation secret*
    and *secrets map* proposed for the developers' glossary; vsm's "backend" and its "account" said
    as *secrets manager* (1Password, Bitwarden, OpenBao, SOPS) and *manager account*, since the
    glossary avoids backend (gateway's) and its *account* is a NATS account. Rec: yes.

## Related

sardine (anfs-ftkl4), hemlock (anfs-y6ptp), badger (anfs-gu7u9), bellows (anfs-30gku), oboe
(anfs-mh1cm), wombat (anfs-imyze), talc (anfs-xd0jk), summit (anfs-kb17o), cheese (anfs-w1k16),
silver (anfs-t11yo), starling (anfs-bjxsp), yoga (anfs-0mi2s), sailor (anfs-qopfp), crocus
(anfs-c3tc), arrow (anfs-c1lgf), bittern (anfs-dwzba), tango (anfs-ceeb), jar (anfs-boxs0), avta
(anfs-avta) and its slices syrup, pastry, alley, trumpet; sushi (anfs-f1fr3); oven (anfs-uhva);
hinge (anfs-zzmqe), singer (anfs-ox8dn); monkey (anfs-qddyy); `records/ip0qz2bvxy-push-credentials.md`; ADR
`records/fnes4st9ev-op-001-remote-credential-forwarding.md`; `records/9s74kxc69o-secrets.md`, `records/dzgujhsh3o-vsm.md`.
