---
type: item
id: anfs-6g8un
title: "Layering debts: where core names stack or a harness, each with the core contract and stack adapter"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [opening-night]
name: footpath
created_at: "2026-12-20T08:52:56+08:00"
refs: [anfs-umsto, anfs-hgiui, anfs-0l2b, anfs-2erw]
generated: {by: claude-code, at: "2026-12-20T08:47:29+08:00"}
---

# Layering debts: where core names stack or a harness, each with the core contract and stack adapter

The rule (the person, 2026-12-20): **core never calls or names anything in stack, and core knows
no specific agent.** Harnesses (Claude Code, OpenCode, Pi, herdr, Firstmate, Codex...) and stack
tools (cim, ctm, tsm, vsm, fnox...) are stack's. Core defines contracts (events, file
formats, extension points such as the ui's plugins, rpc's declared verbs); stack provides the
adapters core discovers. Stack may use core, never the reverse. Written down in core AGENTS.md
("Layering", at the top), stack AGENTS.md (its opening) and AGENT-NATIVE.md principle 3.

**Why it was forgotten.** AGENT-NATIVE.md principle 3 "Harness-agnostic" was read as "core
supports every harness", so anfsd (runtime, pinned by core/anfsd) grew per-harness code
(`go/internal/harness/claude.go`, `opencode.go`, `pi.go`, `antigravity.go`), wsm's coordinator
hard-codes `claude`, and the next design (anfs-umsto, now paused for this reason) followed that
precedent. The only written rule was narrow (core AGENTS.md: "core can name no stack/ definition",
for stacks), and only system.bats checked that one case.

**The ratchet.** core's `tests/layering.sh` (with `tests/layering.bats`) fails when a tracked
non-doc file names a stack package, stack, stack executable or harness (whole words, any case:
the stack checkout's names plus fixed harness and stack-tool lists; git, ssh, ruby and the like
ignored, as software core runs). Skipped: `*.md`, the ui's vendored JS, the vendored copy of
anfs-io/events' conformance examples. The debts below are `.layering-allow` lines in core (301
file:term lines: 116 in code and comments, 185 in tests) and runtime (63: 27 code, 36 tests), each
naming this item (or anfs-0l2b, anfs-hgiui); only a new name fails. Paying a debt is deleting its
lines (the check lists the stale ones). It now runs at commit (anfs-dev@3b2a979, core@0807483):
anfs-dev's `packages/dev` pre-commit runs core's `tests/layering.sh --cached` on the staged files
in any repo with a `.layering-allow` at its root (core, runtime) and refuses a new name (about
0.35s); `git config anfs.layering` refuse (default) | warn | off. Live once dev 0.4.0's hooks are
installed on a host (`ppm install anfs-dev/dev`).

## The debts, smallest first

Each: where, the contract core should define, where the adapter goes.

1. **Comments, help examples and messages that use a stack tool as the example** (most of core's
   116 non-test lines): the ui's comments naming `chorus` as "the plugin" (facets, filter_sidebar,
   list_page, layout, plugin, plugin_sections, markdown, events.rb, container.yml, bin/plugin-spec),
   cim, ventoy, ovm, tsm, fnox, solana (`lgat/solana`) in lib comments (cli.sh, iso.sh, pins.sh,
   callbacks.sh, mask.sh, paths.sh, tool.sh, sources.sh, pmm's sources/topics/commands),
   `ppm --example "... herdr"`, `--meta vsm.backend`, psm's example.yml (`stack/chorus`), the `chorus`
   stack's decision-20 notes in stacks.sh, install.sh, system/stack.yml, pcm packages.sh, nats
   bus.sh, lease.sh's and config.sh's harness examples, `anfs`'s rpc comment (`tool: chorus`).
   Contract: none needed; reword to a neutral example (`acme/tool`, "a plugin", "a package's
   tool"). Two are false positives to reword anyway: qemu.sh's "Raspberry Pi", install.sh's
   GitHub `ssh-key-fingerprints` URL.
2. **Test sample data named after stack packages**: ppm's list, manifest, names, dirs, upgrade,
   software, categories tests (`stack/nvim`, `stack/1password`, `obsidian`, `ghostty`, `herdr`,
   `claude` as a package), anfs's work.bats (stack's executables), gum.bats, stacks.bats,
   callbacks.bats, conf.bats, wsm's install/manage, pmm's solana. Contract: none; neutral names
   (`acme/widget`).
3. **report.sh writes into a document store** (and report.bats): already folded into anfs-hgiui
   as anfs-0l2b and anfs-2erw. Contract: the report sink writes a dsm item (core); dsm reads
   it. Runtime's `internal/sink` and `notify.go` (the `Chorus-Item` trailer, "a chorus project",
   `chorus-notify`) go with it: allowlisted under anfs-hgiui.
4. **anfs-work's `.claude/.cc-writes`** (`JOB_SCRATCH`, anfs-u4nx). Contract: a harness package
   declares its scratch paths, `meta.agent.scratch: [.claude/.cc-writes]`; anfs-work reads them
   with `ppm list --meta agent.scratch`. Adapter: stack/claude's package.yml.
5. **events.sh's actor detection via `CLAUDECODE`** (`claude:<8 of CLAUDE_CODE_SESSION_ID>`, and
   its tests: events, interaction, isolation, inbox.bats). Contract: core reads only `ANFS_ACTOR`
   (and `AI_AGENT`'s generic form); a harness's session-start adapter exports `ANFS_ACTOR`.
   Adapter: stack/claude's wsm.d hook (session-start) sets it; or a `meta.agent.actor_env`
   declaration (`{var: CLAUDE_CODE_SESSION_ID, when: CLAUDECODE=1}`) core evaluates generically.
6. **Test isolation `unset ... "${!CLAUDE@}"`** in 75 bats files (and helper.bash files), the
   reason "claude" is in almost every test's allowlist line. Contract: one core test helper
   (`anfs_test_clean_env`, lib or a tests/helper) that unsets what installed harness packages
   declare (`meta.agent.env: [CLAUDE*, CLAUDECODE]`) plus ANFS_*; the tests call it. Adapter:
   each harness package's declaration. Depends on 5 (the actor no longer read from CLAUDE*).
7. **skill.sh's harness table** (`anfs_skill_display`/`anfs_skill_id`: claude-code, opencode, pi,
   hermes-agent, antigravity; `anfs_skill_universal` opencode|pi), used by psm and wsm, and psm's
   and wsm's `.claude/skills`, `.pi/agent` comments. Contract: `meta.agent: {id, name,
   universal}` beside the existing `meta.skills`, read with `ppm list --meta`. Adapter: each harness
   package's package.yml (stack/claude, opencode, pi, hermes, antigravity).
8. **wsm's coordinator hard-codes `claude`**: space.schema.yml (`default: claude`, `enum: [claude,
   none]`), wsm's coordinator policy parser and `REPLY="claude $CO_ARM"`, `--kind` help (claude,
   herdr, firstmate), coordinator.bats. Contract: `coordinator: <harness id>|none`, the ids
   being the installed packages' `meta.agent.id` that declare a coordinator adapter
   (`meta.agent.coordinator: true`); default none, or the one installed harness that has one.
   Adapter: stack/claude's wsm.d hook, unchanged. Needs a migration note for spaces whose
   space.yml relies on the default (cnfs's: an item for cnfs, never an edit there).
9. **The ui**: `Anfs::Tailnet` runs `tsm serve list` (tailnet.rb, phone.rb's "install tsm"
   message, app.rb), coordinators.rb and space_filters.rb parse `claude:<id>` holders in comments
   and specs. Contract: the ui asks the toolkit API for a declared capability (a package declares
   `meta.rpc.provides: {serve.list: [tsm, serve, list, --json]}`), not a tool name; holders are
   opaque `<kind>:<id>`. Adapter: stack/tailscale declares it; or a ui plugin of its own (System's
   "Open on phone" card).
10. **Secrets in core: fnox, vsm, 1Password** (nats bus.sh, anfs-bus, nats.env, pcm's
    edges.sh, edges/cloudflare-tunnel, run.sh, runtime.sh, topics.sh, ppm packages.sh's
    `meta.fnox.wrap` comment, onboard.sh, stacks/onboard-full). Core runs `fnox get` and `fnox
    exec`, and tells the person `vsm secret add` and "1Password locked". Contract: core's secret
    read and command wrap through a provider extension (`~/.local/lib/anfs.d/<package>/secret`:
    get NAME, exec -- CMD, with exit codes for not found and locked), its messages generic ("the
    secrets provider could not read X: locked?"). Adapter: stack/fnox (and stack/vsm for the "how
    to add it" hint). `stacks/onboard-full` (core naming `stack/git`, `stack/ssh`, `stack/vsm`)
    moves to stack's stacks/, which also clears the old narrow rule's second violation.
11. **pmm names `stack/pmm-installers`** in its "no installer" error and topics. Contract exists
    (`$PMM_CONFIG_HOME/installers/<kind>`, `pmm.d`); the message says "a package that provides
    the <kind> installer" (`ppm list --meta pmm.installers` if declared).
12. **core/anfsd's bash side**: anfsd.env's `ANFSD_CLAUDE_BARE`, anfs-agents' "claude's stream
    rendered" and TOOLS help, anfs-bus's `antigravity`/`agy` PATH check, agents.bats, bus.bats.
    Contract: the harness adapter declaration below (13): its binary and its log renderer; the bash
    side asks the adapter.
13. **anfsd's harness adapters (runtime)**, the largest: `go/internal/harness` (harness.go's
    switch, claude.go, opencode.go, pi.go, antigravity.go, usage.go, the golden files),
    `space.go`'s harness ids and binaries (`antigravity: agy`) and per-harness rules (only claude
    takes `tools:`, `budget_usd`), `supervise/env.go`'s per-harness credential variables,
    `guard.go`/`supervise.go`'s `--max-budget-usd` and `--bare`, `config.go`'s `ClaudeBare`, the
    InboxSummary's "core's claude hook", `land/summary.go`, testfake's fake harness, and the tests.
    Contract: a harness adapter that anfsd discovers, `~/.local/lib/anfsd.d/<package>/harness`
    (or a `meta.agent.run` declaration): `capabilities` (tools, budget, sandbox, bare), `argv`
    (the command for a run from a JSON spec: prompt, model, tools, budget, add-dirs), `env`
    (the variables a run passes through), `usage` and `render` (read the run's out.log, print
    usage JSON and text). anfsd keeps the run, the guards and the events; the per-harness
    knowledge moves to stack/claude, stack/opencode, stack/pi, stack/antigravity. Tests use a
    fake adapter in testdata, not a fake named after real harnesses. A new anfsd release (a tag
    whose artifact core/anfsd pins): its push is the person's.
14. **anfs-umsto** (harness sign-in) is redone on 13's adapter: a `login` verb (status, start,
    finish) the harness adapter provides, `harness.login.*` events core defines.

Not counted here: anfs-io/events' conformance examples name `claude` as the example actor (core
and runtime vendor them, so the check skips that copy): a change in anfs-io/events, then copied in.

## Questions for the person

1. Do comments and test sample data count (items 1, 2, 6), or only code that runs? The check counts
   them (it is how agents learn the precedent); the cost is 185 test lines in the allowlist.
2. The ignore list: git, ssh, bash, zsh, ruby, rails, python, go, rust, node, tmux, mosh, nfs,
   ansible, tailscale, and the words cli, op, amp, cursor. Is core naming tailscale (the ui's
   tailnet URL) acceptable as "software core runs", or is it stack's like tsm?
3. Item 5: the harness exports `ANFS_ACTOR` from its hook (simplest), or core evaluates a
   declared `meta.agent.actor_env` (no hook needed in a run anfsd starts)?
4. Item 8's default once core knows no `claude`: `none`, or "the one installed harness that can
   coordinate"? The second keeps today's behaviour on every host without a space.yml change.
5. Item 13: one executable adapter per harness (a small CLI protocol), or a declarative
   `meta.agent.run` (argv templates, a usage JSONPath) with anfsd generic? The first keeps
   stream-json parsing in stack; the second keeps runs testable without running a script.
6. Order: items 1, 2 and 4 to 7 are bash and small; 13 is a runtime release. Start with 1 and 2
   (they shrink the allowlist most) right after anfs-hgiui phase 2, or fold 13 into anfs-hgiui's
   dispatch phase since it moves dispatch into core anyway?

## Log

### 2026-12-24

- item 5 done (kernel 845fe695, extensions 9df947a): the actor is each harness package's meta.actor, read through ppm; events.sh names no harness; its 4 .layering-allow lines go
  - The declaration is `meta.actor`, a sibling of `meta.agent` and not a key inside it. `meta.agent`
    maps skills-CLI ids to display names, and skill.sh reads its keys as ids, so an `actor_env` key
    there would become an agent id. The shape is `{env: <the variable the harness sets>, session:
    <its session id's variable>}`, with an optional `session_end: true` (use the id's last 8) and an
    optional `kind:` (the default is the package's name). Declared: claude `{env: CLAUDECODE,
    session: CLAUDE_CODE_SESSION_ID}`, giving `claude:<first 8>` as before (checked on this machine
    and by claude's hook.bats). opencode `{env: OPENCODE, session: OPENCODE_SESSION_ID, session_end:
    true}`: its ids are `ses_` followed by the time. pi `{env: PI_CODING_AGENT, session:
    PI_SESSION_ID, session_end: true}`: its ids are UUIDv7. hermes and antigravity declare nothing,
    because no variable they set for the commands they run was found.
  - Core's `lib/anfs/actors.sh` reads `ppm list --all --meta actor --json` into
    `$ANFS_STATE_HOME/actors/declared`. It reads it again when ppm installs, upgrades or removes a
    package, when a declaring package.yml or a checkout's packages/ changes, or when the library is
    newer than the cache. With no source checkout it never runs ppm. events.sh sources it on its
    first detection, and the order stays ANFS_ACTOR, then the declarations, then AI_AGENT, then
    shell:$USER. events.bats tests fake harnesses (acme-agent, widget-agent with kind and
    session_end, a bad declaration, cache reuse, a changed declaration read again). agm's
    interaction.bats and claude's helper seed the cache, the helper from the package's own
    declaration.
  - anfsd's Go detects no harness from the environment. It stamps `ANFS_ACTOR=<the run's declared
    harness>:<run id's last 8>` (supervise.go, commands.go), `anfsd` for its own work and
    `agent:<role>` for residents. The inbox answerer is ANFS_ACTOR, else shell:$USER. Nothing there
    for anfs-t1eky beyond its per-harness adapters.
  - Left: agm's interaction.sh still reads `CLAUDE_CODE_SESSION_ID` for its `session` field (item 6
    and agm's allow lines). It could read the declaration's session variable instead. Failing
    before and after (not this work's): events.bats 4 and "every scope"; claude hook.bats 19-22;
    opencode and pi tests 1-2. events.bats's `--cursor` "10:02 then 10:01" failed twice in about 8
    runs on the branch, passed in 5 on main and alone; it is time-bound.
- question 5 (item 13, with 14) evaluated against herdr-core 0.1.23: anfs-t1eky (herdr is the session host under agm, harness packages' agm adapters do the rest; its questions are the person's)
- found when the git hooks ran again (anfs-3ba3w; claude-code): kernel main has 312 layering hits
  in 69 files beyond .layering-allow (`tests/layering.sh`: telemetry 133, claude 44, pim 42, pi
  27, herdr 23, solana 8, opencode 7, ventoy 5, 1password 5, elixir 4); core's layering.bats 8
  fails. They grew while the pre-commit piece ran nowhere; now a commit staging one of those files
  is refused (anfs.layering refuse) until its entries are allowed with an item or the hit goes.
- layering debt worked down (the person's go; claude-code): kernel's `.layering-allow` from 248
  entries (254 lines) to 31 (37 lines), 11 commits, all merged; `tests/layering.sh` and
  `tests/ownership.sh` exit 0.
  - **Skip list** (layering.sh's IGNORE, with why): `telemetry` (an ordinary word and the uis'
    own: their traces/errors settings, Telemetry page, `Anfs::Telemetry`; the uis' settings now
    name "an OTLP collector", not anfs/telemetry), `elixir`, `phoenix`, `ethereum`, `solana`
    (technologies, as ruby and rust: cxm's detector topics, pmm's and wsm's example names). 48
    allow lines went with them. No stack package needs renaming for this; `pi` collides with
    `perl -pi` and "Raspberry Pi" (both reworded), but it is a harness's name, so it stays checked.
  - **Fixed** (items 1, 2, 7, 11 and part of 9): comments, help examples and messages use a
    neutral example or core's own (`ppm ls --all --meta ui.plugin`, `dvm ls node*`); every test's
    sample package, tool, actor and harness is a fake (acme, acme-agent, widget, zzvault, zz-node);
    ownership.sh takes a resource kind's folder's tool from the packages' meta.kinds (a `dir` rule)
    instead of `blueprints` -> pim; pmm's no-installer message asks `ppm ls --all --meta
    pmm.installers` (anfs/pmm-installers declares it); skill.sh's harness table is gone:
    `meta.agent` is a map, the skills CLI's id to its display name (`{claude-code: Claude Code}`,
    extensions' harness packages), and an agent is universal when its package's
    `meta.skills.project` is `.agents/skills`.
  - **Left** (31), each needing a contract first: events.sh's `CLAUDECODE` actor and its tests
    (item 5, Q3); wsm's coordinator `claude|none` (wsm, space.schema.yml, coordinator/ids/validate
    tests: item 8, Q4); agm's default harness `claude` and its herdr session host (sessions.sh,
    agm), work.sh's `.claude/.cc-writes` (item 4); anfsd.env's claude --bare and anfs-bus's
    antigravity -> agy (items 12, 13); pcm's fnox wrapping, 5 files (item 10); nats.bats's fnox
    stub (a guard that nats never calls fnox: renaming it would test nothing); stacks/onboard-full
    installs anfs/vsm (core's setup profile depends on a stack package: move the profile or the
    package); the agents layer's setup files' herdr (anfs-k61py's, 3); the ui's
    organizations_test.rb `pim`, whose fixture is the vendored anfs-ui-kit's FakeTools (rename it
    in anfs-ui-kit, then here).
  - Seen on the way, failing on main before and after (not this work's): psm skills.bats "never
    npx" (line 489, status 69) and scope.bats "ls: inside an organisation's folder" (line 78);
    wsm coordinator.bats 1 (WSM_SPACES_HOME, line 40); anfsd inbox.bats 3 (line 185);
    registry.bats' columns.yml, summaries and `__schema` tests; upgrade-leftovers.bats's
    `old_host` (anfs/agents needs anfs/herdr, line 77); work.bats 369/372/381. work.bats's
    "stack's entry scripts have the preamble" now globs the stack's scripts instead of a list of
    names (it skips in every layout today; extensions' cim would fail it: a shellcheck line inside
    the preamble).
  - anfs/anfs's ownership hit (`anfs-callback` reading ppm's state) is gone: the anfs/dev
    retirement moved anfs callback to the kernel's anfs/tool (dev 0.12.0); no `.ownership-allow`
    is needed there.

**Decided:** (the person, 2026-12-25) question 3 (item 5): each harness package declares the variable that identifies it (`meta.agent.actor_env`, beside the display names `meta.agent` already holds), and core reads the declarations through ppm; no hook needed, so runs anfsd starts get their actor too.

**Decided:** (the person, 2026-12-25) question 4 (item 8), replacing both offered answers: a harness package declares its capabilities toward anfs, "coordinate" (it can coordinate a space) the first; not every harness can. Which harness coordinates a space is explicit and inherited, no picking: a space names one, or inherits its parent's; a root space that names none inherits the machine's setting (a default coordinator harness in wsm's settings); none anywhere means no coordinator. Different machines with different settings get different coordinators, by design. `wsm validate space` fails a named harness that is not installed or cannot coordinate. Open: the capabilities' shape (a list of words, or a map) and the setting's and key's names (the space.yml format review, the REST grammar, anfs-gptfs), and the words (coordinator, harness, capability, agent, role) through a glossary review.
