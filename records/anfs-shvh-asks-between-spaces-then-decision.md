---
type: item
id: anfs-shvh
title: "Asks between spaces, then decision dialogues"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: bistro
created_at: "2026-10-24T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:54:12+08:00"}
---

# Plan 07: asks between spaces, then decision dialogues

2026-10-24. **Parked on the backlog the same day**: too few real interactions yet; candidates are being collected (`anfs interaction note`), and this plan is reshaped from them later. The person said yes to plan this after the proposal [../../../notes/decision-dialogues.md](eht6ns87ii-decision-dialogues.md) and cnfs's feedback (`~/spaces/cnfs/partitia/doc/notes/2026-10-24-decision-dialogues-feedback.md`, cnfs-io/docs d1d1e70). It binds to [AGENT-NATIVE.md](k4jk7bpdln-agent-native.md) and builds on 01 (events), 02 (anfsd), 04 (the inbox) and 06 (coordinators).

## Why

- The layers already talk: cnfs filed 14 reports in three days, asked for space ids, handed off S9. Every non-bug exchange went as a direct message between Claude sessions or through the person copying text, because anfs has no way for one space to ask another something. Reports are for bugs; two design questions (r-20261022-4 setup, r-20261022-7 deploy) have sat for days because a report is the wrong container.
- The person's experience: the relayed design conversations (anfs-dev and Claude Desktop) reached better designs than either side alone. The value came from different contexts, answers that must stand on their own, no settling on one's own first idea, and the person filtering each message and adding intent.
- cnfs's verdict: yes, but build the plain ask first; dialogues only for one-way doors; consumers declare their contracts; every request has a default; never interrupt a run; keep the person's filter.

## Three slices, each merged alone

### 07a: asks and answers between spaces

1. **`anfs ask`** (also `wsm ask` in a space):
   - `anfs ask new <space>[/<role>] "<question>" --default "<text>" [--by <time|duration>] [--option A]... [--link <path|url>]... [--deny <glob>]... [--held]` prints an id. The role defaults to `coordinator`. `--by` defaults to 24 h. `--option` gives concrete choices (the asker's recommendation first, marked). `--link` gives context the other side may read (a plan, an ADR), never inlined; `--deny` adds paths the other side must not enter (cnfs: `partitia/apps`, the reference app), on top of a space-level deny list in `space.yml`.
   - `anfs ask ls [--to-me|--from-me|--all]`, `show <id>`, `answer <id> "<text>" [--option A]`, `withdraw <id>`.
   - Addressed by space and role, never by session: the record lives in STATE, so an ask survives compaction and the role moving between sessions.
2. **Events** (registered in anfs-io/events after the person's v1.1.0 tag): `ask.opened` (emitted into both spaces' logs: the asker's as `from`, the target's as `to`), `ask.answered`, `ask.expired` (the default applied, said in the event), `ask.withdrawn`. `data`: id, from, to, question, options, default, by, links, denies; the answer and who gave it.
3. **Who answers:** the target role's holder, woken by `ask.opened` (added to the default wake set). If the role has no holder, the ask waits; at `--by` the default applies and both sides are told. A dispatched run cannot open or answer asks in 07a (its actor is a run; open question 4).
4. **Never mid-turn.** Today's listener is armed on Stop and SessionStart (06b), so a batch arrives between turns; check whether an `asyncRewake` exit 2 during a long turn is injected into it, and if so hold `ask.*` until the turn ends. Plus a quiet mode for a coordinator driving waves: `wsm lease quiet [--until T]` (the holder keeps the role, wake batches queue, the inbox line still shows them).
5. **The person's filter**, per space: `asks: {review: person|none}` in `space.yml`, accepted at a terminal like `approvals:` (04). With `person`, an outgoing ask or answer waits in the person's `anfs inbox` (STEP `ask`) to send, edit (`anfs inbox edit <id>` opens `$EDITOR`) or drop. Default `none` for plain asks (the person is told, not asked), `person` for dialogue rounds (07b). Open question 1.
6. **"I'm about to work around anfs":** AGENTS.md and the anfs skill tell agents in any space that before writing a workaround for a missing anfs feature, they `anfs ask anfs-dev "<what and why>"` with their workaround as the default.
7. **The coordinator role announced to the person** (cnfs: it "arrived unannounced"): SessionStart's output also goes to the terminal (the hook's `systemMessage`), once per claim: "this session is anfs-dev's coordinator; ANFS_COORDINATOR=off claude to opt out". The status line already shows `role: coordinator`.
8. `anfs inbox` shows asks addressed to the person (`--to person`); the ui's inbox panel (04b) later.

### 07b: decision dialogues, a structured ask

1. `anfs decision open "<question>" --with <space>[/<role>]... --owner <space> [--link ...] [--by T]` makes a record and asks every participant, the owner included, for a **position**, in parallel and **blind**: no position is shown to another side until all are in or the round's deadline passes.
2. **A position has a fixed form:** what this layer needs; what it can concede; what is a one-way door for it; its default if nobody decides. `anfs decision position <id> --needs ... --concedes ... --one-way ... --default ...` (or a file).
3. **Rounds:** after the reveal, up to 2 more rounds (3 in all), each side answering the others; then the owner drafts a proposal: the decision, what each side conceded, what is still open.
4. **Who decides, by reversibility:** if any position names a one-way door the proposal touches, the person decides (the inbox, STEP `decision`); otherwise the owner does, and the person is told.
5. **The person's filter:** with `review: person` (the default for dialogues while this is new), each round's text waits for the person to send, edit or drop before the other sides see it.
6. **Delegation:** a participant may hand its round to a sub-agent with the relevant context; the record says who wrote it.
7. **The record:** the transcript and the decision in the owner's docs (`decisions/<id>.md`, ADR-shaped, linked from its ROADMAP's "Decisions already made"); `decision.*` events in every participant's log; each participant adds a one-line pointer in its own decision log (its own job, not anfsd's).
8. **On anfs's side,** whoever owns the contract answers: for now anfs-dev's coordinator, later the package's maintainer role.

### 07c: contracts consumers declare

1. A consumer lists what it depends on in `space.yml`: `contracts: [core/pcm: [commands, provision-hook, env-naming], core/stack: [x-pcm], core/wsm: [specs, space.yml], core/anfs: [report]]`.
2. A provider names its contracts in `package.yml`: `contracts: {commands: [home/.local/bin/pcm, ...], provision-hook: [...]}` (paths whose change touches the contract).
3. When a plan, a job's diff or a report touches a contract's paths, anfsd emits `contract.touched` with the spaces that listed it, and the provider's coordinator is told to open an ask or a dialogue with them. No automatic dialogues in 07c: a notice, a lookup, not inference.
4. Risk scoring (also wanted for auto-approval, dev-speed decision 6) waits until there are enough dialogues to calibrate it.

## The first real use

- After 07a: the open design reports r-20261022-4 (space setup) and r-20261022-7 (deploy) become asks to cnfs, or a dialogue once 07b lands.
- After 07b: agents/05's `io.cnfs.*` profile (cnfs's partitia S9, parked waiting for it): Rails notification names to types, the 4 KB limit and single append with several processes, spool vs NATS in development, who owns `io.cnfs.<engine>`.

## Open questions for the person

1. **The filter's default:** plain asks flow (`review: none`, the person told) and dialogue rounds are held for the person (`review: person`). **Pick: as stated**; cnfs asked for the filter, the person must not become the bottleneck.
2. **Defaults when nobody answers:** the asker's default applies at `--by` (24 h unless given). **Pick: yes**; an ask without a default is refused.
3. **Where the record lives:** STATE of the asker's space, with events in both logs. **Pick: yes**; one record, two logs.
4. **Asks from dispatched runs:** not in 07a; a run that needs a decision already ends `needs-decision` (outcomes). **Pick: not yet.**
5. **Quiet mode** for a coordinator driving waves (`wsm lease quiet`). **Pick: yes, in 07a.**
6. **Order:** 07a now (after `slow-tag` and `post-merge` merge), 07b after the person has seen a few real asks, 07c with 07b. **Pick: yes.**
7. **The ask/answer events across hosts** (cnfs on another machine later): out of scope; the bus already carries any space's events, and cross-host delivery is the bus's job, not 07's.

## Done when (07a)

- An ask from cnfs/partitia to anfs-dev and back works end to end on this Mac with the coordinators woken; an unanswered ask applies its default; a held ask waits in the person's inbox and can be edited or dropped; core's full suite passes; `07a-log.md` beside this plan.

## Log

### 2026-10-24

Parked (BACKLOG.md's entry on the other Mac, 740ec94): with cnfs's feedback
(`~/spaces/cnfs/partitia/doc/notes/2026-10-24-decision-dialogues-feedback.md`). The person's call:
too few real interactions yet to fix a contract. Agents note candidates instead (`anfs interaction
note`, the `anfs-interactions` skill: [records/roi3zadogj-dev-speed/interactions.md](roi3zadogj-dev-speed/interactions.md));
revisit 07 when there are enough of them (about 20, or in three weeks), and shape it from what
they show.
