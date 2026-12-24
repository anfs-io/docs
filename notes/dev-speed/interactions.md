# Collecting candidates for multi-agent, multi-layer interactions

2026-10-24, the person's proposal, instead of building agents/07 now: we have had few real interactions between the layers; they show the direction but not enough to fix a contract. So agents note candidates as they meet them, and 07 is shaped later from real cases. The measure is ROT, return on tokens: where a structured exchange between agents or layers would have paid for its tokens in a better or faster result.

Job `interactions`, repos core, docs.

## 1. `anfs interaction note` and `ls`

- `anfs interaction note --kind ask|dialogue|relay|workaround|other --layers <a,b,...> --what "<one line>" [--why "<why a structured exchange would pay>"] [--cost "<what it cost as it happened: person relays, days waiting, tokens, rework>"] [--rot high|medium|low] [--link <path|url|id>]...` appends one line to `${XDG_STATE_HOME:-~/.local/state}/anfs/interactions/<YYYY-MM>.jsonl` (our jsonl standard, one O_APPEND write, under 4 KB): `at`, `id` (UUIDv7 or the events' id form), the space and role it is run from (as `anfs report` resolves them; host scope outside a space), the session when known (`CLAUDE_CODE_SESSION_ID`), and the fields given. `--kind` and `--layers` and `--what` are required.
- `anfs interaction ls [--since WHEN] [--kind K] [--layer L] [--json]` prints them, newest last: `AT SPACE KIND LAYERS ROT WHAT`, then `N candidates` (a footer like the inbox's).
- Works inside a dispatched run? STATE is outside the run's sandbox; in a run, print what would be noted and exit 0 with a warning (no spool type for it yet). Interactive sessions in any space are the main writers.
- No event type yet (anfs-io/events is waiting for the person's v1.1.0 tag); the file is the record.
- bats tests with a temp HOME and every state path redirected; AGENTS.md; docs COMMANDS.md.

## 2. A global skill: `anfs-interactions`

- Shipped in core's `skills/` beside `anfs-bug-report` (installed for every space by psm). Its description makes it load when an agent meets one of these:
  - it is about to write a workaround for something another layer (anfs, a stack, a provider) should offer;
  - a design question that affects another layer, or a decision that would be hard to undo for one;
  - the person relays messages between sessions or tools (Claude Desktop, another space's agent) to reach a design;
  - a report or request that is really a design question (it has sat, or it needs the other side's context);
  - a protocol or contract between layers changed under it (the churn cnfs saw);
  - it had to guess at another layer's intent, or asked the person to ask.
- What it says: note it with `anfs interaction note` (one line, honest about cost and ROT), then carry on as usual: noting changes nothing in the current work, asks nobody, and needs no approval. Don't note bugs that a report handles well, and don't note the same thing twice in a session.
- Examples drawn from the seed below.

## 3. The seed

After the merge, the coordinator notes the cases already known (cnfs's feedback §1 and the person's relays): the design relays between anfs-dev and Claude Desktop (bus, agent-native, the listener cursor); the coordinator role arriving in cnfs unannounced; the reporting protocol changing three times in a day; agents/05's `io.cnfs.*` profile (parked as partitia S9); r-20261022-4 space setup and r-20261022-7 deploy as reports that are design questions; the space-ids request and the S9 handoff as direct messages; this very feedback request. And cnfs is told the skill exists.

## Done when

- The command and skill are merged and installed (`psm upgrade` or what installs core's skills), the seed is noted, and `anfs interaction ls` shows it. Revisit agents/07 when there are about 20 candidates or in three weeks.
