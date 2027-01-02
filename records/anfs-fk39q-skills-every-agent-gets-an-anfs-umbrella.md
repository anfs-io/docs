---
type: item
id: anfs-fk39q
title: "Skills every agent gets: an anfs umbrella, kinds and working tools, at the machine level"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: mountain
created_at: "2026-12-30T14:22:02+08:00"
generated: {by: claude, at: "2026-12-30T14:22:03+08:00"}
---

# Skills every agent gets: an anfs umbrella, kinds and working tools, at the machine level

## Why

The person (2026-12-30): every agent working in our context should know what anfs is and what it already has, so it builds on it rather than beside it. roteoh/technical, newly onboarded, set out to provision Google Workspace with its own tofu, not knowing pim and its blueprint library exist; its space has no skills installed at all (anfs's skills reach only anfs's own spaces).

## What is wanted

1. An umbrella skill, `anfs`: what anfs is and its layers (kernel, anfs's extensions, each organisation's `anfs-extensions`, its private `.anfs`, its spaces); a map from a need to its tool and the skill to load next; and one rule: before building, search the catalog (psm, ppm, pim's blueprints...).
2. A skill per resource kind (how to write one: package, container, image, blueprint, stack, report, skill...) and per tool an agent works with day to day (fleet, vsm and secrets, wsm, stm...); none for a tool whose `--help` is enough. Existing: agm, anfs-interactions, anfs-tool, anfs-ui-page, bug-fix, cxm, domain-modeling, dsm, dvm, hrm, orient, pcm-containers, pim-blueprints, pmm-images, project-eval, releases, ruby-ui, ux-design, wim.
3. Delivery: at the machine level (the person: "we already support it"), so any harness and any agent on the machine picks them up, in every organisation's spaces; and the session-start hook points every agent at `anfs` first.

4. The validator checks it (the person, 2026-12-30): `anfs tool validate` (and the kinds' validates where they fit) says whether a tool, and a resource kind, has its skill; how strict (a warning, a fail, an exemption a tool states with why: `--help` is enough) is part of the proposal.

## First: an evaluation and a proposal (the person: check in before any skill is written)

**Decided:** (the person, 2026-12-30, "mountain y all") Q2-Q12 as recommended (Q1 c1 above).

## Evaluation (2026-12-30, read-only)

### 1. How skills reach agents today

Everything goes through psm's engine (core's `lib/anfs/skill.sh`, shared by psm and wsm). A
source's skill is linked whole and live; any other address is copied by the skills CLI (`npx`).

- **The user scope (the person's "machine level")**: psm links into `~/.agents/skills` and into
  each installed harness's `meta.skills.user` (anfs/claude `~/.claude/skills`, on this Mac itself
  a link to `~/.agents/skills`; opencode, pi, bosun `~/.agents/skills`). Who asks is a stack's
  `skills:` (stm passes `--by stack:<org>/<stack>`) or `psm install` by hand (`manual`). Here:
  agm, orient (stack anfs/bus), anfs-tool (anfs/tool), anfs-interactions, dsm, wim (anfs/system),
  pcm-containers, pmm-images, project-eval (manual), and npx's find-skills. These reach every
  session on the host, in every organisation's spaces. hermes and antigravity declare no folder
  (not installed here); `~/.pi/agent/skills` holds two stale links of an older install: whether
  pi reads `~/.agents/skills` as its package says is to be checked when building.
- **A space's skills**: `psm.skills` in its space.yml; wsm links them into the space's
  `.agents/skills` and `.claude/skills` at install and on entering (the start hook runs `wsm
  exec`); inherited down one organisation's tree to its root space (`psm.inherit`), never across
  organisations. anfs/technical has 13, cnfs/technical 17, lgat/technical 3, every other space 0.
- **Package-attached skills** (`package.yml` `skills:`): catalog/03-skills step 5 (anfs-6jk9),
  planned so "a skill about a tool arrives and leaves with it", not built: it waits for the
  person (kernel AGENTS.md, psm).
- **Session start**: anfs/claude's hook runs `wsm exec`, then `agm hook run start`, whose
  machine default (`~/.config/anfs/tools/agm/hooks.yml`) reads `agm guard show`, `CONTEXT.md` and
  `cxm show --json` (8k). Nothing there names a skill; the coordinator's brief (the wsm.d hook)
  names `agm help coordinators` only. opencode and pi run before-edit alone: no start text.
- **Dispatched runs** load no settings file (`--setting-sources=`): whether Claude Code then
  sees `~/.claude/skills` is unverified; if not, a run has no skill at all.
- **Installed nowhere**: cxm, dvm, hrm, releases (kernel) and pim-blueprints (extensions): no
  stack, space or hand asks for them. **Doubled**: anfs-tool and project-eval are user-scope and
  anfs/technical's too, against "a space never asks for a user-scope skill".

**Why roteoh/technical has none of its own**: its space.yml has no `psm` block and roteoh has
no root space to inherit from; anfs/technical's `psm.skills` are its own and stay in anfs's tree.
It also has no CONTEXT.md, no AGENTS.md and no guard, so its start text is an empty guard and a
null `cxm show`. But it is not without skills: its sessions on this Mac see the ten user-scope
ones (dsm, wim, orient, agm...). What it lacked is an umbrella saying what anfs already has, and
pim-blueprints, which nothing installs: it could find its store, not the blueprint library.

### 2. Inventory

**Skills: 20.** kernel 13 (agm, anfs-interactions, anfs-tool, anfs-ui-page, cxm, dsm, dvm, hrm,
orient, pcm-containers, pmm-images, releases, wim); anfs/extensions 6 (bug-fix,
domain-modeling, pim-blueprints, project-eval, ruby-ui, ux-design); cnfs/extensions 1
(cnfs-audit); no other organisation's source has one (anfs-bug-report went with `anfs bug`,
ca26d4ad).

**Resource kinds** (`anfs kind list`, class resource) and the records agents write:

| Kind | Tool | Skill today | Proposed |
| --- | --- | --- | --- |
| packages | ppm | none | ppm-packages (new) |
| stacks | stm | none | ppm-packages (a stack is a list of other kinds) |
| skills | psm | none (anfs-tq2dn's debt) | psm-skills (new) |
| containers | pcm | pcm-containers | kept |
| images | pmm | pmm-images | kept |
| machines | pmm | user_data only, in pmm-images | pmm-images, extended |
| isos | iso | none | pmm-images, extended (an image's ISO) |
| blueprints, targets | pim | pim-blueprints (blueprints only) | pim-blueprints, extended to targets and deployments |
| people | hrm | hrm | kept |
| report-definitions; reports | rsm | none (dsm's skill has a Reports block) | rsm-reports (new) |
| releases | vrm | releases | kept |
| spaces | wsm | none | wsm-spaces (new) |
| items, units; questions, docs, notices | wim; dsm | wim; dsm | kept |

The state kinds (sessions, jobs, nodes, secrets...) get no skill of their own: they are read
through their tool's list and show, and the umbrella's map names the tool.

**Tools** (a package's command), each against a skill:

| Tool | Skill | Why |
| --- | --- | --- |
| anfs (core: source, catalog, kind, path, event, organization) | anfs (new, the umbrella) | every agent's first question: what is here and where |
| ppm, stm | ppm-packages (new) | agents write packages and stacks |
| psm | psm-skills (new) | agents write skills; this item's skills follow it |
| wsm | wsm-spaces (new) | space.yml's blocks; restructuring is the person's commands |
| agm, cxm, dsm, wim, dvm, hrm | their own (exist) | day to day; cxm, dvm, hrm delivered nowhere today |
| pcm, pmm, iso | pcm-containers, pmm-images | resources agents write |
| pim | pim-blueprints | the blueprint library; plan vs apply (apply is real infrastructure) |
| rsm | rsm-reports (new) | report definitions, entries, facts |
| vrm | releases (exists) | a release's resource and run |
| anfs-tool, anfs-callback; anfs-ui | anfs-tool, anfs-ui-page | developers' |
| vsm | vsm (new) | how a tool gets a secret without an agent seeing it (fnox, its password-manager plugins) |
| fleet | fleet (new, once fleet's plan settles) | nodes, this host's place, the ssh hosts an organisation needs (today's fleet ticket) |
| anfs-bus (anfsd) | exempt | a service; its space.yml block goes in wsm-spaces |
| quire | exempt | the document types, met through dsm and wim |
| tsm | exempt | the host's Tailscale from config, the person's; `--help` |
| opm, bitwarden | exempt | vsm's plugins for 1Password and Bitwarden; vsm's skill names them |
| bosun, firstmate | exempt | harnesses: agm says how a session runs in one |
| claude-import | exempt | a one-off import the person runs |
| git-account, ssh-key | exempt | the person's identity and keys; `--help` |
| mx, ovm | exempt | the person's tmux view and notes vaults; `--help` |
| rpi-imager, ventoy | exempt | cards and sticks written by hand at the host |
| bip39, gem-local | exempt | one-command helpers; `--help` |

Other organisations' tools are their owners' to decide (the check holds them too): rjayroach's
pjm, remotefs, reminders-to-md; cnfs's `cnfs` (cnfs-audit exists; a `cnfs` skill for apps on
Partitia likely); rws's cim, ctm, pikvm (cim likely: agents converge sites with it).

Counts: 20 skills exist; 7 to write (anfs, psm-skills, ppm-packages, wsm-spaces, rsm-reports,
vsm, fleet later) and 2 to extend (pmm-images, pim-blueprints); 16 of anfs's tools exempt; 7
others' tools for their owners.

### 3. The validator today

`anfs tool validate` (core's `distro/lib/anfs/tool.sh`, the `_tc_*` checks) gives each tool 36
rows: package.yml, description, bash.shebang, bash.bootstrap, columns, keeps, store-side, tests,
libraries, settings, variables, completion, errors, stack-blind, calls, help-levels, help-time,
command-help, help-width, unknown-command, json, list-width, claims, commit, dry-run, host,
space, detail, detail-json, detail-text, grammar, cd, arg-kind, validate, kinds, color (and
onboard where a package asks questions). None names a skill, and nothing could: package.yml has
no key for one (a harness's `meta.skills` is its folders), nor has `meta.kinds`. The resource
standard already says a type has "a skill that teaches agents to write it" (kernel AGENTS.md,
"Resources: the standard", part 6, and a new type's step 5), unchecked: anfs-tq2dn's table lists
the debts. `psm validate` has no rules for a skill (`cli_validate_skill`: a skip).

## Proposal

### (a) Delivery: the user scope, brought by the package

Build step 5: a package names its skills in `package.yml` `skills: [<name>|<org>/<name>]`;
`ppm install` runs `psm install --by package:<org>/<package>` for them, `ppm remove` drops that
claim (record.sh's claims, the `calls` row's `--by`). A skill then comes and goes with its tool,
on every host that has the tool, linked into `~/.agents/skills` and every installed harness's
user folder, so every harness and agent on the host has it in every organisation's spaces. Two
packages may name one skill (ppm's and stm's ppm-packages): it stays while either asks. A stack's
`skills:` keeps only what no package owns (Q3). A space's `psm.skills` stays for what is the
space's own: a discipline's (grilling, ux-design, ruby-ui, the security audits), a workflow of
that space (anfs's bug-fix), third-party skills, and an organisation's own skills (at its root
space, inherited); never a user-scope skill.

### (b) The umbrella, `anfs`

Kernel's `skills/anfs`, the system stack's, at most ~120 lines; its description says to load it
first in any anfs space and before building anything. Outline:

1. **What anfs is**: the agent-native full stack, an open toolkit; a tool for what must happen the
   same way, a skill for judgement; every change to the host is a package, shown and reversible.
2. **Where things are**: organisations; sources (the default source `.anfs`, the public
   `<owner>/anfs-extensions`, priority: `anfs source ls`); the catalog (`anfs catalog list
   [kind]`, `anfs kind list`); spaces, their document stores and jobs; the paths register
   (`anfs path list`: never choose a directory).
3. **What is built on it**: cnfs on anfs, then the products (RWS, LGAT), Roteoh helping
   organisations adopt it: in the glossary's words (Q8).
4. **The rule: search before building**: `anfs catalog list` (packages, containers, images,
   blueprints, stacks, skills), `pim list`, psm's search (anfs-bk802), then `dsm search` and `wim
   list --up` for whether it was planned. Use it; else extend it in its source (`from:`); else
   raise it with the layer that owns it (anfs-interactions) before writing one beside it.
5. **The map**: a need, its tool, the skill to load: work and plans (wim), findings, documents,
   questions, notices (dsm), a new space (orient), a space's context (cxm), space.yml (wsm-spaces),
   software and config on the host (ppm-packages), a service (pcm-containers), a VM (pmm-images),
   cloud and SaaS infrastructure: DNS, a site, a tailnet, Google Workspace (pim-blueprints),
   secrets (vsm), people (hrm), reports (rsm-reports), releases (releases), hosts and nodes (dvm,
   fleet), sessions, jobs, the guard, messages (agm), a design across layers (anfs-interactions),
   the words (domain-modeling), a new command (anfs-tool), an outside project (project-eval),
   a skill (psm-skills).
6. **Next**: orient in a space not seen before; the kind's skill before writing a resource of
   it; the space's AGENTS.md for the rest.

**The pointer at session start**: agm's machine default (`hooks.yml` start) reads first a
two-line pointer from a read-grant command of psm's (its name settled in the build under
anfs-gptfs's grammar): "This host runs anfs: load the `anfs` skill before building anything;
search the catalog first." It is the lowest layer, so every space gets it, roteoh's with no
CONTEXT.md too, and a space may still turn it off. For harnesses with no start event (opencode,
pi) the skill's description carries the same instruction. A dispatched run: verified first;
if it sees no user-scope skill, its prompt names the umbrella (Q7).

### (c) The skills to write (in order)

1. psm-skills: writing a skill in a source (SKILL.md, its description, scripts and references),
   how it reaches agents (a package's `skills:`, a stack's, a space's `psm.skills`), `psm
   validate`. First: the others are written to it.
2. anfs: the umbrella, (b).
3. ppm-packages: a package (package.yml, `home/`, hooks, depends, `meta.kinds`, sections, onboard
   questions, `skills:`) and a stack (stack.yml); ppm's and stm's.
4. wsm-spaces: space.yml's blocks (repositories, sources, psm, dsm, agm, anfsd), `wsm create` and
   `install`; restructuring is the person's wsm commands.
5. rsm-reports: a report definition, entries and facts, reading reports; dsm's Reports block
   moves here.
6. vsm: secrets: how a tool gets one through fnox, never read or printed by the agent, its
   plugins, what is the person's (tier 3).
7. pmm-images, extended: machines (machine.yml beyond user_data) and isos (isos.yml).
8. pim-blueprints, extended: targets and deployments, plan and apply (apply is the person's).
9. fleet: once fleet's plan settles (its items are tagged fleet).

And each existing tool skill named in its package's `skills:`: agm, cxm, dsm, dvm, hrm, wim,
pcm (pcm-containers), pmm (pmm-images), vrm (releases), pim (pim-blueprints), tool (anfs-tool,
anfs-ui-page: the developers' package).

### (d) The validator

- A `skill` row in `anfs tool validate`, per tool: ok when its package's `skills:` names one that
  resolves in the sources, or when it states an exemption with why, `meta.no_skill: "<why>"`
  (the row shows the why); fail when neither, when the named skill resolves nowhere, or when the
  why is empty.
- The `kinds` row, per resource kind: the kind names the skill that teaches writing it,
  `meta.kinds[].skill` (core's `lib/anfs/kinds` for packages and stacks); fail when a resource
  kind names none or one that resolves nowhere. Record and state kinds are not asked. `anfs kind
  show` gives it. The kinds' own validates (`pcm validate`...) check resources, not skills: no row
  there.
- psm's skill rules (`cli_validate_skill`, a skip today): the front matter's name is its folder,
  a description with when to use it, under the harnesses' 1024 characters, its links resolve,
  every tool it names is a command of the catalog.
- Strictness: fail, landed in the same change as the last skill or exemption, so main never
  fails; no allow file (nothing is in production). Other organisations' packages meet the same
  fail when they validate.

### (e) A newly onboarded organisation

Nothing of its own to do. A new host's `anfs setup` installs the system stack (the umbrella,
orient, anfs-interactions, domain-modeling) and each tool package brings its skill; a host
already running anfs (roteoh on this Mac) has them in every organisation's spaces. The start
pointer is the machine default, so it needs no space.yml, no CONTEXT.md and no skills block. An
organisation's own skills, when it has some, go in its root space's `psm.skills` (every space
below inherits them) or in its packages' `skills:`.

### Questions (a batch: `mountain y all`)

Q1. **Delivery by the package**: build step 5, `package.yml` `skills:` installed and removed with
the package under the claim `package:<org>/<package>`, at the user scope for every harness. Rec: yes.

**Decided:** (the person, 2026-12-30) Q1 c1: a package asks for its skill through `depends:` (`skills/<name>`), no `skills:` key; skills gain a `skill.yml` beside SKILL.md (euh1y anfs-euh1y's first step, built here, first) with `requires:`, resolved recursively by psm and checked by the validator; every skill requires the umbrella, named `anfs` (not anfs-kernel: it covers all of anfs). The system stack keeps the umbrella and the skills no package owns.

Q2. **One skill per tool, covering the kinds it owns**, not a second set per kind; a resource
kind names its skill (`meta.kinds[].skill`), so pcm-containers is pcm's and teaches containers.
Rec: yes.

Q3. **Stacks keep only the unowned skills**: system's `skills:` becomes anfs, orient,
anfs-interactions, domain-modeling (every organisation seeds glossaries); bus's and tool's empty
(agm and anfs-tool come with their packages); dsm and wim with theirs. Rec: yes.

Q4. **The doubles go**: anfs-tool leaves anfs/technical's `psm.skills` (the tool package brings
it); project-eval leaves the user scope (its manual install) and stays anfs/technical's. Rec: yes.

Q5. **The umbrella's outline**, (b) 1-6, kernel's `skills/anfs`, at most ~120 lines, the map a
table. Rec: yes.

Q6. **The start pointer**: agm's machine default start reads a two-line pointer to `anfs` from a
read command of psm's, first; the description carries it for opencode and pi. Rec: yes.

Q7. **Dispatched runs**: check whether a run (`--setting-sources=`) sees user-scope skills; only
if it does not, its prompt names the umbrella. Rec: yes.

Q8. **The words, no new term**: the umbrella says anfs, cnfs and the products are "built on"
each other, never "layer" (the glossary's layer is a copy merged in order; a layer mark a
package's `meta.layer`), and "the user scope" for "the machine level" (the developers' glossary
avoids that for fleet); "resource kind", never "catalog resource type". Rec: yes.

Q9. **The list, (c), in that order**: psm-skills and the umbrella first, fleet's after fleet's
plan. Rec: yes.

Q10. **The 16 exemptions**, as the tools table says, each with its why. Rec: yes.

Q11. **The validator, (d)**: a `skill` row (`skills:` or `meta.no_skill` with why), the `kinds`
row checking `meta.kinds[].skill`, psm's skill rules; a fail, landed last so main never fails.
Rec: yes.

Q12. **Others' tools**: once the check lands, a message to cnfs/technical's and
rws/technical's coordinators (agm message): their tools' skills are theirs (`cnfs`, cim likely);
rjayroach's three are the person's. Rec: yes.

**Decided:** (the person, 2026-12-30, "y all", revising Q1's delivery, Q3 and Q6's scope) the user scope holds only what the person chooses: their AGENTS.md and their own skills (today through their rjayroach source, later through their person entry, spider anfs-0v0i6), never anfs's tool skills by default. Every space gets the `anfs` umbrella by default and lists the rest in `psm.skills` as selectors (`<org>/`, `<org>/<name>`, with the list's filters: `anfs/ --audience user`, anfs-2fev4). A space skill's `requires:` is met from the user scope when already there (Q13 yes). `skill.yml` gains `audience: user|developer` (open-ended metadata, filterable). A package names its skill for the validator (Q11), never installs it: Q1's `depends: skills/<name>` is dropped (its ppm tracker fix is kept). The held steps resume after anfs-2fev4's selector lands.

## Log

### 2026-12-31

- rws/technical's skills (the person's go, 2026-12-31): rws asked to add psm.skills [anfs/, rws/] to its space.yml and run wsm install rws/technical (note to rws/technical).
- landed (kernel 0c9c2afb, extensions 2768279) on the selector: every space has the anfs umbrella (wsm through psm __space); psm.skills takes selectors (anfs/ --audience user); requires met from the user scope; skill.yml audience; a package names its skill (meta.skill, meta.no_skill) for anfs tool validate's skill row, never installs it; agm's start reads psm pointer show first. Dropped: ppm depends skills/<name> and its kind_depends tracker key (no fix of its own once the feature went). Open: the stacks still put anfs's skills at the user scope (the person's go: dropping them changes every organisation's agents at the next stm run); the kinds row (meta.kinds[].skill); Q12's message to rws; Q7; anfs/technical's psm.skills

### 2026-12-30

- cnfs (note fabf4e1f, 2026-12-30, from the person): when mountain is done, send cnfs/technical a note with how to install the skills into its spaces (the per-space selectors: psm.skills).
- Step 1 merged to kernel main (33389362: skill.yml, its schema, requires resolved recursively by psm, psm validate's skill rows). On branch mountain-build, held for the delivery decision (coordinator, 2026-12-30): step 2 (ppm depends skills/<name>), the umbrella anfs and every skill's skill.yml requires: [anfs] (kernel, extensions), psm pointer show (Q6), and the skills written: psm-skills, ppm-packages, wsm-spaces, rsm-reports, vsm; pmm-images and pim-blueprints extended. Not started: stacks (Q3/Q4), agm's start hook, meta.no_skill, the validator (Q11), the reinstall, Q12's messages. Q7: kernel AGENTS.md says --setting-sources= still loads ~/.claude/skills; the harness docs do not settle it (only --bare is documented to drop skills): an empirical run is the person's.
