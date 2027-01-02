---
type: item
id: anfs-t11yo
title: "Architecture review: how every tool fits, and where anfs wraps, plugs or owns what is under it"
kind: plan
state: draft
unit_id: uotja1xh2r
needs: person
name: silver
created_at: "2026-12-28T09:59:42+08:00"
generated: {by: claude-code, at: "2026-12-28T09:59:34+08:00"}
---

# Architecture review: how every tool fits, and where anfs wraps, plugs or owns what is under it

## Spec

A review of anfs's architecture as a whole, now that its conventions have settled (the person,
2026-12-28): the tool layout and the anfs-tool convention, the directory layout (planet, anfs-384f5),
the language floor (shebang, anfs-s6ld2), the command grammar and the API's names (cowbell,
anfs-gptfs), the bus's subjects and buckets (haven, anfs-1e99h) and the events. One picture of how
every tool fits, and one rule for how anfs meets the software under it.

**The question at its heart: wrap, extend or plug.** For each thing anfs stands on, which of these:

- **wrap**: anfs is a thin, opinionated layer over one tool, and extends it a little (pcm over
  Podman, pmm over QEMU and tart, ppm over the system's packages);
- **plug**: anfs defines a contract and each tool behind it is a backend package (vsm's secrets
  backends, the task backends of lamb, anfs-gbdqc);
- **own**: anfs is the thing itself, no third party under it (wsm, agm, dsm).

**Candidates to place** (a seed, not the answer):

- the bus: NATS today; a production organisation may run another (Kafka, RabbitMQ, a cloud's
  queue). How anfsd and the agents would meet a mixed fleet; the KV buckets and the stream as the
  contract (haven Q13's state and projections).
- containers and machines: Podman and QEMU/tart wrapped today; Docker, Kubernetes, a cloud's VMs.
- harnesses: Claude Code, pi, opencode, bosun (anfs-y3c91): plugged already in part.
- the forge: GitHub today; GitLab (silo, anfs-4tfzx).
- the tailnet: Tailscale; Headscale as a second control server (sprinkle, anfs-xa748).
- secrets (vsm), task backends (lamb), telemetry, notifications and chat (diner, anfs-qhu8q).
- what stays one implementation on purpose, and why.

**The result**: a document of the architecture (layers, each tool's place, a Mermaid diagram of
the whole), the wrap/plug/own rule with its tests (when a second implementation is real, the cost
of a contract, what a backend package declares), and a table of every candidate: wrap, plug or own,
its priority (now, when a project asks, never), and the item it belongs to. Numbered questions for
the person, each with a Rec.

Not lamb's: lamb is one case of the rule; this item sets the rule.

Added by the person (2026-12-28, through the coordinator): the agent orchestrator layer, FirstMate
the test case (figure, anfs-todoh; Paperclip, anfs-y4jla; Orca, anfs-mwz3): could FirstMate be
swapped in for anfs's own orchestration, or is that layer anfs's own?

## Plan

The architecture as it stands, the rule with its tests, the bus, the orchestrator layer and the
table of every candidate: [the research](anfs-t11yo-architecture-review-how-every-tool-fits.research.md).

**Headline.** anfs **owns** its contracts (the grammar, the events, the registers, the toolkit API,
space.yml's blocks) and what it is for (spaces, agents' sessions and jobs, the coordinating layer,
the document store); it **wraps** one engine where engines differ only in settings or the honest
contract is the engine's own features (NATS, Podman, QEMU and tart, Tailscale's client, OpenTofu);
it **plugs** where a second implementation is real and differs in code (secrets, harnesses, session
hosts, model providers, task backends, forges, chat, the tailnet's control API); and it prefers an
open protocol to a package contract wherever one exists (OTLP, CloudEvents, JSON-RPC, Web Push,
MCP, git and Markdown, compose files), which needs no adapter at all.

**The bus.** NATS stays the one transport inside anfs: its contract would be JetStream's feature
list (KV watches, durable consumers, dedupe, publisher permissions, leaf nodes and sourcing), and no
organisation has asked. An organisation's own bus (Kafka, AMQP, a cloud's queue) is met at the edge
by a bridge package, through CloudEvents' own bindings: events cross, KV state never does (haven
Q13). Agents and tools are already bus-free (they write the spool, anfsd ships it), so a bridge
touches anfsd, the ui's reader, `anfs bus` and `kv.sh` only.

**The orchestrator layer.** Owned. An "orchestrator backend" would be the whole of agm and anfsd
behind an interface for one implementation, and two coordinating layers in a space. The seams that
are real: below, a harness that speaks `coordinate` (bosun proves it; FirstMate does not, it runs
inside a harness); above, a client over the CLI and RPC (Orca); beside, its own project using
anfs's doors, packages and skills (figure Q4); and its tasks, through lamb's task backends
(Paperclip's issues, tasks-axi). The consumers' glossary already has "agent orchestrator" with
FirstMate, Paperclip and Orca as examples (kernel 6fc2b07b).

**One declaration for every backend.** vsm's `meta.vsm.backend`, lamb's `meta.wim.backend`, agm's
`meta.harness` and `meta.session_host`, silo's `fgm.d` and dvm's undeclared tailnet are one
pattern: `meta.<tool>.<contract>` with `name`, `wraps` (the engine and its tested range), `speaks`
(contract versions and capabilities: figure Q5's shape) and `priority`; an executable adapter at
`~/.local/lib/<tool>.d/<package>/<contract>` (verbs, `--json`, exit 69 for what it does not do);
the choice in the consumer's record, else priority.

**Plug first**: lamb's task backends, the headless harness adapters (anfs-t1eky, anfs-6g8un item
13: runtime's Go table of four harnesses, the largest layering debt), and one secrets contract for
core (anfs-6g8un item 10, silo Q4: three shapes today).

**Where code and decisions disagree** (research 2): runtime names four harnesses; agm and wsm
default to claude; three secrets shapes; four declaration shapes; pmm's two engines re-chosen in
about 14 files; ansible's provisioner named and absent; Headscale decided and not built; chorus 17
and FORMAT 6 still in the text; haven's stale Q12 marker.

**Follow-ups proposed** (filed after the answers: the log of 2026-12-28 names them):

- plan, toolkit-api: the one declaration shape (Q7, Q8): `meta.agm.harness`, `meta.agm.session_host`,
  dvm's tailnet declared, `speaks` replacing `contracts`, vsm's adapter an executable, a
  conformance helper with a fake adapter in core's test helpers, and a validate row that a declared
  adapter is there. One job, no shims.
- task, agents: `coordinate` written down and versioned (Q13), with figure Q5.
- idea, agents: bus bridges, one package per foreign bus, Kafka first when an organisation asks (Q10).
- task, pmm: the hypervisor seam, a driver per engine inside pmm, at its next change (Q17).
- bug, pmm: the ansible provisioner the pmm-images skill names and nothing ships (research 2, item 6).
- task, platform: the rule in kernel docs (`docs/architecture/`, a page "what anfs owns, wraps and
  plugs" with the built rows of the table) and kernel AGENTS.md's layering rules (Q19).
- the words to a domain-modeling session, with lamb Q4 and Q13 (Q18).

Existing items carry the rest: lamb, anfs-t1eky, anfs-6g8un, silo, sprinkle's step 3, diner, bosun.

**Needs the person:** the words round beside this item (its questions file's Q1-Q11, asked
2026-12-28: own, wrap, plug, plug by protocol, bridge, contract and adapter for consumers, the
scoped backends, and lamb Q4 and Q13's native items and task backend), to domain-modeling. Its
numbers are the file's; the prose's Q1-Q19 below are answered.

Asked (answered below):

**Decided** (the person, 2026-12-28): y all, with four amendments made before answering (the log's
line of the same day): Q8's adapters at `~/.local/lib/anfs/tools/<tool>/<contract>/<package>`, the
root `ANFS_LIB_HOME` and a `lib.tools` row in the paths register, `<tool>.d` gone (a relink, one
migrate step); Q14's third, core's secrets contract, moves to sardine (anfs-ftkl4) in fleet;
Q16 kept in view there; Q18's backend always scoped (task backend, secrets backend), never bare.

The rule

1. The three relations are anfs's rule for everything it stands on: own, wrap, plug (and plug by
   protocol), each tool's README saying which, the table in the research the first record of it.
   Rec: yes.
2. Plug only when a second implementation is real (a project, an organisation, a partner, or a
   strategy you have stated, as lamb's) and the engines differ in code, not settings; otherwise
   wrap. This replaces chorus 17 and FORMAT 6's "until a project adopts" (lamb Q10's reversal, with
   the partner and the strategy added). Rec: yes.
3. A contract is written with its first adapter and settled when the second exists (bosun Q9's rule,
   for every contract), with a conformance suite and a fake. Rec: yes.
4. A contract is the union with capabilities, never the intersection; what a backend lacks the
   fronting tool keeps once in anfs's own store, and what neither can do is reported unsupported,
   never imitated (vsm D11 and lamb Q2-Q3 as one rule). Rec: yes.
5. One tool fronts each contract and every consumer asks it, never a backend (vsm, agm, wim).
   Rec: yes.
6. An open protocol is preferred to a package contract wherever one exists (OTLP, CloudEvents and
   its bindings, JSON-RPC and OpenRPC, Web Push, MCP, git and Markdown, compose files). Rec: yes.
7. One declaration shape for every backend: `meta.<tool>.<contract>` with `name`, `wraps`,
   `speaks` (versions and capabilities) and `priority`; the choice in the consumer's record, else
   priority; `meta.harness` and `meta.session_host` move under `meta.agm`, dvm's tailnet gains its
   declaration, in one job with no shims. Rec: yes.
8. An adapter is an executable with verbs (`--json`, exit 69 for a verb it does not do) at
   `~/.local/lib/<tool>.d/<package>/<contract>`, as agm's adapters, dvm's tailnet and pmm's
   provisioners are; vsm's sourced functions move to it. Rec: yes.
9. A wrap keeps a seam (the engine reached from one module, its types out of anfs's interfaces),
   done at the next touch, never as a job of its own or a contract with one implementation.
   Rec: yes.

The bus

10. NATS stays the one transport inside anfs (a wrap, as anfs-3cvx and sprinkle D1 decided); an
    organisation's own bus is met by a bridge package per foreign bus, through CloudEvents'
    bindings, the bridge attesting the actor (SPEC §4), events crossing and KV state never; built
    when an organisation asks. Rec: yes.
11. Agents and tools never hold a bus client: they write the spool and anfsd ships it (SPEC §6),
    written as a rule, so a bridge or a change of transport touches anfsd, the ui's reader, `anfs
    bus` and `kv.sh` only. Rec: yes.

The orchestrator layer

12. anfs's coordinating layer (agm, the space's coordinator, anfsd's dispatch) is owned, not a
    backend contract; an outside orchestrator meets anfs below as a harness that speaks
    `coordinate`, above as a client over the CLI and RPC (Orca), beside in its own project
    (FirstMate: figure Q3, Q4), and through lamb's task backends for its tasks. Rec: yes.
13. `coordinate` is written down and versioned (what holding a space's coordinator means: the
    lease, listening, answering messages, working in agm's jobs), in figure Q5's shape, so any
    orchestrator could meet it. Rec: yes.

Priorities

14. Plug now: lamb's task backends, the headless harness adapters (anfs-t1eky, anfs-6g8un item
    13), one secrets contract for core; model providers (bosun) and the forge (silo, GitHub's
    adapter only) on their items; the rest when a project, an organisation or a partner asks.
    Rec: yes.
15. Never plugged, on purpose: the contracts themselves, the language floor, git, the documents'
    format (Quire's documents stay git and Markdown, lamb plugs items only), the container engine
    (no Docker or Kubernetes engine in pcm), ppm's package managers. Rec: yes.
16. Core's secrets: one contract for every core tool (silo Q4's one setting), a command with `get
    NAME` and `exec -- CMD` and exit codes for not found and locked: a) a discovered adapter,
    `~/.local/lib/anfs.d/<package>/secret` (anfs-6g8un item 10), `ANFS_SECRETS_CMD` the machine's
    override; b) the setting alone, `ANFS_SECRETS_CMD` for every tool. Rec: a (core discovers,
    never names; tsm's own setting goes either way).
17. pmm's hypervisors get a seam inside pmm (a driver per engine, chosen once), not backend
    packages, until a third engine is asked for (Proxmox, a cloud's VMs). Rec: yes.

The words and the record

18. To domain-modeling, settled there, with lamb Q4 and Q13: own, wrap, plug, plug by protocol,
    bridge, and whether "backend" is a kind of the glossary's adapter (one that stores or runs for
    the fronting tool) or a word of its own; "agent orchestrator" is in the consumers' glossary
    already and needs nothing. Rec: yes.
19. The rule and the table's built rows go into kernel's docs (`docs/architecture/`) and AGENTS.md's
    layering rules once answered, and the follow-ups above are filed. Rec: yes.

## Log

### 2026-12-28

- Q19 done: kernel 81270562 (job silver-rule, ff-merged, removed): docs/architecture/own-wrap-plug.md (the four relations and the bridge, the tests, the declaration and adapter path as amended, the bus, agent orchestrators, the diagram, the table's built rows; in docs/README.md) and a block in AGENTS.md's layering. Follow-ups filed: weasel (anfs-3bcqh, Q8's move to ~/.local/lib/anfs/tools/<tool>, ANFS_LIB_HOME, lib.tools), roadway (anfs-1tf4r, the one declaration, after weasel), lookout (anfs-knykc, coordinate written down), duck (anfs-4ypry, bus bridges, idea), raccoon (anfs-1n1n1, pmm's hypervisor seam), herald (anfs-2vms6, each README says own, wrap or plug: Q1). Held elsewhere: the ansible provisioner is cello's (anfs-xau0); FORMAT 6's "until a project adopts" (Q2) is lamb's Q10; the headless harness adapters anfs-t1eky and anfs-6g8un item 13; core's secrets contract and Q16 on sardine (anfs-ftkl4, a line added). Q18's words asked beside this item (Q1-Q11 of its questions file), none settled.
- The person on Q8, Q14 and Q18 (2026-12-28, before answering): Q8's adapter path is scoped under anfs, as data is: ~/.local/lib/anfs/tools/<tool>/..., with an ANFS_ variable for its root and a row in the paths register (today ~/.local/lib is flat, <tool> and <tool>.d beside other software's, and outside the register); <tool>.d goes. Q14's third (core's secrets contract) moves to sardine (anfs-ftkl4) in fleet; Q16 with it. Q18: backend is always scoped in the glossaries (task backend, secrets backend), never bare, as store, kind and state are.
- Reviewed (read only, nothing changed in code): the layers and each tool's place with a diagram, the own/wrap/plug rule and its tests, one declaration shape for backends, the bus (NATS inside, bridges at the edge), the orchestrator layer (owned; FirstMate beside), 34 candidates tabled; Q1-19 for the person
