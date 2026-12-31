---
type: unit
id: agents
objective: "Agents are first-class actors in anfs, not only its callers. A space is where they work; every space gets an identity, a durable event log, and later dispatch, inboxes and approvals, offered to every layer built on anfs"
state: active
---

> **Not moved (2026-12-15's plan, undone by anfs-1msga and anfs-1cmao):** dispatch (02b), the inbox and
> approvals (04) and the coordinator (06) stay anfsd's and agm's; the event log, NATS, anfsd's
> shipper, recorder and podman follower, the spec (05) and space ids stay anfs's mechanisms
> (principle 9). wsm stops writing a space's `.claude/settings.json`.

The direction, the decisions and the principles are in [AGENT-NATIVE.md](../AGENT-NATIVE.md),
including "Beyond the dev host". They bind every plan here. In short: anfs is agent-compatible
today (`--json`, `-y`, skills, `anfs work`); agent native means the toolkit gives agents their
primitives (work items, events, identity and an inbox, dispatch, grants, supervision), scoped by
space and offered to the spaces built on anfs (cnfs, RWS, LGAT). The first client is the report
pipeline that ran by hand seven times on 2026-10-22/23; the second is anfs-ui.

Ahead of setup and deploy, which are redesigned around spaces as agent homes.

## Plans

| Plan | What |
| --- | --- |
| `01-events` | Space ids (`id:` in `space.yml`, `wsm show`); `lib/anfs/events.sh`: `anfs_emit`, one JSONL file per space id and month in STATE, each line one CloudEvent (1.0, structured JSON, our profile: UUIDv7 ids, `io.anfs.<noun>.<verb>` types, the `actor`/`actorspace`/`actorrole`/`spacepath` extensions); `wsm events ls` and `anfs events ls` with filters, `-f` and `--once`; `anfs report` emits `report.filed` and `report.closed`. [Plan](../items/anfs-fg1v-events.md) |
| `02-daemon` | The bus is **NATS with JetStream**, native on the host; 01's JSONL files are its spool (emitting never blocks or fails) and the complete, greppable record. Four plans, each merged alone ([index](../items/anfs-6gjf-daemon.md)): **[02a](../items/anfs-syxu-bus.md)** `core/nats` (pinned nats-server and nats, `127.0.0.1:47222`, users, JetStream in STATE, launchd / systemd `--user`), `core/anfsd` with the shipper (spool to stream `ANFS`, subjects `anfs.<space id>.<noun>.<verb>`, to become `anfs.<scope>.<layer>.<noun>.<verb>` in 05b, exactly once by event id, resuming from cursors), `anfs bus`, the runtime repo with CI and pinned releases; `report wait` on events. **[02b](../items/anfs-ahq1-dispatch.md)** `access:`, `agents:` and `dispatch:` in `space.yml`; the dispatcher and supervisor (`run.*` events, A2A's task states), `anfs agents`; the report as a view (records in STATE, ids unique per space, BACKLOG.md rendered by the bus); anfs-dev's rules start the maintainer in a job on `report.filed`. **[02c](../items/anfs-eunu-podman.md)** `podman events` into `container.*` and `pod.*`. **[02d](../items/anfs-g47v-safe.md)** safe to turn on dispatch: a spool per run (`runs/<id>/events/`, anfsd stamps the actor, `actorclaimed`), an env allow-list, settings isolation, `queue`/`rate` hold runs (`overflow:`, `hold:`, `anfs agents redispatch`), `dispatcher: anfsd\|none`; planned 2026-10-24 after AGENT-NATIVE-REVIEW.md. `events ls` keeps reading the files |
| `03-ui` | anfs-ui on events and `podman events`, its polling a slow reconcile: the person's first acceptance test of the bus |
| `04-inbox` | Approvals as events (`approval.requested` → `.given` / `.refused` / `.expired`, then `.done` / `.failed`; the step, `merge`, `install`, `push` or `policy`, is data), tied to the run (`run.auth-required` while it waits, A2A). A rule's `land:` names the steps after a run with commits, `verify:` a check first; **anfsd performs a given step** with the fixed commands shown in the request (`merge --ff-only` of the approved shas, `ppm install` of the changed packages, `push`), and closes the report. `anfs inbox` (ls, show, approve, refuse, request; `--json`), addressed to the person. Per-space `approvals:` (`person` or `auto`) is in force only once the person accepts it at a terminal (anfsd keeps the accepted policy in STATE), so no agent changes its own; a merge touching a `space.yml` is always the person's. Two plans: 04a (CLI, anfsd), 04b (the ui's inbox panel, answering through its write grant). [Plan](../items/anfs-yaem-inbox.md); open questions answered 2026-10-24 (as recommended) |
| `05-spec` | Our CloudEvents profile as a standalone, language-neutral spec in a new public repo (`anfs-io/events`, tagged `v1.0.0`): the event (01's table tightened: `time`, `datacontenttype`, `data` required, no `null`, an actor pattern, 4096 bytes everywhere), type namespaces per organisation (`io.anfs`, `io.cnfs`, `io.lgat`) and the short type, NATS structured mode on `anfs.<scope>.<layer>.<noun>.<verb>` (the type without `io.`, one shape for every layer, anfs included; decided 2026-10-24: the dev stream is recreated), the spool contract for any language, at-least-once with dedup by id and derived ids, layer extensions (lgat's `commitment`), `anfsv` rules; examples (valid and invalid) with a manifest, a JSON Schema, `anfsd validate` and `anfs events validate`. Two slices: 05a the spec repo, 05b runtime and core conform (24 gaps). What cnfs's S9 gem and lgat's indexer get. Open questions answered 2026-10-24. [Plan](../items/anfs-orrt-spec.md) |
| `06-coordinator` | A coordinator per space. The mechanism (06a): `wsm lease <role>` (`claim`, `renew`, `release`, `holder`, `list`; also `anfs space lease`), a lease per space id and role in STATE with a fencing claim id, the holder's pid and start time, a TTL renewed by the running listener (`listening` 90 s, `working` 2 h), takeable when expired even if the pid lives; `wsm listen` resumes from a cursor of byte offsets per month file, not id order (no gap between holders, late run and recorder lines included; at-least-once); renewals atomic (temp, fsync, rename) with back-off on failure, gathers a batch and exits; `events ls --cursor`, `--after` documented as id order; `lease.claimed`/`.released`/`.expired`. The Claude adapter (06b): policy `coordinator: claude\|none` in `space.yml`, wsm writes the space's `.claude/settings.json` (its first piece of settings ownership); SessionStart claims or names the holder, every prompt takes over a dead or expired lease, Stop and SessionStart arm the listener as `asyncRewake` hooks (no model rearming), SessionEnd releases; `ANFS_COORDINATOR=off`; dispatched runs never hold it; an inbox line in every session's prompt from anfsd's inbox summary. anfsd's OS notifications on `approval.requested` (06c), and the ui shows the holder. Planned 2026-10-24 for review. [Plan](../items/anfs-604g-coordinator.md) |

### Retiring today's improvisations

What the hand-run pipeline does now, and the plan that replaces it:

- The `grep` loop over `BACKLOG.md` in a session that watches for reports: a dispatch rule on
  `report.filed` (02b).
- "cnfs must SendMessage anfs-dev" (Claude Code's cross-session messages): the role's inbox
  (02, 04).
- `anfs report wait`'s git-ancestry polling: `wsm events ls -f --once --type report.closed
  --subject <id>` (01 adds the event route beside it; 02a makes `wait` follow `report.closed` and
  `source.updated` and removes the polling).
- `BACKLOG.md` stays, as a view: `ANFS_REPORT_TO` names the sink the bus renders reports into, from
  records in STATE with ids unique per space (02b).

## Not in 01

NATS, the daemon, subscriptions with cursors, dispatch, `access:`, approvals and `accepts:` are 02
and 04. 01 only writes the log and reads it, in the format 02 ships as is.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-ho9n](../items/anfs-ho9n-core-ui-s-default-host-port-9292-clashes.md) bug, ready: core/ui's default host port 9292 clashes with gemstash
- [anfs-f03d](../items/anfs-f03d-dispatch-on-end-to-end-budgets-a-pause.md) plan, ready: dispatch on, end to end: budgets, a pause flag, a breaker, TRACEPARENT, systemd units
- [anfs-1e99h](../items/anfs-1e99h-services-depend-on-infrastructure-only.md) plan, ready: Services depend on infrastructure only: agm and anfsd talk over the bus, not each other
- [anfs-l0jgc](../items/anfs-l0jgc-anfsd-s-hard-coded-tool-calls-become.md) plan, ready: anfsd's hard-coded tool calls become declared callbacks: lander, sink, post-merge, webhook sources
- [anfs-t1eky](../items/anfs-t1eky-runs-on-any-harness-anfsd-runs-declared.md) plan, ready: Runs on any harness: anfsd runs declared work; agm pairs each harness's adapter with herdr's host
- [anfs-shvh](../items/anfs-shvh-asks-between-spaces-then-decision.md) plan, draft: Asks between spaces, then decision dialogues
- [anfs-ug6j](../items/anfs-ug6j-verify-under-load.md) bug, draft: verify: under load
- [anfs-wh85](../items/anfs-wh85-runs-file-reports-by-event.md) idea, draft: Runs file reports by event
- [anfs-81u2](../items/anfs-81u2-the-base-and-the-stack-what-is-left.md) task, draft: The base and the `bus` stack: what is left
- [anfs-jn9z](../items/anfs-jn9z-core-anfsd-inbox-bats-the-toolkit-api.md) bug, draft: core anfsd inbox.bats: the toolkit API test fails on main
- [anfs-8qa9](../items/anfs-8qa9-what-to-take-from-swamp-club-evaluated.md) idea, draft: What to take from swamp-club (evaluated 2026-12-16)
- [anfs-m2a6](../items/anfs-m2a6-review-the-agent-workflow-end-to-end.md) plan, draft: Review: the agent workflow end to end (agm and the bus)
- [anfs-xfuc](../items/anfs-xfuc-always-on-agents-per-host-a-resident.md) plan, draft: Always-on agents per host: a resident daemon wakes headless runs; a lead reaches hosts over the bus
- [anfs-7vre](../items/anfs-7vre-anfsd-s-unavailable-reason-for-job-still.md) bug, draft: anfsd's unavailable reason for job: still names anfs-dev/dev
- [anfs-lj62](../items/anfs-lj62-an-llm-service-for-apps-and-agents-after.md) idea, draft: An LLM service for apps and agents (after anfs-f03d's budgets are proven)
- [anfs-aq89](../items/anfs-aq89-survey-the-chorus-named-agent-projects.md) plan, draft: Survey: the Chorus-named agent projects (and close kin) vs anfs and chorus
- [anfs-i7wc](../items/anfs-i7wc-the-sandbox-is-the-boundary-boxed.md) plan, draft: The sandbox is the boundary: boxed dispatched runs for every harness
- [anfs-l9vlw](../items/anfs-l9vlw-anfsd-validate-checks-the-severity.md) task, draft: anfsd validate checks the severity extension (event spec 1.4.0); anfsd's emitters set it
- [anfs-ici0c](../items/anfs-ici0c-organisations-in-anfs-spaces-as-the-tree.md) idea, draft: Organisations in anfs: spaces as the tree, docs stores, directives, coordinators and policy
- [anfs-mm0od](../items/anfs-mm0od-deferred-retroactive-policy-changes.md) idea, draft: Deferred: retroactive policy changes (redacting what was already readable)
- [anfs-jk4ju](../items/anfs-jk4ju-release-anfsd-v0-8-1-policy-approvals.md) task, draft: anfsd reads approvals: at the top of space.yml only: drop runtime@27565cf's policy.approvals
- [anfs-zzmqe](../items/anfs-zzmqe-a-second-human-co-creates-consultant-by.md) plan, draft: A second human co-creates: consultant by default, employee and trusted as presets
- [anfs-umsto](../items/anfs-umsto-harness-sign-in-detect-an-expiring.md) plan, draft: Harness sign-in: detect an expiring Claude Code login, sign in from the ui without a terminal
- [anfs-6g8un](../items/anfs-6g8un-layering-debts-where-core-names-stack-or.md) plan, draft: Layering debts: where core names stack or a harness, each with the core contract and stack adapter
- [anfs-xqfz8](../items/anfs-xqfz8-release-anfsd-v0-10-0-and-move-core.md) task, draft: Release anfsd v0.10.0 and move core/anfsd's pin; then anfs-dev's notify: person rules
- [anfs-b5z1z](../items/anfs-b5z1z-owner-agents-per-space-the-ui-talks-to-a.md) plan, draft: A coordinator per space: the ui talks to it over the bus, a button starts one
- [anfs-3ykjw](../items/anfs-3ykjw-the-human-seam-an-agent-native.md) idea, draft: The human seam: an agent-native department working with departments still at human speed
- [anfs-pz4sy](../items/anfs-pz4sy-integration-tiers-a-person-and-a-device.md) idea, draft: Integration tiers: a person and a host into an anfs organisation, from portal guest to operator
- [anfs-6kaf3](../items/anfs-6kaf3-evaluate-jumpcloud-vs-dvm-the-device.md) idea, draft: Evaluate: JumpCloud vs dvm, the device manager (lift, gaps): what fits a small git-backed toolkit
- [anfs-u8krt](../items/anfs-u8krt-dvm-0-1-devices-join-a-hub-for-named.md) plan, draft: dvm 0.1: leaves join a hub for named spaces: invite, join, approve, with git and public keys only
- [anfs-zu0n9](../items/anfs-zu0n9-policy-enforced-in-each-agent-harness.md) plan, draft: Policy enforced in each harness: anfsd applies the merged policy per harness
- [anfs-ccw7p](../items/anfs-ccw7p-evaluate-security-audit-skills-for-the.md) plan, draft: Evaluate: security-audit skills for the policy branch (anfs-m1y4f), psm vs the web
- [anfs-bk802](../items/anfs-bk802-psm-search-find-skills-with-their.md) plan, draft: psm search: find skills with their descriptions, repo facts and audits; and psm's ui plugin
- [anfs-r43pk](../items/anfs-r43pk-a-space-governs-its-own-repositories-a.md) bug, draft: A space governs its own repositories: a subspace's guard is delegated to its own space.yml
- [anfs-ne9ln](../items/anfs-ne9ln-a-help-sweep-ran-a-bare-agm-resume-a.md) bug, draft: A help sweep ran a bare agm resume: a command that changes the machine ran without asking
- [anfs-ip65w](../items/anfs-ip65w-anfsd-in-production-what-limits-it-scale.md) task, draft: anfsd in production: what limits it (scale, security, operations) and the items to make it ready
- [anfs-30w1u](../items/anfs-30w1u-anfsd-reads-each-space-s-own-approvals.md) bug, draft: anfsd reads each space's own approvals only: inherit them, tightening only, as the policy rule says
- [anfs-3x19l](../items/anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.md) task, draft: Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet
- [anfs-2aubg](../items/anfs-2aubg-anfs-event-ls-in-go-a-million-lines-in.md) plan, draft: anfs event ls in Go: a million lines in seconds, and -f --once without reading the month first
- [anfs-hau7f](../items/anfs-hau7f-the-shipper-drains-a-backlog-at-one.md) bug, draft: The shipper drains a backlog at one scope's rate: batches taken fairly across scopes
- [anfs-mxs1l](../items/anfs-mxs1l-backup-and-restore-of-a-host-s-anfs.md) plan, draft: Backup and restore of a host's anfs state: the log, anfsd's records, the bus's users; a drill
- [anfs-n6t6q](../items/anfs-n6t6q-audit-an-off-host-append-only-copy-of.md) plan, draft: Audit: an off-host, append-only copy of each host's event log; a rewritten month file detected
- [anfs-nbnay](../items/anfs-nbnay-event-log-retention-month-files-archived.md) plan, draft: Event log retention: month files archived past a window, runs/ and anfsd's records pruned (F8)
- [anfs-udzpy](../items/anfs-udzpy-the-bus-s-words-glossaries-how-the-parts.md) task, draft: The bus's words: glossaries, How the parts talk, and the renames they ask for
- [anfs-591ku](../items/anfs-591ku-agm-work-merge-fast-forward-a-job-into.md) task, draft: agm work merge: fast-forward a job into its sources' main, checked, with source.updated
- [anfs-iwpr3](../items/anfs-iwpr3-the-inbox-and-approvals-in-agm-requests.md) plan, draft: The inbox and approvals in agm: requests by the tools, performed by the CLI that answers
- [anfs-0y7yr](../items/anfs-0y7yr-anfsd-without-event-runs-the-run.md) plan, draft: anfsd without event runs: the run supervisor, outcomes, landing and harnesses removed
- [anfs-9h15d](../items/anfs-9h15d-handlers-on-the-bus-a-package-declares.md) plan, draft: Handlers on the bus: a package declares the events or clock it takes; anfsd runs its command
- [anfs-fz216](../items/anfs-fz216-the-anfs-space-s-report-flow-on-the.md) task, draft: The anfs space's report flow on the coordinator: fix rules, maintainer, prompts/, post_merge removed
- [anfs-rbutu](../items/anfs-rbutu-fenced-headless-work-through-agm-a-job-s.md) idea, draft: Fenced headless work through agm: a job's agent in the adapter's turn, the 02d fence kept
- [anfs-tu6kr](../items/anfs-tu6kr-messages-between-spaces-addressed-to-a.md) plan, draft: Messages between spaces: addressed to a space's coordinator, routed by package; a bug one type
- [anfs-72pd1](../items/anfs-72pd1-anfsd-s-and-nats-s-state-read-around.md) plan, draft: anfsd's and nats's state read around them: agm, wsm, anfs bug, anfs-bus, the ui, a hook
- [anfs-wro23](../items/anfs-wro23-glossary-review-coordinator-harness.md) task, draft: Glossary review: coordinator, harness, agent, capability, role and the other agents' words
- [anfs-97sld](../items/anfs-97sld-runs-through-herdr-can-reach-herdr-core.md) bug, draft: Runs through herdr can reach herdr-core's socket: no HC_* in a run, the socket among its secrets
- [anfs-qddyy](../items/anfs-qddyy-run-profiles-a-space-declares-what-a-run.md) plan, draft: Run profiles: a space declares what a run may use; a run starts with one, picked never invented
- [anfs-qhu8q](../items/anfs-qhu8q-evaluate-chat-as-a-first-class-client-of.md) plan, draft: Evaluate: chat as a first-class client of the anfs Studio (Slack, Teams, Google Chat and others)
- [anfs-y4jla](../items/anfs-y4jla-evaluate-paperclip-vs-anfs-changelog.md) idea, draft: Evaluate: Paperclip vs anfs (changelog, approach, audience, extensions): a peer, lift its mechanisms
- [anfs-mto2l](../items/anfs-mto2l-durable-objects-and-workerd-the-single.md) idea, draft: Durable Objects and workerd: the single-owner pattern for anfsd, the product only at the edge
- [anfs-7qwxj](../items/anfs-7qwxj-security-documents-the-tiers-grants-and.md) plan, draft: Security documents: the tiers, grants and trust, a consumers' page and a developers' standard
- [anfs-gdrxe](../items/anfs-gdrxe-review-the-four-open-security-designs.md) task, draft: Review the four open security designs with eclipse, at the keyboard
- [anfs-knykc](../items/anfs-knykc-coordinate-written-down-and-versioned.md) task, draft: coordinate written down and versioned: what holding a space's coordinator means
- [anfs-4ypry](../items/anfs-4ypry-bus-bridges-a-package-per-foreign-bus.md) idea, draft: Bus bridges: a package per foreign bus (Kafka first) through CloudEvents' bindings, events only
- [anfs-fk39q](../items/anfs-fk39q-skills-every-agent-gets-an-anfs-umbrella.md) plan, draft: Skills every agent gets: an anfs umbrella, kinds and working tools, at the machine level
- [anfs-s1y2f](../items/anfs-s1y2f-pim-blueprints-feedback-from-cnfs-server.md) task, draft: pim-blueprints feedback from cnfs/server on AWS: 11 points (data: replaced, state credentials)
- [anfs-pnvwt](../items/anfs-pnvwt-several-people-on-one-host-each-their.md) plan, draft: Several people on one host: each their own Claude subscription, agent and Remote Control
- [anfs-dh0fz](../items/anfs-dh0fz-a-coordinator-has-a-role-and-a-name-a.md) plan, draft: A coordinator has a role and a name: a seat held by an agent, messages addressed by role
- [anfs-ecylx](../items/anfs-ecylx-a-launched-opencode-hangs-fnox-s-wrap.md) bug, draft: A launched OpenCode hangs: fnox's wrap blocks on the secrets backend, unseen by a remote person
- [anfs-pdky2](../items/anfs-pdky2-agm-guard-s-cache-can-miss-a-change-made.md) bug, draft: agm guard's cache can miss a change made while it is rebuilt (nurse's race)
- [anfs-fg1v](../items/anfs-fg1v-events.md) plan, done: events: space ids, the log, `events ls`, and the report's events
- [anfs-6gjf](../items/anfs-6gjf-daemon.md) plan, done: the daemon: NATS, the shipper, dispatch, supervision (index)
- [anfs-ahq1](../items/anfs-ahq1-dispatch.md) plan, done: dispatch, supervision, `access:`, and the report as a view
- [anfs-eunu](../items/anfs-eunu-podman.md) plan, done: `podman events` into the bus
- [anfs-syxu](../items/anfs-syxu-bus.md) plan, done: the bus: core/nats, the shipper, `anfs bus`
- [anfs-0xhf](../items/anfs-0xhf-stack-go.md) plan, done: Log: agents/00-stack-go
- [anfs-ghqz](../items/anfs-ghqz-ui.md) plan, done: anfs-ui on the bus
- [anfs-yaem](../items/anfs-yaem-inbox.md) plan, done: the inbox: approvals as events, `anfs inbox`, per-space `approvals:`
- [anfs-orrt](../items/anfs-orrt-spec.md) plan, done: the spec: our CloudEvents 1.0 profile, standalone, with conformance
- [anfs-g47v](../items/anfs-g47v-safe.md) plan, done: safe to turn on dispatch
- [anfs-604g](../items/anfs-604g-coordinator.md) plan, done: a coordinator per space: `wsm lease`, `wsm listen`, Claude hooks, notifications
- [anfs-5nld](../items/anfs-5nld-are-os-notifications-worth-it.md) idea, done: Are OS notifications worth it?
- [anfs-5yyp](../items/anfs-5yyp-anfs-agents-show-prints-yq-default.md) bug, done: anfs agents show prints yq 'default output is now auto' warnings
- [anfs-83wb](../items/anfs-83wb-bare-anfs-inbox-prints-nothing-and-exits.md) bug, done: bare 'anfs inbox' prints nothing and exits 0
- [anfs-dxxz](../items/anfs-dxxz-every-run-s-outcome-is-handled-and-the.md) plan, done: Every run's outcome is handled, and the person is not the bottleneck
- [anfs-08pp](../items/anfs-08pp-global.md) plan, done: the coordinator's hooks in the user's Claude settings
- [anfs-b1fp](../items/anfs-b1fp-the-ui-explains-itself-status-help.md) plan, done: The ui explains itself: status help, package descriptions, packages grouped by source
- [anfs-ig07](../items/anfs-ig07-the-claude-code-adapter-moves-to-stack.md) plan, done: The Claude Code adapter moves to stack/claude
- [anfs-4tt7](../items/anfs-4tt7-anfs-enabled-none-per-space-one-default.md) plan, done: `anfs: enabled|none` per space, one default for the machine
- [anfs-hqzm](../items/anfs-hqzm-the-claude-code-adapter-to-wsm-d-claude.md) plan, done: The Claude Code adapter to `wsm.d/claude`, `ANFS_ENABLED` to wsm as `WSM_ANFS`
- [anfs-jlep](../items/anfs-jlep-local-lib-tool-d-where-packages-extend-a.md) plan, done: `~/.local/lib/<tool>.d/`, where packages extend a tool
- [anfs-lfmr](../items/anfs-lfmr-stale-bats-on-core-main-anfsd-bats-pins.md) bug, done: Stale bats on core main: anfsd.bats pins v0.5.0, settings.bats undocumented settings
- [anfs-3cvx](../items/anfs-3cvx-survey-off-the-shelf-agent-message-bus.md) plan, done: Survey: off-the-shelf agent message-bus frameworks; adopt, or lift best practices
- [anfs-9gzap](../items/anfs-9gzap-cc-remembers-its-claude-code-session-per.md) task, done: cc remembers its Claude Code session per shell: cc-resume with no argument resumes it
- [anfs-t7toz](../items/anfs-t7toz-anfsd-s-report-sink-commits-with-chorus.md) bug, done: anfsd's report sink commits with Chorus-Item:, which dsm does not read: Dsm-Item:
- [anfs-7ojcd](../items/anfs-7ojcd-runtime-follow-anfs-25m4x-org-name-keys.md) bug, done: runtime: follow anfs-25m4x (org/name keys, sources by label, anfs source update)
- [anfs-k3ehi](../items/anfs-k3ehi-the-coordinator-fixes-bug-reports-its.md) task, done: The coordinator fixes bug reports: its tools, its instructions, the bug-fix skill's brief
- [anfs-5biq8](../items/anfs-5biq8-retire-roles-one-coordinator-per-space.md) task, done: Retire roles: one coordinator per space (definitions, agm.agents, per-role leases and commands)
- [anfs-vbp1v](../items/anfs-vbp1v-people-and-roles-as-records-in-a-source.md) plan, dropped: People and roles as records in a source, so who decided and who answered is first-class
- [anfs-m1y4f](../items/anfs-m1y4f-policy-what-agents-may-do-at-four-layers.md) plan, dropped: Policy: what agents may do, at four layers (kernel, machine, organisation, space), with tests
<!-- /dsm:items -->
