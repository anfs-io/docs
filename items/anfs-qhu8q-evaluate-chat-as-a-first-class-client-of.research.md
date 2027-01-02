---
type: document
kind: research
created_at: "2026-12-25T09:52:06+08:00"
description: "Chat is a client of the toolkit API: one core contract, a stack package per platform, our dashboard first, Slack over Socket Mode the first vendor, Teams last"
generated: {by: claude-code, at: "2026-12-25T09:51:35+08:00"}
---

# Research: Evaluate: chat as a first-class client of the anfs Studio (Slack, Teams, Google Chat and others)

For [anfs-qhu8q](anfs-qhu8q-evaluate-chat-as-a-first-class-client-of.md).


Read 2026-12-25, public pages only, nothing signed up for or installed. Gem dates from
`https://rubygems.org/api/v1/versions/<gem>.json`; repositories' activity from GitHub's API. A
claim from memory or a secondary page is *unsure*.

### Our side, read first

- `agm help coordinator`: a space's one standing position, its lease, `agm session send`,
  the wake set (`agm.coordinator.wake`: approvals, runs that end or wait on the person, messages).
- `agm message` (ls, show, answer, send, count): `show` already says what a message is and how
  to answer it, the natural source of a chat post; the events REGISTRY has `message.sent`,
  `message.answered`, `agent.message`, `approval.requested|given|refused|expired`, `run.*`.
- The person's protocol (the ask, `Rec:`, the answers table with voice forms, the agents'
  replies held, the three tiers), and this space's `anfsd.approvals` (merge, install, push: person).
- dsm's questions and aliases (anfs-w6ker, done); anfs-1yo3j (threads, question and answer kinds,
  waiting as a session state: decided, yes to all); anfs-y3c91 (bosun's superpowers: event-native,
  many conversations); anfs-k8nhl (the installed web app, Web Push and `anfs notify`'s channels:
  built); anfs-l0jgc and anfs-xakrh (webhook sources as declared handlers, jq mappings);
  anfs-rthj0 (periodic reports); anfs-3ykjw (the seam: channel adapters as stack, Slack or Teams);
  anfs-d7ph7 and anfs-hzhgq (a chat in the dashboard, a chat on a question: deferred, open);
  anfs-sezza (Start as an approval typed in chat); anfs-3u87v (the dashboard's auth: Tailscale
  identity, passkeys later); the glossaries (message, notification, grant, route, the dashboard).
- Baseline: no earlier evaluation of chat platforms; anfs-mwz3 (Orca) and anfs-a36l (Base44) note
  rivals' Slack and WhatsApp bots, hosted, not local-first.

### Slack (ease 4)

The integration model is an app with a manifest, a bot token (`xoxb-`) and, for Socket Mode, an
app-level token (`xapp-`, `connections:write`) that opens an outbound WebSocket
(`apps.connections.open`): events, slash commands, buttons, App Home and modals all arrive over
it, each acked by `envelope_id`, up to 10 connections, the URL refreshed every few hours; a Socket
Mode app cannot be listed in the Marketplace, which an internal app does not need
(https://docs.slack.dev/apis/events-api/using-socket-mode/, undated). The HTTP Events API instead
needs a public endpoint answering in 3 s (https://docs.slack.dev/apis/events-api/, undated);
Delayed Events replays missed events hourly for 24 h, and without it events more than 2 h late
are dropped, its Socket Mode coverage not stated
(https://docs.slack.dev/changelog/2026/02/05/retry-events-feature, 2026-02-05). The agent
surface is the state of the art: streamed replies (`chat.startStream`, `appendStream`,
`stopStream`, feedback buttons; https://docs.slack.dev/changelog/2025/10/7/chat-streaming,
2025-10-07); agent sessions with processing, active, suspended ("needs user input") and
closed, a native stop button, `agents.sessions.setStatus` replacing `assistant.threads.setStatus`
(https://docs.slack.dev/ai/agent-sessions, undated); the agent view, with `assistant_view`
deprecated in Feb 2027 (https://docs.slack.dev/changelog/2026/08/20/agent-updates, 2026-08-20);
an agent's tab of recurring work in its DM (https://docs.slack.dev/changelog/2026/11/18/agent-tasks-tab,
2026-11-18). Slack's MCP server (GA 2026-02-17, `https://mcp.slack.com/mcp`, user tokens, admin
approval) is for agents reading Slack, not a front end
(https://docs.slack.dev/changelog/2026/02/17/slack-mcp). Workflow custom steps are Bolt-only and
not on the Free plan (https://docs.slack.dev/workflows/workflow-steps, undated). Rate limits are
tiered per method (about 1 post a second per channel); the 2025-05-29 cut of
`conversations.history` to 1 request a minute hits unlisted distributed apps only, internal apps
are exempt (https://docs.slack.dev/changelog/2025/05/29/rate-limit-changes-for-non-marketplace-apps,
https://docs.slack.dev/changelog/2025/06/03/rate-limits-clarity). Members install apps unless an
admin turns approval on (https://slack.com/help/articles/360024269514, undated). Plans
(https://slack.com/pricing, read 2026-12-25): Free has 90 days' history and at most 10 apps; Pro
$8.75 a person a month ($7.25 yearly); "some AI features require a paid plan", the developer
sandbox the free route (https://docs.slack.dev/ai/developing-agents). Ruby is unofficial: Bolt is
JS, Python and Java (https://docs.slack.dev/tools/); slack-ruby-client 3.4.0 (2026-11-24, commits
to 2026-12-24) covers the Web API but not Socket Mode (issue #414, open); slack_socket_mode_bot
0.9.5 (2026-12-17) and bolt_rb 0.5.0 (2026-09-17, "no active support") exist. Ease 4: outbound,
the richest agent model, an active gem; minus our own Socket Mode loop and the Mac's sleep.

### Microsoft Teams (ease 2)

The Bot Framework SDK is archived and its support ended 2025-12-31
(https://learn.microsoft.com/en-us/bot-framework/resources-support, 2025-12-16); its successors are
the Microsoft 365 Agents SDK, multi-channel, in C#, JS and Python
(https://learn.microsoft.com/en-us/microsoft-365/agents-sdk/agents-sdk-overview, 2026-10-16), and
the Teams SDK (once the Teams AI library) in TypeScript, C# and Python
(https://learn.microsoft.com/en-us/microsoftteams/platform/teams-sdk/, 2026-12-09). Registration is
an Entra app, an Agent Communication Service registration (Teams-managed needs no Azure) and a
manifest (https://learn.microsoft.com/en-us/microsoftteams/platform/agents-in-teams/choose-agent-registration-type,
2026-11-09). The blocker: "Teams can only communicate with an agent runtime that's reachable from
the public Internet"; dev tunnels are for development
(https://learn.microsoft.com/en-us/MicrosoftTeams/platform/agents-in-teams/quickstart-create-agent-teams-sdk,
2026-09-01); for us that means Tailscale Funnel or a Cloudflare tunnel, beyond this host (*unsure*:
not in Microsoft's docs). Graph's `chatMessage` send works without a bot but posts as the person,
with no card actions (https://learn.microsoft.com/en-us/graph/api/chat-post-messages, 2026-05-19).
Adaptive Cards' `Action.Execute` is the button model
(https://learn.microsoft.com/en-us/microsoftteams/platform/task-modules-and-cards/cards/universal-actions-for-adaptive-cards/work-with-universal-actions-for-adaptive-cards).
Office 365 connectors retired 2026-05-18 to 22, Workflows webhooks one-way in their place
(https://devblogs.microsoft.com/microsoft365dev/retirement-of-office-365-connectors-within-microsoft-teams/,
updated 2026-04-14). MCP is GA in Copilot Studio (2025-05-29) and in declarative agents
(https://devblogs.microsoft.com/microsoft365dev/build-declarative-agents-for-microsoft-365-copilot-with-mcp/,
2025-12-15), with the server reachable from Microsoft's cloud. A work org must allow custom app
upload (https://learn.microsoft.com/en-us/microsoftteams/teams-custom-app-policies-and-settings).
Limits: 7 requests a second and 1,800 an hour per agent per conversation
(https://learn.microsoft.com/en-us/microsoftteams/platform/bots/how-to/rate-limit, 2026-12-11);
Bot Service standard channels are free (https://azure.microsoft.com/en-us/pricing/details/bot-services/).
No Ruby: the `bot_framework` gem's last release was 2017-04-30. Ease 2: no outbound mode, a work
org with an upload policy, no Ruby.

### Google Chat (ease 3)

A Chat app connects by an HTTPS endpoint, Apps Script, Dialogflow or a Cloud Pub/Sub topic
(https://developers.google.com/workspace/chat/configure-chat-api); with Pub/Sub the app pulls
"through the firewall", outbound only, but answers asynchronously, without dialogs, patching a
card instead of updating it (https://developers.google.com/workspace/chat/quickstart/pub-sub), and
the same holds for Chat apps built as Workspace add-ons
(https://developers.google.com/workspace/add-ons/chat/quickstart-pubsub), the default since the GA
of 2025-07-31 (https://workspaceupdates.googleblog.com/2025/07/build-and-deploy-single-app-across-chat.html).
The `chat.bot` scope needs no admin approval; `chat.app.*` scopes do
(https://developers.google.com/workspace/chat/authenticate-authorize). It needs a Cloud project
with billing, a Business or Enterprise Workspace account to build, and visibility to named people
or groups; personal accounts use only published apps (*unsure*). Limits: 1 write a second per
space (https://developers.google.com/workspace/chat/limits). Google runs a Chat MCP server for
agents acting as a person (https://developers.google.com/workspace/chat/api/guides/configure-mcp-server).
Workspace from about $7-8 a person a month (https://workspace.google.com/pricing, region-priced,
*unsure* in USD). Ruby is official: google-apis-chat_v1 0.161.0 (2026-12-06), google-cloud-pubsub
3.5.1 (2026-11-03), googleauth 1.18.0 (2026-12-17). Ease 3 for us: outbound and official gems, but
a paid Workspace and a billed project for one person, and no dialogs.

### Discord (ease 4, personal or community)

Bots connect over the outbound gateway WebSocket; an HTTP interactions endpoint is optional
(https://docs.discord.com/developers/interactions/overview). Components V2 is the richest button
and modal model of all, still growing (overflow menus 2026-12-17, checkbox groups in modals
2026-02-12; https://docs.discord.com/developers/changelog). 50 requests a second per bot
(https://docs.discord.com/developers/topics/rate-limits); free; cloud only. discordrb 3.8.0
(2026-06-19), its Components V2 coverage unclear. A work org rarely lives there.

### Mattermost (ease 4, self-hosted)

On our own server on the tailnet: a bot account with a token, events over the WebSocket API, posts
over REST v4 (https://docs.mattermost.com/api/reference/mattermost-api); Mattermost Blocks are the
button model, and a click is posted server to server to our URL, so nothing is public
(https://docs.mattermost.com/developers/integrate/reference/mm-blocks); dialogs from a
`trigger_id`. Team Edition is free and open source under 250 people since v11; "Entry" caps
history at 10,000 messages (https://docs.mattermost.com/product-overview/editions-and-offerings).
The Agents plugin's MCP server and tool approval policies (ask every time, auto in DMs, auto
everywhere) are Enterprise (https://docs.mattermost.com/agents/docs/mcp_integrations), a pattern
to lift rather than adopt. The free push proxy is "not recommended for production"
(https://docs.mattermost.com/deploy/mobile-hpns.html). No maintained Ruby gem: a thin client.

### Zulip (ease 3)

Long-polled event queues work outbound (https://zulip.com/api/register-queue); stream and topic is
the best threading model for one thread per item; buttons are only the "zform" widget, whose click
comes back as text (https://github.com/zulip/zulip/blob/main/docs/subsystems/widgets.md, 2018).
Server 13.5 (2026-12-11); no official MCP. Self-hosted free with pushes for 10 people
(https://zulip.com/plans/). zulip-client 0.2.6 (2026-03-09), third-party.

### Matrix / Element (ease 2)

`/sync` is outbound and a homeserver can live on the tailnet, but the spec has no buttons (polls,
MSC3381, still unstable: https://github.com/matrix-org/matrix-spec-proposals/pull/3381), threads
are partial in Element X (https://element.io/blog/element-x-and-pro-updates-a-glimpse-into-the-future/,
2025-11-12), and a bot in an encrypted room needs a full crypto stack
(https://turt2live.github.io/matrix-bot-sdk/tutorial-encryption.html). matrix_sdk 2.8.0 (2022).

### Rocket.Chat (ease 2)

Realtime is WebSocket-only from 9.1, DDP method calls deprecated, REST recommended
(https://docs.rocket.chat/docs/realtime-api, 2026-12-08); buttons come only from a TypeScript
Apps-Engine app (https://developer.rocket.chat/docs/action-buttons); its MCP server is alpha and
paid (https://docs.rocket.chat/docs/mcp-server, 2026-12-10); pushes need Rocket.Chat Cloud
registration (https://docs.rocket.chat/docs/push). rocketchat 0.4.1 (2026-04-16), REST only.

### Telegram, Signal, WhatsApp

- Telegram (5, cloud): `getUpdates` long polling, inline keyboards, private-chat topics, draft
  streaming (Bot API 10.3, 2026-08-24) (https://core.telegram.org/bots/api-changelog,
  https://core.telegram.org/bots/faq); bot chats are not end-to-end encrypted; telegram-bot-ruby
  2.10.0 (2026-11-22). The quickest personal channel; no organisation model.
- Signal (2): no official bot API; signal-cli runs as a linked phone, needs Java 25, stops
  working when two months behind (https://github.com/AsamK/signal-cli); no buttons.
- WhatsApp (1): the Cloud API's webhook must be public HTTPS
  (https://developers.facebook.com/docs/graph-api/webhooks/getting-started), Meta's review applies,
  and general-purpose AI assistants are barred from the Business API from 2026-01-15 (secondary:
  https://techcrunch.com/2025/10/18/whatssapp-changes-its-terms-to-bar-general-purpose-chatbots-from-its-platform/).

### What to lift

1. Slack's agent session states (processing, active, suspended for "needs input", closed) as the
   chat contract's coordinator states, the same as herdr's working, blocked, done, idle
   (anfs-y3c91 row 8).
2. Mattermost's tool approval policies (ask every time, auto in a DM, auto everywhere) as the
   shape of a space's chat block's allow list per tier.
3. Discord's and Slack's 3-second ack: every adapter acks first and answers after, so a slow CLI
   call never fails a tap.
4. Zulip's stream and topic: a space's channel with one topic per item, where a platform has it.
