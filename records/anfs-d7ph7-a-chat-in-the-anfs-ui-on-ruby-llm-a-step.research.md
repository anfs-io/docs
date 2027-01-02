---
type: document
kind: research
created_at: "2026-12-19T13:08:46+08:00"
description: "A ui chat on ruby_llm 2.2 is a good fit as a plain-Ruby, toolkit-scoped assistant (no Rails parts needed, streamed over the ui's existing SSE and Turbo Streams), but parity with a terminal harness should come from driving Claude Code itself (claude -p stream-json through anfsd's harness layer, on the host), not from growing ruby_llm into one"
generated: {by: claude-code, at: "2026-12-19T13:07:18+08:00"}
---

# Research: A chat in the anfs ui on ruby_llm: a step toward parity with a harness in a terminal

For [anfs-d7ph7](anfs-d7ph7-a-chat-in-the-anfs-ui-on-ruby-llm-a-step.md).
Written 2026-12-19. An evaluation: no code changed, nothing installed or run. Versions are
rubygems.org's and npm's API that day; ruby_llm's behaviour is from rubyllm.com (2.2.3 docs) and
its source on `main` (read through GitHub's raw files). What a page did not say is marked *unsure*.

What was read (ours): core `containers/ui` 0.30.2 (`app.rb`, `event_stream.rb`, `Gemfile`,
`config/puma.rb`, `container.yml`, `compose.yml`, `lib/anfs/{cli,rpc,jobs,plugin}.rb`); CHORUS.md
(identity, voices, the dispatch diagram); anfs-ahq1 (anfsd's harness table); anfs-nvjor, anfs-adru2,
anfs-3u87v, anfs-37q5x; units/operations (action levels); core AGENTS.md on secrets (fnox).

## 1. ruby_llm today

| | |
|---|---|
| Version | **2.2.3** (2026-11-18). 2.0.0 was 2026-09-18 (rc1 09-08); 1.16.0 the last 1.x (docs at `/v1/`). MIT, ~4.5k stars, pushed daily. Ruby >= 3.2 (the ui runs 4.0.7) |
| Runtime deps | `faraday` (+ `-multipart`, `-net_http`, `-retry`), `marcel`, `schematist` (its JSON Schema DSL, replaces ruby_llm-schema), `zeitwerk`, `json`, `logger`, `base64`. No Rails, no ActiveSupport. `mxc` (sandboxes) only for code execution, not a dependency |
| Providers | ~28: Anthropic, OpenAI (Chat Completions and Responses), Gemini, Vertex, Bedrock, Azure, Mistral, DeepSeek, xAI, OpenRouter, Ollama, Perplexity, GPUStack, any OpenAI-compatible base URL (so a local model: stack's `omlx`, Ollama). **Also local agents over ACP**: `claude_code`, `codex`, `chatgpt`, `copilot`, `antigravity` (section 3) |
| Chat | `RubyLLM.chat(model:)`, `ask`, attachments (`with:`), `with_instructions`, `with_temperature`, thinking, citations, prompt caching (`cache_until_here`), compaction, fallbacks, cost and usage per message |
| Streaming | `ask(...) { |chunk| }`: `Chunk#content`, `#thinking`, `#tool_calls` (partial), `#index`. Keeps streaming text across tool rounds. Errors raise after the block; a stream cut short returns the partial message (`finish_reason: nil`); `cancel` raises `CancelledError` |
| Tools | `RubyLLM::Tool` subclasses: `description`, `parameter`, `execute` (String, or Hash/Array as JSON); context through `initialize` (scope to a space). `rescue_from`. Limits: `calls:` per response, `rounds:` (`ToolRoundLimitError`), `workers:`, `concurrency:` (`:threads`, `:fibers` with async). Callbacks `before_tool_call`, `after_tool_result`, `around_tool_call`, `after_tool_progress` |
| Approval | `requires_approval` (or a block returning true/false/nil): `ask` returns early, `chat.pending_questions`, `question.approve(remember: true)` / `decline(note)`, then `chat.complete`. This is the hook for the space's levels |
| Steering | `chat.queue(msg, steer: true)` / `queued_messages` / `withdraw`: a message typed while a turn runs joins at the next round (as a terminal harness does) |
| MCP | **Built in** in 2.x (`RubyLLM::MCP`; the separate `ruby_llm-mcp` 1.0.1 is the older community gem). Client only: Streamable HTTP (HTTPS except loopback; `allow_http:`), stdio (a clean env), custom transport. `only`/`except`, `prefix`, `fixed_arguments`, `wrap:`, `requires_approval`, `defer` (tool search), resources, prompts, OAuth (PKCE, dynamic registration; credentials in memory without a DB unless `config.mcp_credential_store`). No SSE transport |
| Structured output | `with_schema(Schematist::Schema subclass or JSON Schema)`, `response.parsed` |
| Agents | `RubyLLM::Agent` class: `model`, `instructions`, `tools`, `schema`, `mcp`, `skills`, `code_execution`, `file_store`, `thinking`, `caching`, `compaction`, `fallbacks`. **Subagents**: an agent class in `tools` runs as a tool in its own conversation and returns its final answer |
| Skills | The open Agent Skills format (`SKILL.md`, name = folder), progressive disclosure through one `load_skill` tool; roots `app/skills` plus `RubyLLM::Skill.roots`. Our skills (`core/skills`, stack's) load as they are; their scripts need code execution |
| Code execution | One `run_code` tool (ruby, python, javascript, shell) in an `MXC::Sandbox` (mxc 0.5.0: Bubblewrap on Linux, Seatbelt on macOS; Landlock), never unsandboxed; an empty run dir per call; `with_file_store` (folder, memory, Active Storage) adds `read_file`/`edit_file`. Not a terminal harness's Bash/Edit with a working tree |
| Config | `RubyLLM.configure` (`anthropic_api_key` etc., *provider setup page not read*), `RubyLLM.context { }` for isolated configs (one per space), `http_proxy`, `ssl`. Model registry: a bundled snapshot, cache at the OS user cache dir, `RubyLLM.models.refresh` explicit (no network at boot) |
| Telemetry | `open_telemetry.rb` and `RubyLLM.instrument` events: fits ui 0.14's OTLP traces (anfs-37q5x) |

### Rails-only versus plain Ruby

- **Rails-only** (skipped by the loader unless Rails loads `railtie.rb`): `acts_as_chat` /
  message / tool-call records, `Chat.create!`/`find`, the generators (`ruby_llm:install`,
  `chat_ui` with Turbo, `agent`, `mcp`, `load_models`), Active Storage files, the MCP credentials
  table, `ruby_llm_models` as the registry, and **durability**: "Durable agents use Rails
  persistence" (pause in one process, answer in another, resume in a third; `Chat.interrupted`,
  queued messages in Rails).
- **Plain Ruby, usable from Roda**: everything in the table. Persistence is ours: `chat.messages`,
  `Message#to_h`, `chat.messages = [...]` (Message, hashes, or anything with `to_llm`),
  `add_message`. A tool call's `id` is stable across reloads. So a conversation can be stored as
  JSON lines and rebuilt per request; a *paused* turn (pending approval) survives only in the
  process unless we keep the pending tool call ourselves (*unsure* how cleanly `complete` resumes
  on a rebuilt chat outside Rails: the docs only show the Rails path; a spike settles it).

## 2. How a chat fits the ui

- **Transport**: what the ui already does. A POST (CSRF, `route_csrf` + `X-CSRF-Token`) starts a
  turn as a background job (like `Anfs::Jobs`); the turn's chunks go to the Hub under a key
  (`chat:<id>`); the page's SSE stream (`EventStream`, `text/event-stream`, Turbo Stream
  `append` to the message's DOM id) shows them. `default-src 'self'` covers same-origin SSE and
  our own JS; nothing inline, no third-party script. A small Stimulus-free module (or Turbo's
  `<turbo-stream-source>`) suffices; the Markdown is rendered server-side (kramdown, as items are).
  A page closed mid-turn loses nothing: the turn runs in the job, the transcript is written as it goes.
  Cost: a held SSE connection per open chat tab (puma `threads 4, 32`: fine for one operator).
- **Where the conversation lives** (anfs-adru2's rule: git is the truth, the index only rebuildable):
  a chat is **session state**, like a terminal harness's `~/.claude/projects/*.jsonl`: kept in the
  ui's state dir (`~/.local/state/anfs/ui/chats/<id>.jsonl`, a writable mount as anfs-3u87v's
  auth.db would need), not in git. What matters is **promoted** to git by the chat's own tools:
  an item, a research attachment, a Q&A answer (anfs-nvjor's write path), each a commit with
  `Chorus-Item:`. The index may hold a chat's metadata only if it can be rebuilt from those files;
  otherwise not at all. Optionally `chorus` gets a `session` attachment (anfs-adru2 lists one)
  for a transcript the person chooses to keep.
- **Sessions and identity** (CHORUS.md): a ui chat is one more sitting: `actor ui-chat:<8 of the
  chat id>`, its space the one the page is on; `agent.session.started`/`.ended` once anfs-m2a6 S1
  adds them; who typed it is the viewer from anfs-3u87v (Tailscale login, or `:local`).
- **The gem goes in the ui's Gemfile** even if the chat is a plugin (`lib/anfs/plugin.rb`: "A
  plugin brings no gems: it uses the ui's"). ~6 new gems, all pure Ruby (faraday's adapters, marcel,
  schematist, zeitwerk); no compiler. Loaded only when a key is configured.

### Tools: the toolkit API and chorus, under the space's levels

The ui already reaches every tool through the toolkit API (`Anfs::CLI#read` for `--json` reads,
`Anfs::Jobs` for writes, `NEEDS_TERMINAL` 77 for what only a person at a terminal can do, and the
`toolkit: read|write` grant). The chat's tools are thin `RubyLLM::Tool`s over those, so there is
no second write path:

| Level (units/operations' scale) | Tools | Approval |
|---|---|---|
| 0 read | `chorus show/list`, `anfs report list`, `pcm ps`, `ppm list`, `psm show`, the event log, docs (Resource hub) | none |
| 1 file or update | `chorus new item`, attach research, `chorus answer`, a note | `requires_approval` unless the space allows level 1 |
| 2 change a branch | not in the chat: that is a harness's job (section 3) | |
| 3 operational | an allow-listed action (`pcm restart <name>`), by name | always asks, or never offered |

A token with `toolkit: read` makes the whole chat read-only regardless. Exit 77 becomes "run this
in a terminal" in the transcript, as Jobs shows it. The levels per space come from its policy
(units/operations: *declared where is open*; space.yml is the candidate).

### Secrets

The API key is a secret like the bus's leaf password: `fnox get ANTHROPIC_API_KEY` (made with
`vsm secret add`) on the host, written by pcm into a 0600 file under the ui's state dir and mounted
read-only (as the reader password is), read at start into `RubyLLM.configure`; never in the
environment, the image or a log. A `RubyLLM.context` per space if spaces get their own keys
(AGENT-NATIVE: "a fnox provider per space").

## 3. Parity with a terminal harness

What Claude Code in a terminal has that a chat does not: the working tree (Read/Edit/Write/Glob/
Grep on real files), a shell with background commands and Monitor, permission modes and rules,
the OS sandbox, subagents and forks, skills/commands/CLAUDE.md/memory loading, hooks (chorus's
gate and coordinator hooks depend on them), sessions with resume/fork and compaction, MCP, plan
mode, AskUserQuestion. ruby_llm gives the loop, tools, MCP, skills, subagents-as-tools and a
sandboxed `run_code`; everything else (a working tree's tools, permission rules, hooks, resume)
would be ours to build and keep up with a harness that ships weekly (Claude Code 2.1.351 here).

| Path | What it is | Gives | Costs |
|---|---|---|---|
| A. ruby_llm, API key | the chat of section 2 | a toolkit assistant in any provider; our tools, our levels | not a harness; growing it into one is a second Claude Code |
| B. ruby_llm's `claude_code` provider | `claude-agent-acp` (Zed's ACP adapter, npm 0.3.x) as a *model*: a fresh process and temp cwd per step, **no filesystem or terminal capability offered**, ruby_llm's tools passed as MCP, the transcript re-sent as a prompt each step, run as the profile owner (`claude_code_home` must be the user's home) | Claude through the person's Claude Code login, no API key | slow (a process per step), text only, no caching across steps; it is deliberately *not* Claude Code's harness. In the container it cannot see the host's login. And see the subscription note below |
| C. headless Claude Code, on the host | `claude -p --output-format stream-json --verbose --include-partial-messages --input-format stream-json` (bidirectional: messages in, events out), `--resume <session>`, `--permission-mode`, `--settings`, `--permission-prompt-tool` (an MCP tool we serve: approvals answered in the ui), `--append-system-prompt`. anfsd already runs `claude -p` this way for dispatch (anfs-ahq1's harness table, its sandbox and deny list) | real parity: the same tools, hooks, skills, CLAUDE.md, subagents (`parent_tool_use_id`), sessions (`~/.claude/projects`), cost (`total_cost_usd`); the existing harness adapter, events and identity; other harnesses (opencode, pi) by the same table | the ui renders a richer event stream (tool use, diffs, subagents, permission prompts); the process runs on the host in the space's directory, so the ui (in a container) talks to it through anfsd/the toolkit API, never spawns it |
| D. Claude Agent SDK | official Python/TS only; it runs the Claude Code binary underneath. Ruby: `claude-agent-sdk` 1.4.3 (community, rubycatco, MIT, async; `can_use_tool`, hooks, in-process SDK MCP tools, sessions, Rails extras) | C's capabilities with typed messages and callbacks | an unofficial gem tracking a fast-moving protocol; it still needs the CLI and the host's files, so it lives where C lives (anfsd is not Ruby: *unsure*, internal/harness reads as Go). Adds little over C's wire protocol |

**Subscription login.** The Agent SDK overview: "Unless previously approved, Anthropic does not
allow third party developers to offer claude.ai login or rate limits for their products, including
agents built on the Claude Agent SDK. Use the API key authentication methods". `--bare` ignores the
claude.ai login and `CLAUDE_CODE_OAUTH_TOKEN` altogether. A ui that only the person uses, driving
their own Claude Code on their own machine, is close to what Remote Control does, but anfs is an
open toolkit meant for others: an API key (fnox) is the safe default for B, C and D; the person's
call (question 3).

**Conclusion.** Two things, not one: (A) a ruby_llm chat as the ui's assistant over the toolkit,
cheap and ours; (C) parity by putting Claude Code (and anfsd's other harnesses) behind the ui, not
by growing (A). They share the page: one chat view, two backends (a "model" and a "harness"), the
same transcript renderer, approval panel and identity.

## 4. Recommendations

1. **Adopt ruby_llm 2.2 in plain Ruby** for the ui's assistant: Anthropic by default, the
   provider configurable (OpenAI-compatible for a local model). None of its Rails parts.
2. **Transport is the ui's SSE + Turbo Streams**: a POST starts the turn as a job, chunks on the
   Hub, `append` to the message; no websocket, no new JS framework, the CSP unchanged.
3. **Conversations are session state, not git**: JSON lines in `~/.local/state/anfs/ui/chats/`,
   rebuilt with `chat.messages =`; anything worth keeping is promoted by a tool (item,
   attachment, answer) as a commit with `Chorus-Item:`; never in the index unless rebuildable.
4. **Tools are the toolkit API's** (reads through `Anfs::CLI`, writes through `Anfs::Jobs`, chorus
   commands), behind `requires_approval` mapped to the space's levels; `toolkit: read` makes it
   read-only; level 2+ is not the chat's.
5. **The key from fnox** into a 0600 file mounted read-only, as the bus password is; the chat
   appears only when the file is there.
6. **Parity is path C**: a "harness" backend that sends the chat to `claude -p` in stream-json both
   ways, run by anfsd on the host in the space's directory (its existing harness adapter, sandbox,
   deny list, budget), the ui a client of it through the toolkit API; permission prompts come back
   as an approval panel (`--permission-prompt-tool`). Not the ACP provider (B) and not the
   community Ruby SDK (D) for this.
7. **The chat is a sitting** in CHORUS.md's terms (actor, space, the viewer from anfs-3u87v), its
   start and end on the bus once `agent.session.*` exist (anfs-m2a6 S1).
8. **Auth first**: no chat that can write before anfs-3u87v's viewer exists (a tailnet viewer can
   act today when `local_only`).
9. **Spike before building**: resuming a paused approval on a rebuilt chat in plain Ruby (section
   1's *unsure*), and the size of `claude -p`'s stream-json event set the renderer must cover.

## 5. Proposed slice order

1. **Spike** (no ui): a plain-Ruby script, ruby_llm + two read tools over `Anfs::CLI`, streaming,
   one approval round-trip on a rebuilt chat. Settles recommendation 9's first half.
2. **Read-only chat page** in the ui (a core page or a ui plugin; the gem in the ui's Gemfile):
   the key file, a chat list and a chat page, SSE streaming, transcripts in the state dir, level 0
   tools only. Behind anfs-3u87v's viewer.
3. **Writes with approval**: level 1 tools (chorus new item, attach, answer) through Jobs, the
   approval panel shared with anfs-nvjor's answer panel, `Chorus-Item:` on every commit, the
   space's levels.
4. **Context**: the page's item or space as the chat's context ("ask about this item" on a show
   page); skills from `core/skills` via `RubyLLM::Skill.roots` (instructions only, no scripts).
5. **The harness backend**: anfsd exposes an interactive run (stream-json in and out, resume) over
   the toolkit API; the ui renders tool use, diffs and subagents, and answers permission prompts.
   Claude first, opencode/pi by anfs-ahq1's table.
6. **On the bus**: `agent.session.*` for ui chats and harness runs, the inbox (anfs-nvjor) showing a
   run's waiting prompt.

Sources: rubyllm.com (`/`, `/tools/`, `/tool-execution/`, `/streaming/`, `/mcp/`, `/agents/`,
`/skills/`, `/code-execution/`, `/configuration-connection/`, `/durable-agents-overview/`);
github.com/crmne/ruby_llm (`ruby_llm.gemspec`, `lib/ruby_llm.rb`, `lib/ruby_llm/chat.rb`,
`providers/claude_code.rb`, `protocols/acp.rb`, `protocols/acp/session.rb`,
`provider/local_agent.rb`, `sandbox/landlock.rb`); rubygems.org (ruby_llm, ruby_llm-mcp,
schematist, mxc, claude-agent-sdk); github.com/rubycatco/claude-agent-sdk-ruby;
code.claude.com/docs/en/agent-sdk/overview and /headless.
