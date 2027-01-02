---
type: item
id: anfs-qhu8q
title: "Evaluate: chat as a first-class client of the anfs Studio (Slack, Teams, Google Chat and others)"
kind: plan
state: draft
unit_id: 4oxn1ouk65
needs: person
name: diner
created_at: "2026-12-25T09:52:06+08:00"
generated: {by: claude-code, at: "2026-12-25T09:51:31+08:00"}
---

# Evaluate: chat as a first-class client of the anfs Studio (Slack, Teams, Google Chat and others)

## Spec

The person, 2026-12-25: an installation has many organisations, and a person at the cockpit uses
the whole as the anfs Studio (a proposed term, question 11). Chat should be a first-class way
to work with it: our own chat in the dashboard (kernel `containers/ui`, Roda + Phlex) and the
platforms (Slack, Microsoft Teams, Google Chat, and others worth it), at 2026's state of the art,
not the channel bots of five years ago. Focus: integrate (which platforms, how), lift (what their
agent features teach), and the architecture.

## Plan

Each platform in full, with its sources and dates, the read of our side, and the baseline:
[the research](anfs-qhu8q-evaluate-chat-as-a-first-class-client-of.research.md).

Verdict. Chat is one more client of the toolkit API, like the dashboard: the command first,
then the chat on top, calling the CLI through RPC with its grant, never logic of its own. Core
holds one chat contract and the person's protocol (the ask, its `Rec:`, the answers table); each
platform is a stack package, an adapter on the bus. Our own chat in the dashboard comes first, as
the reference client and the only place a tier-3 go completes. Slack is the first vendor: an
internal app over Socket Mode needs no public endpoint, and its 2025-26 agent APIs (agent
sessions with a `suspended` "needs input" state, streamed replies, the agent view) are the closest
match to how a coordinator waits on the person. Teams is last: it still needs a public HTTPS
endpoint and has no Ruby SDK.

| Platform | Model, late 2026 | Outbound-only | Ruby | Admin friction | Cost | Ease |
|---|---|---|---|---|---|---|
| Our dashboard chat | a Phlex page, Turbo Streams, Web Push (anfs-k8nhl) | yes, the tailnet | ours | none | none | 4: the parts exist |
| Slack | internal app, Socket Mode, Block Kit, agent sessions, streaming, agent view | yes (Socket Mode; no Marketplace listing) | slack-ruby-client 3.4.0 (2026-11-24); Socket Mode ours | low: our own workspace | Free: 10 apps, 90 days' history; Pro $8.75/person/month | 4 |
| Discord | gateway WebSocket, Components V2, slash commands, threads | yes | discordrb 3.8.0 (2026-06-19) | none | free | 4, personal or community |
| Mattermost | self-hosted, bot account, WebSocket + REST, Blocks, dialogs | yes, nothing public | none maintained: a thin client | our own server | Team Edition free under 250 people | 4 |
| Google Chat | Chat app as a Workspace add-on, Cloud Pub/Sub pull, cards v2 | yes (Pub/Sub; no dialogs) | google-apis-chat_v1 (2026-12-06), google-cloud-pubsub (2026-11-03) | medium: Workspace, a billed Cloud project | Workspace ~$7-8/person/month | 3 |
| Zulip | long-poll events, stream + topic, zform widgets | yes | zulip-client 0.2.6, third-party | our own server | free self-hosted | 3 |
| Teams | Teams SDK, M365 Agents SDK, Adaptive Cards `Action.Execute` | no: public HTTPS required | none (bot_framework, 2017) | high: a work org, upload policy | an M365 plan | 2 |
| Matrix / Element | `/sync`, no buttons in the spec, E2EE for bots is hard | yes | matrix_sdk 2.8.0 (2022) | our own server | free | 2 |
| Rocket.Chat | REST + WebSocket, UIKit only from a TypeScript app | yes | rocketchat 0.4.1, REST only | our own server | Starter free under 50 | 2 |
| Telegram | Bot API, `getUpdates`, inline keyboards, private-chat topics, draft streaming | yes | telegram-bot-ruby 2.10.0 (2026-11-22) | none | free | 5 for one person; cloud, no team model |
| Signal | signal-cli, unofficial linked phone | yes | none | n/a | free | 2 |
| WhatsApp | Cloud API, public webhook; general AI assistants barred from 2026-01-15 (*unsure*) | no | none | Meta verification | per message | 1 |

What chat can enable (where the person's speed and context meet the agents'):

1. Asks as interactive messages. A question renders as its address (`cabbage Q3`), 2-4 lines,
   `Rec:` and buttons (y, n with a why, a/b/c, kiv, ?, skip); the tap is `dsm answer`. The person's
   protocol, one ask at a time, finally works away from the terminal (dsm questions, aliases
   anfs-w6ker, the answers table).
2. Batches with `y all`. An item's numbered questions as one card with a toggle each; `y all`
   takes every tier-1 and tier-2 recommendation and never a tier-3 one. The terminal's rule holds
   unchanged on every client (the three tiers).
3. Approvals, tier by tier. `approval.requested` posts with Approve and Refuse for tier 2;
   tier 3 posts what is lost and the way back, and a link to the Studio's page, where the go
   completes behind the tailnet login (a passkey once anfs-3u87v lands). One tap clears what the
   person would clear anyway, and the damaging stays behind a second factor (`agm message answer`,
   `anfsd.approvals`).
4. A thread is a message thread. A coordinator's question opens a chat thread whose id is the
   message thread's (`--reply-to`, anfs-1yo3j); the person's reply there is the answer that wakes
   exactly that waiting thread. The coordinator holds a dozen open questions without polling
   (anfs-1yo3j's waiting state, anfs-y3c91's superpower 2).
5. Delivery where the person is. One place at a time: the dashboard when it has focus, the
   terminal when attached, else chat on the phone, then Web Push; quiet hours, urgency by tier.
   Nothing is said three times on three screens (`anfs notify`'s channels, routes, anfs-k8nhl).
6. A channel per space, a DM for the protocol. A space's channel carries its coordinator's
   work and events; the person's DM carries the asks one at a time and an organisation's channel
   the digests. The Studio's shape, organisations holding spaces, becomes the chat's shape
   (the person's message there is `agm session send`, or `agm message send` while none holds it).
7. The agents' replies, held. Background agents' reports come in one line each, never in
   the middle of a run of questions; `agents` and `agent 2` work as buttons and words. This is
   the person's protocol, which no platform offers as it is.
8. Digests and reports. rsm's periodic report (anfs-rthj0) posts as a short digest: done,
   waiting on the person, blocked, per space, at the person's time. The weekly summary becomes
   something read on a phone, with a link to the full report.
9. Status at a glance. A pinned or home view per space: who holds the coordinator, its state
   (working, waiting on the person, idle), what waits (`agm message count`), runs and spend;
   Slack's agent session status shows "waiting" natively. It answers "where are we" without a
   terminal (`agm session show`, anfs-y3c91 rows 8 and 17).
10. Words and voice. The phone's dictation or a voice note goes through the same parser as
    the terminal (`wro23 Q7 y`, "on cabbage, question 3, yes"), echoed back before it applies.
    One-word aliases were made for exactly this (anfs-w6ker).
11. Talk before answering. A question's thread is a conversation with the coordinator (the
    chat on a question, anfs-hzhgq), ending in an answer written back. The person consults the
    agent where they already are (anfs-d7ph7 for the dashboard's version).
12. Events into the space's channel. Errors and alerts (anfs-xakrh, anfs-l0jgc's webhook
    sources) post with "tell the coordinator" and "file it" buttons; a run that fails or waits
    on the person posts too. The space's channel is its operations view (the events REGISTRY).
13. Other people in a space. A colleague joins a space's channel with a grant of their own:
    read, and answers to questions addressed to them (dsm's `to:`), never approvals. This is the
    seam between an agent-native department and people at their own speed (anfs-3ykjw).
14. Chat as an event source. A message in a mapped channel arrives as an event on the bus,
    so a coordinator wakes on it like any other (`agm.coordinator.wake`, anfs-l0jgc). People who
    never open the dashboard still reach the space.

Never over a third-party chat: secret values, credentials or `.env` content (names only);
a tier-3 go without the Studio's second factor; file content and diffs of a private repository
unless the space's chat block allows it (summaries by default). Bot traffic on every vendor here
is readable by the vendor (no end-to-end encryption for bots), so a post is a publication.

Architecture.

- Core, the chat contract (no vendor, no extension named): a conversation (a space's, an
  organisation's, the person's DM); a post rendered from what already exists (`agm message show
  --json` says what a message is and how to answer it; dsm's questions; reports); actions, each
  a CLI call with its tier; identities, a chat account mapped to a person and a grant; the
  answers parser shared with the terminal. Delivery choice is a route (presence, quiet hours).
- A stack package per platform (`slack`, later `mattermost`, `google-chat`) in extensions:
  a user service holding the outbound connection, a bus participant, rendering posts to Block
  Kit or cards and turning a tap into the CLI call over RPC with its grant; its tokens through
  fnox; its block in space.yml maps channels to spaces.
- Our dashboard's chat, the reference client: the same contract, tested end to end first,
  and the only client where tier 3 completes.
- Ruby: yes. The adapters are small and live beside the dashboard and bosun; Slack has an
  active Web API gem and our Socket Mode loop is a few hundred lines; Google's gems are
  official; Teams would be hand-rolled (JWT and REST), one more reason it is last.

Risks. The Mac asleep drops the socket: a tap gets no ack within 3 s and fails, and Slack
drops events more than 2 h late (whether Delayed Events covers Socket Mode is *unsure*); the
adapter belongs on an always-on fleet node once one exists. Vendor churn (Slack deprecates its
`assistant_view` in Feb 2027; Teams renamed its SDKs twice in two years). A chat account taken
over can answer tier 1 and 2 (hence tier 3 off chat, and a per-space allow list). Slack's agent
features may need a paid plan or the free developer sandbox (*unsure*). Presence from the
platforms (Slack `users.getPresence`) is *unsure* and the Mac's idle time is a guess: delivery
must fail towards the person, never towards silence. The name Studio is crowded (Copilot Studio,
Android Studio, LM Studio): it works only as "the anfs Studio".

Staged path.

1. The contract: posts, actions and tiers from `agm message show --json` and dsm's questions;
   the answers parser as one library; after anfs-1yo3j (threads, question and answer kinds) and
   anfs-gptfs (the REST grammar). Unit: agents.
2. The dashboard's chat: the person's DM with each coordinator, asks as cards, Web Push to the
   phone, tier 3 here. Unit: ui.
3. The Slack package: Socket Mode, a channel per space, asks, approvals, threads, agent session
   status, digests. Unit: agents.
4. Delivery routes (where the person is, quiet hours), words and voice, other people with grants.
5. A second vendor (Mattermost on the tailnet, or Google Chat over Pub/Sub) to prove the contract
   is vendor-free.

**Needs the person:**

1. Chat is a client like the dashboard: core holds one chat contract (conversations, posts from
   `agm message show` and dsm's questions, actions as CLI calls over RPC with a grant, the tiers),
   each platform is a stack package, and core never names a vendor? Recommendation: yes.
2. Our own chat in the dashboard first, as the reference client and the conversation behind a
   question (anfs-hzhgq, anfs-d7ph7), before any vendor? Recommendation: yes.
3. Slack as the first vendor: an internal app in a workspace of the person's, Socket Mode, built
   on the agent view and agent sessions only (not `assistant_view`)? Recommendation: yes.
4. The adapters in Ruby: slack-ruby-client for the Web API and our own Socket Mode loop, rather
   than a Bolt service in Python or JS? Recommendation: yes.
5. After Slack: Mattermost Team Edition on the tailnet for organisations that keep chat in house,
   Google Chat over Pub/Sub when a Workspace organisation asks, Teams only on request (its public
   endpoint is then a tier-3 decision), Telegram as a later personal channel, Matrix, Rocket.Chat,
   Signal and WhatsApp not at all? Recommendation: yes.
6. A tier-3 go never completes in third-party chat: the post links to the Studio's page (tailnet
   login, a passkey after anfs-3u87v), and `y all` skips tier 3 there as in the terminal?
   Recommendation: yes.
7. Never over chat: secret values, credentials, `.env` content; diffs and file content only as
   summaries unless a space's chat block allows more? Recommendation: yes.
8. The shape: a channel per space, an organisation's channel for its digests, the person's DM for
   the asks one at a time, a chat thread for each message thread (anfs-1yo3j)? Recommendation: yes.
9. Delivery one place at a time, as a route: the dashboard with focus, the terminal attached, else
   chat on the phone, then Web Push, with quiet hours and urgency by tier? Recommendation: yes.
10. Other people in a space's channel get their own grant (read, and answers to questions
    addressed to them, never approvals), at stage 4 and not before? Recommendation: yes.
11. "Studio" as a consumers' glossary term, settled through the domain-modeling skill: "the
    anfs Studio: the whole of an installation as a person works with it, its organisations,
    spaces and coordinators, through any client (the dashboard, a terminal, chat)"; the dashboard
    keeps its name as one client of it, and "installation" is settled with it? Recommendation: yes.
12. File the staged path's five stages as items (stage 1 in agents after anfs-1yo3j, stage 2 in
    ui, stage 3 in agents), drafts, nothing started? Recommendation: yes.

Follow-ups proposed (not filed): the five stages above, each a plan; an idea in ui for the
dashboard's chat page shapes (the ux-design skill's pictures first).

Follow (for anfs-pu32, proposed): follow Slack's developer changelog (agent APIs, Socket Mode
and Delayed Events) and Microsoft's Teams SDK (whether an outbound mode ever ships).

Sources: in [the research](anfs-qhu8q-evaluate-chat-as-a-first-class-client-of.research.md), each with the date read (2026-12-25).
