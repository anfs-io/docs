---
type: item
id: anfs-y3c91
title: "bosun as the default coordinator harness: parity with herdr and Claude Code, and its superpowers"
kind: plan
state: draft
needs: person
name: gyro
refs: [anfs-z4jh4, anfs-1yo3j, anfs-qddyy, anfs-t1eky, anfs-1e99h, anfs-gptfs, anfs-6g8un]
created_at: "2026-12-25T09:31:27+08:00"
generated: {by: claude-code, at: "2026-12-25T09:30:40+08:00"}
---

# bosun as the default coordinator harness: parity with herdr and Claude Code, and its superpowers

The person (2026-12-25): develop bosun (lilac, anfs-z4jh4; extensions `packages/bosun`, from cnfs
`partitia/spikes/harness`) as far as it can go, so that it becomes the coordinator harness anfs
ships by default, replaceable by configuration, on Claude models or whichever fits. It must do what
herdr and Claude Code do for us today, and what we want from agm and anfsd; the question is its
superpowers, what Claude Code, OpenCode, Codex and aider lack because they are not doing what anfs
does.

Read 2026-12-25, nothing changed: bosun's code (about 2,600 lines of Ruby), README, package.yml and
tests; anfs/herdr's and anfs/claude's READMEs and package.yml; `agm help coordinator`; anfs-1yo3j,
anfs-qddyy, anfs-l0jgc, anfs-xakrh, anfs-1e99h, anfs-gptfs, anfs-k8nhl, anfs-rthj0, anfs-0kplf,
anfs-w6ker, anfs-6g8un, anfs-t1eky, anfs-97sld, anfs-zx2g6, records/sn52t8b51p-herdr-eval.md; the person's
protocol (`~/.config/agents/AGENTS.md`).

## The thesis

Every other harness is built for one person at one terminal in one repository: a prompt goes in, a
transcript comes out, and anything else (waking on events, asking through a message, the guard) is
bolted on through hooks. A coordinator is the reverse: a standing position in a space, woken by the
space's events, accountable to the person through a protocol, working under leases, the guard and
approvals, and starting other agents' work. bosun can be built native to those contracts instead of
adapted to them, and that is where its advantage is; it should not try to out-code Claude Code.

## Parity: what herdr and Claude Code give us today

Where each lives now, and bosun's state (done, or the gap with a rough size: S days, M a week or
two, L weeks).

| # | Need | Today | bosun |
|---|---|---|---|
| 1 | Take, hold and release the coordinator's lease | anfs/claude: `wsm.d/claude/hook` (SessionStart claims, SessionEnd releases) | done (`coordinator.rb`: `agm session claim`, release at end, lost lease ends it) |
| 2 | Wake on the space's events | anfs/claude: Stop and SessionStart `listen` (`asyncRewake`, `agm __listen --hook`) | done (`agm __listen --claim`, each batch a turn) |
| 3 | The guard on file edits | anfs/claude: `agm.d/claude/hook` before-edit (PreToolUse) | done (`guard.rb`, fails open as claude's does); bash uninspected in both |
| 4 | The space's context at start | anfs/claude: SessionStart `agm hook run start`, `AGM_AGENT`/`DSM_AGENT` into `CLAUDE_ENV_FILE` | done (`space_context.rb`, `wsm exec` and `agm hook run start`) |
| 5 | Its actor on events | `meta.actor` (claude: `CLAUDECODE`, session id) | done (`BOSUN`, `BOSUN_SESSION_ID`) |
| 6 | The messages line and the status line | anfs/claude: UserPromptSubmit `prompt`, `statusline` (`agm message count`) | gap S: headless, a preamble on each turn instead |
| 7 | A session that outlives its caller; attach, observe, the app and the phone | anfs/herdr: herdr-core's `terminal.run` (`keep`), `hc attach`, the Herdr app | works as a process in a terminal; nothing of its own needed |
| 8 | Its state: working, blocked, done, idle | Claude Code reports it to herdr-core (OSC 7501) | gap S: bosun reports nothing, so herdr says unknown and `deliver` sends blind |
| 9 | Delivery held while the person types a draft, refused while blocked | anfs/herdr: `terminal.send` `if: idle` | works once 8 is done (stdin with `BOSUN_INPUT_QUIET`) |
| 10 | Resume after a restart | Claude Code `--continue`, a kept terminal | gap S: sessions are saved per turn, but only the REPL's `/resume` reopens one |
| 11 | Subagents | Claude Code's Agent tool, in the background | partial: `run_phase`, synchronous, same model; see superpower 6 |
| 12 | Skills | the shared folders (`~/.agents/skills`, `.agents/skills`) | done |
| 13 | MCP servers | `agm apply` writes `.mcp.json` | gap M (the adapter's `mcp list` is 69), or moot after superpower 5 |
| 14 | Permission rules, the sandbox | Claude Code's rules; anfsd's `tools`/`disallowed_tools` per run | gap L: headless runs every tool (z4jh4 Q2); superpower 4 and anfs-qddyy |
| 15 | Web search and fetch | Claude Code's tools | gap S: the API's server tools |
| 16 | Caching, compaction | Claude Code | done (cache breakpoints, the compaction beta) |
| 17 | Spend against a budget | anfsd's `budget_usd`; agm's adapter writes `spend.jsonl` | gap S: bosun tallies per session (`/usage`) and reports nothing |
| 18 | Headless runs that anfsd's rules start | runtime `go/internal/harness/claude.go` (argv, stream-json, `--max-budget-usd`, summary) | gap M: no agm adapter for a run; anfs-t1eky's adapter command |
| 19 | Asking the person, headless | anfs-1yo3j: never the harness's dialog, always `agm message` | done (the `ask` tool); question and answer kinds when 1yo3j lands |
| 20 | Lifecycle hooks beyond start and before-edit | neither harness has more | equal; superpower 9 makes the rest cheap |

So parity for the coordinator's role is mostly small gaps (6, 8, 10, 15, 17), one medium (18), and
one large (14), which is also the one that matters most for safety.

## The superpowers

1. Event-native: the space's events are its input, not text typed into a terminal. Its outer
   loop is `agm __listen` now, and can be a durable consumer of the space's subject on the bus
   once anfs-1e99h lands, each event rendered from its type in the events REGISTRY instead of
   pasted. Others wake through a hook or a keystroke and see prose; builds on agm `__listen`,
   anfsd, the events repo, anfs-l0jgc and anfs-xakrh (webhooks and telemetry as typed events). S
   now, M bus-direct.
2. Many conversations, one coordinator: waiting is a state it keeps per thread. A turn that
   ends on a question parks that thread's context (the message thread's id, the conversation so
   far) and the answer resumes exactly it, while other threads go on, so one coordinator holds a
   dozen open questions without polling or a blocked prompt. Others have one conversation that
   blocks on one prompt; builds on anfs-1yo3j (threads, question and answer, waiting as a session
   state), agm message, bosun's sessions. M.
3. The person's protocol in code, not in a prompt. The `ask` tool takes the protocol's shape
   (item, Q<n>, kind, Done/To do/Reverses, Rec, tier), refuses a second ask in one message and a
   batched tier 3, and holds background agents' replies until the thread at hand finishes, a line
   each; answers (`y`, `n — why`, `y 1-3,5; n 4`, `kiv`, `wro23 Q7 y`, voice) are parsed by one
   shared parser into the item's questions. Others carry the protocol as instructions and drift
   from it; builds on dsm's questions, agm message, aliases (anfs-w6ker), push (anfs-k8nhl). M–L.
4. The three tiers enforced as policy, bash included. Every tool call is classified by declared
   rules before it runs: tier 1 runs, tier 2 becomes an ask, tier 3 becomes `approval.requested`
   and waits for the person's `go` through `anfsd.approvals`, with bash commands parsed (push,
   force-push, `tofu`, `cim apply`, ssh to another host, the keychain, deletion outside the job).
   Others have allow and deny lists per harness, tied to no organisation's approvals and no audit
   trail; builds on agm's guard, anfsd's approvals, run profiles (anfs-qddyy). L.
5. Its tools are anfs's methods, with their grants. The toolkit API's declarations (806 methods
   in 34 tools, anfs-gptfs) become typed tools: `dsm item show`, `agm job create`, `ppm install`,
   each call carrying its read or write grant, with bash the fallback. Others reach tools through
   bash or a hand-written MCP server; it makes 4 exact (a method's tier is declared, not guessed
   from a command line) and the run profile a list of grants; builds on `anfs rpc` and the REST
   core being built now. M–L, after gptfs's core.
6. A fleet, not a subagent: work goes to any harness, model or host as a job. `run_phase`
   grows into starting a headless session in a job's worktrees (`agm job`) on the harness that
   suits (Claude Code for coding, bosun itself, OpenCode, Pi), with a run profile, a budget and a
   host (herdr's `--on`), its report coming back as a message while the coordinator goes on.
   Others' subagents are in-process, one vendor, one machine, blocking; builds on `agm job`, `agm
   session create`, anfs-t1eky, anfs-qddyy, anfsd's run limits (`concurrency`). L.
7. The document store as its memory. What it knows between turns is the store, not a transcript: it
   finds the items an event touches (`dsm search`, aliases), logs to them, records the person's
   decisions as decided only when answered, and compaction writes what it drops to the item's
   log instead of losing it. Others keep memory files or nothing; builds on dsm, `Dsm-Item:`
   trailers, anfs-0kplf. M.
8. Model per turn, spend as the space's. Triage of an event on a small model, a design
   question or a review on a large one, by a declared routing; each turn's spend published as an
   event against the space's budget, so anfsd stops a coordinator the way it stops a run. Others
   pick one model per session and show cost to the terminal only; builds on `agm.coordinator.model`
   and `budget_usd`, a provider adapter (Anthropic first). M.
9. Every step an event: seen, audited, replayed. Its turns, tool calls, asks and refusals are
   events, so the ui, the phone, rsm's reports (anfs-rthj0) and the person see what the
   coordinator did and why, and a real turn can be replayed against the fake Messages API as a
   regression. Others keep a local transcript; builds on the events REGISTRY, anfsd's recorder,
   bosun's `fake_api.rb`. M.
10. Context by the space's cascade, held to the glossaries. Its system prompt is built from the
    organisation down to the child space (each AGENTS.md, the blocks of space.yml it needs, agm's
    coordinator instructions, the glossaries), and what it writes for the person is checked
    against the glossaries' Avoid lists before it goes out. Others read a CLAUDE.md tree from the
    filesystem; builds on wsm's cascade, dsm validate's vocabulary findings. S–M.
11. Coordinators as an organisation. A question it cannot settle goes up the space tree, work
    for a child space goes to that child space's coordinator, and each knows the others by space, not by
    terminal. No other harness has a notion of a peer above or below; builds on agm message,
    `agm session send <space>`, the space tree. M.
12. Chores and reports on the clock. anfsd's clock wakes it for the store's upkeep (anfs-0kplf),
    the weekly summary (anfs-rthj0) or a check, as a turn with the chore's skill; what it may do
    alone it does, what is the person's arrives as one batch with a Rec each. Others are cron plus
    a headless prompt; builds on anfsd's handlers (anfs-1e99h, anfs-l0jgc), rsm. S once handlers
    are on the bus.
13. It can improve itself under the guard. bosun is Ruby in the organisation's own source, so
    a gap the coordinator meets becomes an item and a job in extensions, built, tested against the
    fake API and merged under the same rules as any fix. A vendor's harness waits on the vendor;
    builds on the bug-fix skill, `agm job`, bosun's Minitest suite. S (a habit, not code).

## What stays out of the harness

Core never names a harness (anfs-6g8un), so each superpower's logic that every harness could use is
a contract in agm, dsm or anfsd, and bosun is its first native client, not its owner. The lease,
`__listen`, the guard's policy, message threads and the question and answer kinds are agm's; the
tiers' rules and approvals, budgets, the clock and dispatch are anfsd's (declared, anfs-1e99h); the
parser for the person's answers and the questions are dsm's (the ui and Claude Code's adapter use
the same one); the events' types are the events repo's; terminals, attach and other machines are
herdr's; push is `anfs notify`'s. bosun keeps the loop, the provider adapter, its tools, the
context it assembles and the per-thread state, and the choice of it stays the cascade's
(`agm.coordinator.harness`, `meta.harness.priority`).

## Risks

- Cost. bosun is billed per token on an API key, Claude Code here runs on the person's
  subscription; a coordinator woken all day can cost more than it saves, so routing (8) and a
  week's measured spend come before the default changes.
- Untrusted input. The coordinator reads webhooks, bug reports and other agents' messages, so
  a prompt injection meets a harness that runs every tool headless today; superpower 4 is the fix,
  and until it lands bosun coordinates only spaces whose events come from the person's own tools.
- Scope creep. Parity with a coding harness (edit robustness, the sandbox, a rich terminal UI) is a
  moving target with a vendor's team behind it; bosun stays the coordinator and hands coding to the
  harness that does it best (6).
- Layering. Growing agm's or anfsd's features inside bosun would make Claude Code a second-class
  coordinator and break "replaceable by configuration"; each contract lands in its layer first.
- Its runtime. Homebrew's Ruby and the bundle are untested on Debian (z4jh4 Q4), and the fake
  API can drift from the real one; a recorded real turn now and then keeps it honest.

## Open questions

- Whether waiting threads (2) are one bosun process with many parked conversations or a headless
  session per thread that agm starts on the answer: the first is cheaper, the second survives a
  crash and works for every harness.
- Whether the tier rules (4) are a block of space.yml (cascading and tightening like a policy) or
  part of run profiles (anfs-qddyy), which the person kept in view.
- Whether the Claude Agent SDK (TypeScript, Python) would give these sooner than the anthropic gem:
  it carries Claude Code's tools, but not anfs's contracts, and it is a second language beside the
  ui's Ruby.

## A staged path

1. The trial (z4jh4's own): the key, marketing on bosun, a week's spend and behaviour logged.
2. Coordinator parity (S each, one job in extensions): its state to herdr (8), the messages
   preamble (6), headless resume (10), spend to agm (17), web tools (15), and the first part of 4:
   a deny list for tier 3 bash.
3. The protocol and waiting (2, 3), with anfs-1yo3j's agm and dsm parts: the highest value to
   the person, and Claude Code gains the same through its adapter.
4. Policy and the fleet (4, 6, 8): with anfs-qddyy and anfs-t1eky; then the eval against Claude
   Code as coordinator (z4jh4 Q6).
5. The rest as their dependencies land: 5 after anfs-gptfs's core, 1 bus-direct and 12 after
   anfs-1e99h, 9 with the REGISTRY's new types, 7, 10, 11 any time.

## Provider library: RubyLLM against the anthropic gem

The question (2026-12-25): should bosun call models through RubyLLM (rubyllm.com, crmne/ruby_llm)
instead of Anthropic's `anthropic` gem; the person leans to RubyLLM. Read 2026-12-25, nothing
installed, no request sent with a key: bosun's Gemfile, `agent.rb`, `context.rb`, `session.rb`,
`commands.rb` and its fakes; both gems' rubygems and GitHub pages; RubyLLM's docs and its Anthropic
protocol's source; the Claude platform docs.

What bosun uses of the API today (extensions `packages/bosun`, `lib/bosun`): its own loop
(`Agent#run`: stream a reply, run the tool calls, append, repeat), streaming through
`client.beta.messages.stream` with `accumulated_message`, three cache breakpoints (the last tool,
the system prompt, the newest block), on-demand compaction (beta `compact-2026-09-04`, a
`compaction` request, `stop_reason: compaction`, the signed block kept), `count_tokens` after a
compaction, usage with cache reads and writes and `iterations`, the stop reasons `tool_use`,
`max_tokens` and `refusal` with `stop_details`, the gem's retries and typed errors
(`Anthropic::Errors::APIError`), and sessions saved as the API's blocks and reloaded as the gem's
`BetaMessage` types. Prices are a hand-kept table (`Commands::PRICES`). Its tests run the real gem
against `FakeAPI` (a WEBrick Messages API, SSE included) or use `FakeClient` in its place.

| Need | anthropic gem 2.25.0 | RubyLLM 2.3.0 |
|---|---|---|
| Released | 2026-12-22; 8 releases since 2026-12-07, generated from the API's spec | 2026-12-23; about monthly (2.0.0 2026-09-18, 2.1.0 10-08, 2.2.0 11-10) |
| Prompt caching (breakpoints) | any `cache_control` on any block, as the API has it | `with_caching`, `cache_until_here(ttl:)`; it places the markers |
| Adaptive thinking, effort, display | every field the API has, the day it ships | `with_thinking(effort:, display:)`: low to high documented, xhigh and max not |
| Thinking blocks round-tripped | blocks are the API's, unchanged | kept raw (`raw_content`, `raw_reasoning`), replayed unchanged on the same provider |
| Preserved thinking's prefix check (append-only) | the history is ours, so it holds | system messages are all hoisted into the top-level `system`, so a mid-conversation one changes the prefix |
| Mid-conversation system messages, per-message effort | yes | no (hoisted, as above) |
| Compaction | on demand (`compact-2026-09-04`) and at a threshold | threshold only, `compact-2026-01-12` as a `context_management` edit, or its own summary elsewhere |
| Usage, cache tokens | the API's object, `iterations` included | normalized: input, output, cache read and write by TTL, thinking; no `iterations` |
| Stop reasons, refusal | the API's, `stop_details` included | mapped: `refusal` to `:content_filter`, `model_context_window_exceeded` to `:max_tokens`, `pause_turn` kept |
| Refusal fallbacks | server-side `fallbacks`, `BetaRefusalFallbackMiddleware` | its own `with_fallbacks` (a retry on another model) |
| Server tools (web search, fetch, code execution) | yes | yes (`with_provider_tools`) |
| MCP connector | yes | yes, and its own MCP client (built in since 2.1.0; ruby_llm-mcp before) |
| Files API, batches, token counting, citations, structured outputs, tool_choice, parallel calls | yes | yes, each (provider coverage, source audit 2026-11-06) |
| Message threads, task budgets, advisor, eager input streaming | yes | not found; only by rewriting the payload in `before_request` |
| The 1M context | the model's, nothing to set | the same |
| Owning the loop | it is ours (Tool Runner optional) | `generate`, `run_tools`, `step` drive it one move at a time; or `ask`/`complete` with approvals, `around_tool_call`, `rounds:`, a dollar cap |
| Claude on Bedrock, Vertex, Foundry | `BedrockMantleClient`, `BedrockClient`, `VertexClient`, `FoundryClient` | yes (Bedrock in Messages format since 2.2.0) |
| OpenAI, Gemini, Ollama and others | no | 28 providers, OpenAI-compatible endpoints, a provider-gem generator |
| Model registry, prices, cost | `models.list` (context, capabilities), no prices | a registry with prices, `deprecated?`, `shutdown_date`, `config.price`, `tokens`/`cost` per message |
| Rails | none | optional (`acts_as_chat`, durable agents on Active Record); plain Ruby works |
| Runtime dependencies | base64, connection_pool, opentelemetry-api, standardwebhooks | base64, faraday (+ multipart, net_http, retry), json, logger, marcel, schematist, zeitwerk |
| Health, license | Anthropic's, 22 open issues, Apache-2.0 | one maintainer's (crmne), 4,549 stars, 12 open issues, 17.9M downloads, MIT |
| Tests | our `FakeAPI` at the HTTP level, as now | `RubyLLM::TestHelper` (`stub_replies`, `prevent_stray_requests`, Minitest); an Anthropic base URL for a fake server not documented |

Findings:

- RubyLLM is healthy and capable, more than its reputation as a chat wrapper: one maintainer
  but small issue counts and steady releases (rubygems versions, read 2026-12-25:
  https://rubygems.org/gems/ruby_llm/versions; releases, 2.0.0 to 2.3.0:
  https://github.com/crmne/ruby_llm/releases; repository: 4,549 stars, 12 open issues, pushed
  2026-12-24). Its `Chat` has `generate` (one request, no tools run), `run_tools` and `step`, so
  a harness can keep its own loop, and `before_request` may change the rendered payload
  (`lib/ruby_llm/chat.rb`, main, read 2026-12-25).
- Its Anthropic protocol trails the API on what a long-running coordinator needs
  (`lib/ruby_llm/protocols/anthropic/chat.rb`, main, read 2026-12-25): every system message is
  pulled into the top-level `system` (`separate_messages`, `build_system_content`), compaction is
  the threshold edit on `compact-2026-01-12`, usage has no `iterations`, and refusals are mapped
  to `:content_filter`. On models with preserved thinking, a changed `system` fails the prefix
  check (https://platform.claude.com/docs/en/build-with-claude/preserved-thinking/prefix-checks),
  and the docs' way to add an instruction to a running conversation is a mid-conversation system
  message at its end
  (https://platform.claude.com/docs/en/build-with-claude/preserved-thinking/change-tools-or-instructions,
  https://platform.claude.com/docs/en/build-with-claude/mid-conversation-system-messages): that is
  exactly what a coordinator woken by events all day does each turn.
- The anthropic gem follows the API within days: 2.18.0 to 2.25.0 between 2026-12-07 and
  2026-12-22 (https://rubygems.org/gems/anthropic/versions, read 2026-12-25), and it carries
  Claude's other hosts (Bedrock Mantle, Vertex, Foundry clients). bosun already uses the betas
  RubyLLM lacks (on-demand compaction,
  https://platform.claude.com/docs/en/build-with-claude/compaction-on-demand).
- What RubyLLM adds that bosun wants is breadth: 28 providers behind one call, a model registry
  with prices and shutdown dates, and normalized usage and cost
  (https://rubyllm.com/provider-coverage/, source audit 2026-11-06;
  https://rubyllm.com/thinking/, https://rubyllm.com/testing/, read 2026-12-25). That is
  superpower 8's need, and the hand-kept `PRICES` table's replacement.
- Much of the rest of RubyLLM (its automatic loop, approvals, durable agents, skills, sandboxes,
  code execution) is what bosun keeps itself or what this plan puts in agm and anfsd (the tiers,
  `anfsd.approvals`, waiting threads as agm's contract); taking it would put those contracts in a
  gem instead of in their layer.

The options:

- a) The anthropic gem only. Every Claude feature, no change, no second provider: Q5 and
  superpower 8 stop at Claude's hosts.
- b) RubyLLM only. Every provider, but the Claude features above only through `before_request`
  rewrites of its payload, and bosun's history moves to its `Message` model. Migration M–L:
  `agent.rb`, `context.rb`, `session.rb` (stored sessions change shape), `guardrails.rb`, the
  costs in `commands.rb`, `settings.rb`, and the fakes with about 10 test files.
- c) RubyLLM as the provider layer, the anthropic gem or raw requests for Claude-specific
  features. Two models of one conversation, and every Claude turn needs the second anyway:
  the cost of b and a together.
- d) bosun's own thin provider port (a turn in, the API's blocks, usage in tokens and a stop
  reason out) with adapters: the anthropic gem for Claude (the API, Bedrock, Vertex, Foundry),
  RubyLLM for the rest, chosen per turn by the model's provider; RubyLLM's registry prices every
  turn. Migration S for the port (the request, compaction and `count_tokens` in `agent.rb`, the
  client in `settings.rb`, the stop reasons; `FakeAPI` and its tests stay as they are), then M
  for the RubyLLM adapter with Q5 (blocks to and from its messages, its `TestHelper` or a fake
  OpenAI-compatible endpoint for the tests).

Recommendation: d. Claude, the model bosun runs on first and longest, keeps every feature the day
it ships and the append-only history that preserved thinking and the cache depend on; the other
providers and the prices come from RubyLLM, where it is the better library; and the loop, the
tiers and the waiting stay bosun's and their layers'. RubyLLM is added when the first other
provider is built (Q5, stage 4), not before.

## Where a provider library constrains bosun, and where it does not

The person asked (2026-12-25): if bosun does compaction and the rest itself, why can it not sit on
RubyLLM? It can. The constraint is never what bosun decides; it is who writes the request's bytes.

```mermaid
flowchart TB
  subgraph H["bosun: the coordinator (ours, any provider)"]
    direction TB
    L["The loop: a turn, its tool calls, the next turn"]
    P["The policy: tiers, approvals, guard, run profiles"]
    T["Threads and waiting, the person's protocol, the asks"]
    E["Events in, events out: agm, anfsd, the bus"]
    C["Context: what to keep, when to compact, the cascade's prompt"]
    S["Sessions on disk, spend, model per turn"]
  end
  K["The provider contract: a turn in (history, tools, hints); blocks, usage and a stop reason out; what the model can do"]
  H --> K
  K --> A1["Adapter: the anthropic gem"]
  K --> A2["Adapter: RubyLLM"]
  A1 --> W1["Claude: API, Bedrock, Vertex, Foundry"]
  A2 --> W2["OpenAI, Gemini, Ollama and 25 more"]
```

Each of bosun's abilities falls in one of two kinds:

```mermaid
flowchart LR
  subgraph O["Bosun decides: any library is fine"]
    o1["Owning the loop (RubyLLM: generate, step)"]
    o2["Tool approvals, tiers, waiting threads"]
    o3["When to compact and what to keep"]
    o4["Client-side compaction: a summary turn, the history rewritten"]
    o5["Costs, model choice per turn"]
  end
  subgraph R["Needs the request's exact shape: the library must pass it through"]
    r1["A system message mid-conversation, kept in place"]
    r2["Cache breakpoints where bosun puts them"]
    r3["Thinking blocks replayed byte for byte (the prefix check)"]
    r4["Server-side compaction (compact-2026-09-04), its signed block"]
    r5["New API fields the week they ship: budgets, threads, advisor"]
  end
```

- What bosun decides, it decides on top of any library: the loop, the tiers, the threads, the
  events, when to compact. RubyLLM's `generate` and `step` leave the loop to bosun, so nothing on
  the left is constrained.
- What it calls "compaction" today is Anthropic's server-side on-demand compaction: bosun asks, the
  API writes a signed summary block that must be sent back as it is. RubyLLM has the older
  threshold form only. bosun could instead compact client-side (a summary turn, then the history
  rewritten), which works on any provider, at the cost of the server's cheaper, signed summary and
  a cache rebuild after each compaction.
- The real constraint is RubyLLM's rendering of its normalized `Chat` into a request: it hoists
  every system message to the top. A coordinator woken by events adds an instruction each turn; the
  docs' way is a system message at the end, and moving it to the top changes the prefix, which
  breaks the cache and preserved thinking's prefix check every turn (cost and quality, not only a
  feature).
- `before_request` lets bosun rewrite RubyLLM's payload, so each item on the right is possible on
  RubyLLM, as a patch on its rendering that each of its releases may break. With the contract,
  the anthropic adapter writes Claude's request directly and RubyLLM renders the rest, where those
  features do not exist anyway.

So: bosun on RubyLLM alone works, with five payload patches to keep; bosun on the contract keeps
Claude's request exact with no patches, and RubyLLM still carries every other provider and the
prices.

**Needs the person:**

1. bosun is the coordinator harness only: coding work goes to the harness that suits it (Claude
   Code by default) through jobs, and bosun does not chase Claude Code's coding parity. Rec: yes.
2. Each superpower's shared logic (threads and waiting, the answers' parser, the tiers' rules,
   spend) lands as a contract in agm, dsm or anfsd first, bosun its first native client and Claude
   Code's adapter the second. Rec: yes.
3. The staged path above, stage 2 as one job in extensions once the marketing trial has started.
   Rec: yes.
4. Tier 3 is enforced in code before bosun becomes the default anywhere: bash commands classified,
   tier 3 an `approval.requested` that waits for your `go`, headless included. Rec: yes.
5. Per-turn model routing in bosun, which `agm.coordinator.model` grows into, over the provider
   library's contract (Q9): Anthropic first (the API, Bedrock, Vertex, Foundry), an
   OpenAI-compatible endpoint or a local model later. Rec: yes.
6. Becoming the default waits on a week's measured spend and quality against Claude Code on the
   same space, and is then one line (bosun's `meta.harness.priority` above anfs/claude's), never a
   core change. Rec: yes.
7. bosun stays Ruby, not the Claude Agent SDK, owns its loop, and calls models only through the
   provider library's contract (Q9); that library's adapters are the anthropic gem for Claude
   and RubyLLM for the other providers and the prices, RubyLLM's added with Q5's first provider.
   Rec: yes.
8. File stage 2's gaps (6, 8, 10, 15, 17) as one task item after lilac, and superpowers 2, 3, 4, 6
   as plan items with their dependencies, once these answers are in. Rec: yes.
9. Asked (answered below): two projects. bosun, the harness, is one, with its own APIs and
   abilities; the provider library is another gem and package, with its own contract (a turn in;
   blocks, usage and a stop reason out; what each model can do, Claude's own fields passed through)
   and its adapters. bosun depends on the contract only; the contract is settled once two adapters
   exist. Its name goes through the domain-modeling skill.

**Decided:** (the person, 2026-12-25, Q9) yes: the harness and the provider library are two
projects; Q5 and Q7 are reworded to it.
