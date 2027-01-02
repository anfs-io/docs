---
type: item
id: anfs-xd0jk
title: "Publishers apart from operation: .anfs private, published package repos public, subscribed alone"
kind: plan
state: draft
unit_id: shqle1y94k
tags: [security, opening-night]
name: talc
created_at: "2026-12-30T03:35:24+08:00"
generated: {by: claude, at: "2026-12-30T03:35:25+08:00"}
---

# Publishers apart from operation: .anfs private, published package repos public, subscribed alone

**Decided:** (the person, 2026-12-30, "yes to all") Q3-Q13 as recommended. Also from the person: Roteoh is now the GitHub organisation `roteoh` (its repositories moved from maxcole, origins, spaces and machine.yml updated by the person), so Roteoh's repository is `roteoh/anfs-extensions`; the person created `cnfs-io/anfs-extensions`: cnfs's packages, containers and skills that can be public move there, and the cnfs CLI tool leaves its Rails package for a package of its own, `cnfs/cli` (cnfs's work, its coordinator's).

**Decided:** (the person, 2026-12-30) the word: keep what we have, no new term: `<owner>/anfs-extensions` is the fixed name of an organisation's public source (kernel glossary 0c08584c); a rename may come with use. The person created `anfs-extensions` (public, empty) for rws-io, roteoh, rjayroach, cnfs-io and lgat-io; anfs-io/stack is not renamed yet.

## Goal

An organisation's `.anfs` does two jobs today, in one `organization.yml`: its operation (its spaces and their repositories, policies, soon its fleet: private by nature) and its catalogue as a publisher (the package repositories it publishes: `kernel`, `extensions`; rws's cim if published: public, for anyone to install). Because both are in one file, a stranger can only install from a publisher by reading its `.anfs`, so every `.anfs` must be public.

**Decided:** (the person, 2026-12-30) the publisher is separate from the private repositories: an organisation's `.anfs` holds its own repositories (its spaces and theirs, its policies) and may be private (where a fleet's nodes are stored is badger's Q1, not decided here); a published package repository is public and stands alone, its packages named after their publisher (`rws/cim`), never needing the publisher's `.anfs`.

**Decided:** (the person, 2026-12-30, "tackle that ASAP") each organisation publishes what is its own from a public package repository of its own, apart from its `.anfs`: Roteoh owns gam and whatever comes for Google Workspace; rws owns cim and ctm (it holds their items already, so the code follows); rjayroach owns the end-user packages (nvim and the like); anfs keeps the system (`kernel`) and the stack (`extensions`), public too and special (the tool's layer brings them to every machine). anfs/technical then works only on what is anfs's.

**Decided:** (the person, 2026-12-30) the name is a standard: every organisation's public package repository is `<its GitHub owner>/anfs-extensions`, no dot prefix (the private one stays `.anfs`), so a publisher is onboarded almost automatically from its owner alone (as Homebrew's `homebrew-<tap>`). Q1's naming part is this; its updates and trust (signing, pinning) stay open.

## What is true now

- `kernel/docs/concepts/sources-and-the-catalog.md`: three layers, merged: the tool's (`machine.yml` inside the installed anfs: the organisation `anfs`, sources `kernel`, `extensions`), an organisation's (`organization.yml` at the top of its `.anfs`, linked as `~/.config/anfs/organizations/<org>.yml`: its sources, complete), this machine's (`~/.config/anfs/machine.yml`: its organisations, sources only it has, overrides).
- anfs's own public sources already come from the tool's layer, not from `anfs-io/.anfs`: that repository could go private without breaking an install (to check).
- A package's address names its organisation (`anfs/pcm`); an address never names a source.

## Open (for the person)

1. **The distribution method**: how a machine subscribes to a published repository without its publisher's `.anfs` (a tap-like `anfs source add <publisher>/<label> --origin <repo>`; a publisher's public catalogue file in the package repository itself; a registry or index of publishers; something else), and how its updates and trust (signing, pinning) work.
2. **Where it is configured**: this machine's layer (`machine.yml`), the fleet's node entry (badger), an organisation's operation (`.anfs`: "our machines subscribe to these"), or the tool's layer for anfs's own.

## Bears on

- kb17o (anfs-kb17o): cim moves to an rws repository: under this rule a public package repository of rws's, subscribed to by anyone as `rws/cim`.
- badger (anfs-gu7u9) Q1, where a fleet's nodes are stored: with `.anfs` private, option (a) (the owner's `.anfs`) loses its main objection (public infrastructure facts); a node hosting several organisations still argues for (b).
- rooster (anfs-e1qgw): "`fleet join` warns before writing into a public repo".
- Every organisation's `.anfs` going private: anfs-io, rws-io, cnfs-io, lgat-io, roteoh, rjayroach (each the owner's step, on GitHub).

## Plan

The split of anfs's extensions (anfs-io/stack) by owner (the person, 2026-12-30, "go"): each organisation's packages move to its own public `<GitHub owner>/anfs-extensions`, cloned as `<org>/extensions`; anfs keeps the kernel (anfs-io/system) and its stack (anfs-io/stack, renamed anfs-io/anfs-extensions). Read at extensions 2bd3a3f, kernel and the other sources as installed today. An address names its organisation, never its source: a move between two of one organisation's sources keeps it (rjayroach's `.anfs` to its anfs-extensions); a move to another organisation changes it (`anfs/cloud-infrastructure-manager` to `rws/cloud-infrastructure-manager`), with no alias.

### The rule used to place a package

- **anfs's stack**: what anfs's own tools or a kernel package depend on or call (kernel stacks, `setup.d`, an adapter in `lib/<tool>.d/` a kernel tool calls, anfs's own tests and images), and what such a package depends on.
- **Its author's**: a person's own environment; an organisation's own product.
- **The dependency rule** (sources-and-the-catalog, "Finding a name"): a dependency resolves in its dependent's organisation or one of lower priority, the tool's own (anfs) last. So nothing anfs keeps may depend on a moved package, and another organisation's stack may name a package of rjayroach's only where rjayroach is below it in priority (on this Mac rjayroach is 1, lgat 2, cnfs 3, rws 4). That is what keeps the frameworks in anfs (Q3).
- **The layer** each package already declares (`meta.layer`, checked by `ppm validate`) matches the rule: `common`, `agents`, `agents-extensions`, `fleet-extensions` are anfs's; `person` is its author's. Every package placed below follows it but cim (rws's by decision).

### Where each package goes

67 directories under `packages/`: 66 packages and `op`, an untracked leftover of the rename to 1password 0.6.0 (only `home/`, no package.yml: not in git, nothing to move; deleting it is a local cleanup). Clear now: 14 move (rws 1, roteoh 1, rjayroach 12), 22 stay; 30 wait on Q3 to Q8 (each with its Rec beside it). "Deps in" are the packages whose `depends:` name it.

| Package | Owner, repository | Why (who depends on it or calls it) | Address |
|---|---|---|---|
| cloud-infrastructure-manager | rws, rws-io/anfs-extensions | decided (summit, talc); 105 commits, rws's items; deps on network-tools, ssh, ventoy, pikvm (anfs's: below rws, fine); named by extensions' `stacks/cim-lab` (moves with it) | anfs/cloud-infrastructure-manager -> rws/cloud-infrastructure-manager |
| gam | roteoh, maxcole/anfs-extensions | decided (Google Workspace is Roteoh's); deps on mise, python (anfs); nothing depends on it | anfs/gam -> roteoh/gam |
| reference-cli, reference-ghostty, reference-git, reference-hammerspoon, reference-herdr-tui, reference-nvim, reference-oh-my-bash, reference-oh-my-zsh, reference-ruby, reference-tmux, reference-zsh | rjayroach, rjayroach/anfs-extensions | layer person: "the reference's" (the author's own config) over anfs's frameworks; each depends only on its anfs framework; nothing depends on them; extensions' `stacks/reference-config` (installed here) names them and moves with them | anfs/reference-* -> rjayroach/reference-* |
| remotefs | rjayroach, rjayroach/anfs-extensions | layer person, a tool of the person's (mounts over ssh); deps on ssh (anfs); nothing depends on it | anfs/remotefs -> rjayroach/remotefs |
| mise | anfs | 14 packages depend on it; kernel's install.sh and ppm name it as the package that brings mise | none |
| bash, zsh, cli | anfs | the rc belongs to a shell package (kernel AGENTS.md, Shell Integration: anfs/zsh's ppm wrappers, fpath, compinit); rws's backplane stack names anfs/zsh; bash and zsh depend on cli | none |
| git, ssh, vsm | anfs | kernel's `onboard-minimal` and `onboard-full` stacks (setup's profiles); ssh: git, 1password, pikvm, remotefs, cim depend on it | none |
| fnox | anfs | vsm, 1password, bitwarden depend on it; anfs's roundtrip and lifecycle tests; rws's backplane | none |
| 1password, bitwarden | anfs | vsm's backend plugins (`lib/vsm.d/`), offered by setup's onboarding; anfs's lifecycle test installs anfs/1password; rws's backplane | none |
| herdr | anfs | kernel's `setup.d/agents.yml` installs it: agm's only session host (`lib/agm.d/herdr`) | none |
| claude, opencode, pi, bosun | anfs | agm's harness adapters (`lib/agm.d/<name>`; claude's `lib/wsm.d/claude` too); anfs's roundtrip installs anfs/pi; rws's backplane names claude | none |
| go | anfs | anfsd and the runtime build with it (runtime README) | none |
| python | anfs | pmm-installers, ansible, gam, firstmate depend on it | none |
| ruby, rails | anfs | cnfs/rails depends on anfs/ruby (cnfs, priority 3: below rjayroach, so rjayroach's would not do); rails' install uses ruby's `install_gem`; images/rails-dev installs both | none |
| rust | anfs | solana, txtx, reference-nvim depend on it; anfs's roundtrip's lgat check | none |
| pim | anfs | anfs's own deployments (anfs-io/infra), the blueprints kind in this source, wombat's `meta.instances` | none |
| pmm-installers | anfs | pmm's extension (`lib/pmm.d/`): a kernel tool calls it; kernel's home-lab guide | none |
| nvim, tmux, ghostty, hammerspoon, oh-my-zsh, oh-my-bash, mosh, elixir, phoenix, network-tools, nfs, rpi-imager | Q3 (Rec anfs) | frameworks and toolchains, layer common; rws's backplane names nvim and tmux; mx depends on tmux; kernel's new-machine guide installs anfs/nvim, anfs/tmux; cim depends on network-tools | none if Q3 is yes |
| antigravity, hermes, orca, omlx, firstmate, herdr-app, herdr-tui, mx, obsidian | Q4 (Rec anfs) | layer agents-extensions: the Agents collection's (kernel's anfs/agents: `layers: [agents, agents-extensions]`); antigravity and hermes declare psm's `meta.agent`; rjayroach's pjm depends on obsidian | none if Q4 is yes |
| pikvm, ventoy | Q5 (Rec pikvm rws, ventoy anfs) | cim depends on both, rws's backplane names both; ventoy uses kernel's iso (`lib/anfs/iso.sh`), pikvm nothing of anfs's | pikvm: anfs/pikvm -> rws/pikvm |
| telemetry, node-exporter | Q6 (Rec anfs) | the uis' Telemetry page reads telemetry's datasources and dashboard (sdk ui-kit `telemetry_status.rb`); extensions' telemetry stack; kernel's grafana-on-the-tailnet guide installs node-exporter | none if Q6 is yes |
| ansible | Q6 (Rec anfs) | layer fleet-extensions; nothing depends on it (cim makes its own Ansible venv with uv) | none if Q6 is yes |
| solana, txtx, surfpool | Q7 (Rec lgat, later) | layer person, but LGAT's: lgat's machine lgat-solana installs anfs/solana and anfs/txtx, its surfpool container names anfs/surfpool, images/solana-dev installs anfs/solana; lgat (2) cannot depend on rjayroach (1) | Q7 |
| ethereum | Q8 (Rec rjayroach, merged) | layer person (Foundry); rjayroach's `.anfs` has a package `ethereum` too, and two sources of one organisation may not define one name | anfs/ethereum -> rjayroach/ethereum |

rjayroach's `.anfs` `packages/` (11; by oboe's audit), to rjayroach/anfs-extensions or staying, all Q9 (the address stays `rjayroach/<name>` either way):

| Package | Where (Rec) | Why |
|---|---|---|
| agents-conf, host, pjm | rjayroach/anfs-extensions | definitions (oboe); pjm a tool with its bats, host's Brewfiles and `reminders-to-md`; public once ujktl's scan passes |
| ethereum | merged into the extensions' ethereum (Q8) | its RPC settings: 4 of its 6 lines look like keys or tokens (not read): fnox references if they are |
| claude | stays in `.anfs` | its `settings.local.json` is a machine's file; a package cannot be split across two of one organisation's sources |
| ssh | stays | `30-hosts.conf` and `authorized_keys` are the fleet's and identity (oboe); `99-defaults.conf` cannot leave alone (one name, one source) |
| core | stays | setup finds the own layer of core in `<org>/anfs` only (oboe's blocker 1) |
| fnox | stays | the person's secrets' references: private |
| tsm, vsm | stay | the fleet's values, accounts and vaults (oboe, vsm waits for fleet) |
| agents | removed | the rename stub for agents-conf (anfs-mku3m): nothing in production |

### The mechanics, each with its undo

1. **Onboarding from the owner alone** (kernel, anfs/technical's build; Q10). Today no command does it: `anfs source create <org>/extensions anfs-extensions` adds it by hand to one machine's `machine.yml`, and `anfs organization create <owner>` reads only `.anfs`. The build: every organisation has a second implicit source `<org>/extensions`, origin `anfs-extensions` (as `<org>/anfs` is `.anfs`), cloned when the repository exists and reachable, so `anfs organization create <owner> [<github owner>]` subscribes to a publisher whose `.anfs` is private or missing; `organization.yml` may still declare it (its `origin`, `ref`, `clone: false`). Core's `distro/lib/anfs/sources.sh`, `organization.bats` and `sources.bats`, the consumers' sources page. Undo: revert its merge.
2. **Each owner's organization.yml**, until 1 lands: `extensions: {origin: anfs-extensions}` under `sources:` in rws-io/.anfs, maxcole/.anfs, rjayroach/.anfs (a write in another organisation's repository: theirs, or the person's tier-3 go); on this Mac meanwhile `anfs source create <org>/extensions anfs-extensions` then `anfs source pull <org>/extensions` (machine.yml only). Undo: `anfs source remove <org>/extensions`; revert the organization.yml commit.
3. **The prepared repositories** (part 2 below): a history-preserving split (git filter-repo, declared by anfs/git) of each owner's packages and the stack that names them, in this job's scratch: their addresses changed inside, the tests finding anfs's frameworks through `tests/anfs.bash` (`ANFS_TEST_EXTENSIONS`, else the checkout `sources/anfs/extensions` beside it, else the installed one). The person creates the GitHub repository (public, empty) and pushes the prepared one into it. Undo: delete the GitHub repository (nothing else points at it until 2).
4. **anfs/extensions drops the moved packages**: the branch `talc-split` of this job removes them and their stacks and updates every reference to their address (extensions' AGENTS.md; kernel's `docs/guides/home-lab.md`, `docs/reference/README.md`'s links and `docs/guides/grafana-on-the-tailnet.md` where they name a moved package; Q11 for what of cim's moves out of kernel's docs). Merged only after the owner's repository is on GitHub and subscribed (2, 3), by `agm job merge` (merge: person), pushed by the person. Undo: `git revert` of the merge: the packages come back with their history.
5. **This Mac's installs** (the person's, at the terminal: it changes the live shell's config for a moment; tier 2). After `anfs source pull anfs/extensions` the moved packages are `gone` (ppm list): ppm's first step on its next run clears their links (no hook runs, the software stays); then `ppm install <owner>/<name>` relinks from the owner's clone. Installed here: none of rws's or roteoh's; of rjayroach's, anfs/reference-{cli,ghostty,git,nvim,oh-my-bash,oh-my-zsh,ruby,tmux,zsh}, anfs/remotefs and the stack anfs/reference-config: `stm install rjayroach/reference-config` then `ppm install rjayroach/reference-ghostty rjayroach/remotefs` (each `-n` first), then `stm remove anfs/reference-config` takes the gone stack's record. Undo: revert 4 and `anfs source pull`, `stm install anfs/reference-config`, `ppm install anfs/reference-ghostty anfs/remotefs`. `ppm move` is the alternative where the owner's clone exists but holds nothing yet (it replays the commits into it); with the prepared repository pushed, it would replay them twice, so not here.
6. **The items** (Q12): anfs's open items on cim and ctm go to rws/technical's store, keystone (anfs-w3poj, gam) to roteoh's; wim has no move across stores: each is created there by its owner's agent with a `refs:` back, and here dropped with the new id in its log. Undo: reopen here.
7. **The rename of anfs-io/stack to anfs-io/anfs-extensions**, last: the person renames it on GitHub (GitHub redirects the old URL meanwhile); kernel's `distro/lib/anfs/machine.yml` (`extensions: {origin: stack}` goes: the convention's default from 1), anfs-io/.anfs's `organization.yml` the same, `releases/anfs/release.yml`'s `repo: anfs-io/stack`, the 45 `github.com/anfs-io/stack/...` links of kernel's `docs/reference/README.md` and the rest (kernel README, AGENTS.md, the glossary, the sources page, core's and pcm's and vrm's READMEs, the tests that name it: core's sources.bats, organization.bats, setup-repo-layer.bats, upgrade-leftovers.bats, dsm's ui fixture, extensions' fnox wraps.bats; docs' README and GLOSSARY's old names), no alias. The clone's label stays `extensions`, so its path and every installed link stay: `anfs source pull anfs/extensions` sets the clone's origin to the new URL (sources.sh's set-url), nothing reinstalls; space.yml entries name the source by id (`{source: anfs/extensions}`): unchanged. Undo: rename back on GitHub, revert the commits.

**Who does what**: the person: answer Q3 to Q13; create rws-io/anfs-extensions, maxcole/anfs-extensions, rjayroach/anfs-extensions (public, empty); push each prepared repository; the rename on GitHub; every push; step 5 at the terminal (tier 2). rws's, roteoh's and rjayroach's own repositories (`.anfs`, their stores, their space.yml's `{source: <org>/extensions}`): their agents, or the person's tier-3 go; anfs/technical hands them the prepared repository and a message (agm message), never a commit. anfs/technical: 1 and 4, 7's commits in kernel and extensions, the docs.

**Order**: rws (cim) first, rws/technical waits on it (summit: after its current work, its note kiv'd); then roteoh (gam); then rjayroach; then the rename. Each owner: 3 (repository), 2 (subscribed), 4 (the removal merged), 5 (reinstalled), 6 (items).

### Questions (a batch: `talc y all`)

Q3. **Frameworks stay anfs's.** The framework and toolchain packages of layer common (nvim, tmux, ghostty, hammerspoon, oh-my-zsh, oh-my-bash, mosh, elixir, phoenix, network-tools, nfs, rpi-imager) stay in anfs's stack; only the author's config over them (layer person: the reference-* packages) moves to rjayroach. Why: rws's backplane stack names anfs/nvim and anfs/tmux and could not name rjayroach's where rjayroach outranks it (this Mac); kernel's guides install anfs/nvim and anfs/tmux; mx depends on tmux. Reverses "nvim and the like" to rjayroach (2026-12-30) for the frameworks: nvim, tmux, zsh, ghostty, hammerspoon and the toolchains stay. Rec: yes.
Q4. **The agents layer's extensions stay anfs's**: antigravity, hermes, orca, omlx, firstmate, herdr-app, herdr-tui, mx, obsidian (layer agents-extensions, the Agents collection's; the harness adapters claude, opencode, pi, bosun stay regardless). Reverses the AI tools to rjayroach (the owners' list of 2026-12-30's go). Rec: yes.
Q5. **cim's dependencies**: pikvm goes to rws with cim (only cim and rws's backplane use it); ventoy stays anfs's (it is on kernel's iso, a tool for any machine); network-tools stays (Q3). cim's site images (router, proxmox, truenas) and the lab's containers (dnsmasq, netboot, openbao) stay until an audit of who else uses them, after cim's move. Rec: yes.
Q6. **telemetry, node-exporter and ansible stay anfs's**: the uis' Telemetry page reads telemetry's datasources; the grafana guide installs node-exporter; ansible is layer fleet-extensions, nothing depends on it. Reverses "maybe telemetry and node-exporter to rws" (the same list). Rec: yes.
Q7. **solana, txtx, surfpool are LGAT's**: (a) lgat-io/anfs-extensions, with images/solana-dev, a fourth repository after rjayroach's; (b) stay anfs's; (c) rjayroach's (breaks lgat-solana and the roundtrip: lgat cannot depend on rjayroach). Rec: a, after the three.
Q8. **ethereum** (Foundry, layer person) goes to rjayroach/anfs-extensions merged with rjayroach's `.anfs` `ethereum` (its RPC settings), as one `rjayroach/ethereum`; its key-like lines become fnox references if they are secrets (the person checks; not read). Rec: yes.
Q9. **rjayroach's `.anfs` packages**: agents-conf, host and pjm to rjayroach/anfs-extensions (public: after ujktl's scan of their history); claude, ssh, core, fnox, tsm, vsm stay in `.anfs` (the table above says why each); agents, the rename stub, removed. Rec: yes.
Q10. **The convention, built in the tool**: every organisation has the implicit source `<org>/extensions` from `<github owner>/anfs-extensions` (mechanics 1), so a machine onboards a publisher from its owner alone (`anfs organization create <owner>`), its `.anfs` private or missing; anfs's own `extensions: {origin: stack}` goes with the rename. Settles talc Open 1's subscription for the standard name; updates and trust (signing, pinning) stay open. Rec: yes, built before rws's move lands.
Q11. **cim's pages out of kernel's docs**: kernel's `docs/guides/home-lab.md` moves to rws/anfs-extensions' `docs/` (kernel's reference links it as rws's), and events' REGISTRY keeps the Sites types with their producer named `rws/cloud-infrastructure-manager`. Rec: yes.
Q12. **The items move to their owners' stores**: anfs's open items on cim and ctm (summit's list and the deploy unit's ctm items: stockade, slope, hiking, nylon, honey, hill, larkspur, gannet, glen, mirror, curlew; cim's part of syrup, pastry, cello) to rws/technical's store, keystone (anfs-w3poj) to roteoh's; created there by their agents with a ref back, dropped here with the new id. Rec: yes, after each move.
Q13. **The order and the hand-off**: rws, roteoh, rjayroach, then the rename; anfs/technical prepares each repository and messages its owner's coordinator (agm message), its `.anfs` and store theirs. Rec: yes.

## Log

### 2026-12-30

- Step 7 (the person's go): item lists sent: rws/technical 11 whole items and the cim parts of syrup, pastry, cello; roteoh/technical keystone (anfs-w3poj). Ours dropped as each mapping comes back.
- The person's go on the three: .gitleaksignore (rws 4f53b80, rjayroach 3f25454, cnfs 0889086 with cnfs's text fixes), gitleaks 0 findings on all five; pushed rws-io, rjayroach, cnfs-io anfs-extensions (main only, ls-remote equal); merged rws/.anfs bafab83, rjayroach/.anfs 4596d94, cnfs/.anfs 8b9ef61; extensions e2d19ef, kernel 70f3be93, events fbd0ff2; sources cloned; reinstalled: the 9 reference packages as rjayroach/<name> layered (ppm install zsh ...), rjayroach/remotefs, rjayroach/agents-conf, cnfs/rails 0.6.0, cnfs/cli 0.6.0; zsh and nvim clean; a bare dependency installs both layers. anfs/reference-*, anfs/remotefs, anfs/solana stay gone in ppm list (anfs-04d2a), the stack anfs/reference-config's record too. Notes to cnfs/technical, rws/technical
- cnfs/cli cut from cnfs/rails in the cnfs split (cnfs-5rrl Q1; 54005c1): cnfs.bats 111/112 (25, cnfs-ecak, as on .anfs), catalog_test 9/9, ppm validate clean; the scan's two test-token findings stand, so not pushed; noted to cnfs/technical (ac987acb). Tests: the moved packages' bats in their new repos equal main's (pikvm 31, 11 reference packages, remotefs 22, pjm 14, solana and txtx 13); oh-my-bash and oh-my-zsh 32/32; source validate, ownership, calls: no new hit; anfs tool validate the same as before the move; wsm, dsm validate 0 fails
- Done: the rename (kernel 9cba9060, extensions 1842471, anfs-io/.anfs ed9fd1c, docs a830cc02; the clone's origin anfs-io/anfs-extensions); roteoh and lgat moved whole (extensions 3610b57, 8d0a051; kernel b054151d; roteoh/.anfs 6261d2f; lgat/.anfs c48da64; sources roteoh/extensions, lgat/extensions cloned; lgat/solana 0.3.0 installed over anfs/solana). Prepared, not merged: rws and rjayroach removals (extensions talc-split 575fc79, e2d19ef; kernel talc-split 752a3560, 70f3be93; events talc-split fbd0ff2), branches talc in rws, rjayroach, cnfs .anfs. Filed anfs-04d2a (ppm gone remove), anfs-8hfoj (pmm staged machine name)
- Secrets scan (gitleaks 8.30.1, anfs/gitleaks 0.1.0 at extensions cb6a6dc, every commit, --redact): roteoh and lgat clean, pushed (roteoh/anfs-extensions 956738f, lgat-io/anfs-extensions 7965622). Not pushed, handed back: rws (cim's test fixture openbao-tls/server-key.pem, private-key, fac65fd), rjayroach (ethereum.zsh PRIVATE_KEY, generic-api-key, 3007e46: anvil's public default key), cnfs (rails/tests/cnfs.bats lines 2027, 2137, generic-api-key, 14b7d7e: a test's stand-in tokens)
- The moves (steps 1-6, the person's go 2026-12-30): started; splits rebuilt for rws (+pikvm), rjayroach (prefix dropped, .anfs's agents-conf, host, pjm, ethereum), lgat, cnfs
- Prepared (job talc-split, nothing pushed or merged): in its scratch, rws-io-anfs-extensions (cim, cim-lab; 110 commits, d8626f2), maxcole-anfs-extensions (gam; 17, 0b6cc3d), rjayroach-anfs-extensions (11 reference-*, remotefs, reference-config, docs/reference.md, tests/anfs.bash finding anfs's frameworks; 40, 718d47f), split with git filter-repo, addresses changed, README, AGENTS.md; extensions talc-split b35549c removes them (293 files) and updates AGENTS.md, docs/pde.md, docs/utils.md, and oh-my-bash's and oh-my-zsh's tests (stand-ins for reference-git and gam); kernel talc-split 7a7084a3 the docs' references. Tests: each moved package's bats in its new repo as on main (12 packages, same counts, 0 not ok; cim's not run: never cim on macOS, its tree diffed against main's, only the address lines differ; gam has none); oh-my-bash 17/17, oh-my-zsh 15/15 on the branch and main; anfs tool validate remotefs: no fail or warn, as main; ppm validate every moved package: no fail (gam's description warn as on main); ownership, calls on the branch and the three repos, layering of kernel against the branch: exit 0.
- Read against the repository scope rule (oboe, anfs-mh1cm, 2026-12-30): .anfs the organisation, sources definitions, a space's repository instances.
