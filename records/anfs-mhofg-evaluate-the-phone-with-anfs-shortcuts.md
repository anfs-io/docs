---
type: item
id: anfs-mhofg
title: "Evaluate: the phone with anfs (Shortcuts, Siri, push, the PWA, Remote Control; AppleScript)"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: pocket
created_at: "2026-12-27T10:50:33+08:00"
generated: {by: claude-code, at: "2026-12-27T10:50:25+08:00"}
---

# Evaluate: the phone with anfs (Shortcuts, Siri, push, the PWA, Remote Control; AppleScript)

## Summary

AppleScript is the wrong layer for this. It runs only on the Mac, and anfs is already a CLI on the
Mac, so anything AppleScript could do there the CLI does better. On the phone the levers are Shortcuts
(Siri, the Action button, Back Tap, the share sheet, automations), the PWA's Web Push and badge, and the
Claude app's Remote Control push with its `claude://code/<session>` links. The best path from the phone
into anfs is the CLI over SSH on the tailnet, under the toolkit API's grants. Most of the value costs
no code at all: push, the badge and writing from the phone are built (anfs-k8nhl, anfs-0ha10) but
switched off on this Mac. After that, one small command lets a few Shortcuts reach the toolkit
API safely, and voice works through Siri's dictation into commands that already exist. A native iOS
app (widgets, Live Activities, action buttons on notifications) is the one thing that would add more,
and it is not worth building.

Research and sources: the attached research document.

## What anfs offers the phone today

- The ui is an installable web app: a manifest (`standalone`, two shortcuts that iOS ignores), a
  service worker with an offline page, the icon's badge (what waits on you), and "Notify me here"
  (Web Push through `anfs notify`'s web-push channel: a title and a link, nothing else). It is
  served on the tailnet over HTTPS by `tailscale serve`, which proxies to loopback.
- Writes from the tailnet are allowed only for a login in the writers list (the
  `Tailscale-User-Login` header, trusted only through the serve: anfs-0ha10). tsm has no
  `policy` command yet, so the list is `ANFS_UI_WRITERS`, which is unset. The phone is read-only
  today, so ladder (anfs-4ojg) is answered by that design.
- Push is not on. `anfs notify show` reports no VAPID key (`ANFS_SECRETS_CMD` is unset) and 0
  subscriptions. `anfs bus status` reports `notify ok, osascript; no space turns any on`: no
  space has an `anfsd.routes` `notify: person` rule, so even the Mac's own notifications are
  silent.
- What a phone could answer in the ui: dsm's questions (`dsm answer`, the docs plugin's answer
  form). Messages and approvals on the Waiting page show only `agm message answer <id>`, so they
  cannot be answered by tapping.
- The CLI a Shortcut could call: `agm message send|count|answer`, `wim list`, `dsm question ls`,
  `mx show` (a coordinator's window and its Remote Control), and `anfs rpc --grant read|write`,
  the toolkit API as JSON-RPC on stdin (its `--token` is the socket's TCP mode, which is not
  HTTP). macOS's sshd is listening. Tailscale SSH is off, and the macOS GUI build of Tailscale
  cannot serve it anyway.
- The person's asks to the coordinator (`<alias> Q<n>`, answered `y`, `go`, `kiv`) are chat
  text in the Claude Code session, which the phone reaches through Remote Control. They are not
  anfs events, and no anfs notification fires for them.

## What the platform allows (2026)

- An iOS PWA gets Web Push (installed to the Home Screen; the permission asked from a tap),
  Declarative Web Push (18.4+: `navigate` and `app_badge` in the payload), the Badging API
  (updated while handling a push), and notifications that follow Focus. It gets no action
  buttons on a notification, no Web Share Target, no background sync, and no widget or Live
  Activity. Speech recognition in standalone mode is unreliable, but keyboard dictation works in
  any text field. iOS 26 opens every Home Screen site as a web app. Safari 27 added nothing for
  web apps.
- The Claude iOS app offers "Ask Claude" (Siri, the share sheet, Shortcuts), the Action button's
  "Open Claude", Control Center controls, a widget and custom widgets (beta). Its deep links,
  `claude://code/{session-id}` and `https://claude.ai/code/...`, open a Remote Control session.
  It has no "start a voice conversation" intent. Remote Control forwards permission prompts and
  AskUserQuestion to the phone and pushes them when `/config`'s "Push when actions required" and
  "Push when Claude decides" are on. `CLAUDE_CLIENT_PRESENCE_FILE` holds pushes back while you
  are present. Delivery is reported to be unreliable at times.
- Shortcuts' Run Script over SSH takes a key generated in Shortcuts (ed25519, never imported),
  runs one command and returns its output. Tailscale's Shortcuts actions (Connect, Get Status)
  can come first. `shortcuts run <name>` over SSH is the only way to run a Mac shortcut from the
  phone. Dictation inside an Action-button shortcut reportedly falls back to a text field, while
  Siri by phrase dictates.

## The ideas, weighed

| Idea | Value to the person | Effort | Platform limit | Fits "the command, then its ui" |
|---|---|---|---|---|
| Turn on push, rules and writers | High: "needs you" reaches the phone, and taps can answer | Settings only; the keys are the person's (secrets) | One tap opens a page; no buttons on the notification | Yes: all built |
| Claude's push for chat asks, anfs's for its own | High: no double pings; each answer lands where it is typed | None (two `/config` toggles) | Claude's push is reported flaky | Yes |
| Shortcuts over SSH into `anfs rpc` | High for voice: "Hey Siri, what's open", "tell the coordinator…" | Small: one command for a forced-command SSH key, then Shortcuts recipes in docs | A key per phone; Shortcuts holds it | Yes: a command first; Shortcuts are clients like the ui |
| Share-sheet capture | Medium: a link or a thought to the coordinator, filed by it | Tiny once the SSH command exists | No PWA share target, so Shortcuts is the only way | Yes (`agm message send`) |
| Action button: open the coordinator's session | Medium: one press into the live session | Tiny: `mx show --json` gives the session, then `claude://code/<id>` | None known | Yes (mx) |
| Answer messages and approvals on the Waiting page; badge from the push | Medium-high: approvals from the phone by tapping | Small (`agm message answer` exists) | None | Yes |
| Presence: at the Mac or away | Medium: OS notification at the desk, push away; Claude's pushes held back at the desk | Medium: a design question | Focus automations may still ask to run | Yes, if it is a command first |
| Native iOS app, widgets, Live Activities | Notification buttons, a lock-screen count | Large: Swift, App Store, APNs | — | No: a second ui |
| AppleScript for anfs features | Low: the CLI already does it | — | Mac only | No |
| ntfy, Pushover, Bark | Action buttons (some) | Small | A third party's relay; Web Push is already built | No: a second notifier |

**Needs the person:**

1. Turn on what is built. Generate the push keys in your secrets manager and set
   `ANFS_SECRETS_CMD` (the guide `dashboard-app.md`; your hands, because secrets are involved).
   Then an agent adds `anfsd.routes` rules for `message.sent` and `approval.requested` to this
   space's `space.yml` and sets `ANFS_UI_WRITERS` to your tailnet login. You then tap "Notify me
   here" on the phone. Rec: yes.
2. Split the pushes by where the answer goes. Claude's Remote Control push covers the asks in a
   coordinator's chat (turn on its two `/config` toggles). anfs's Web Push covers approvals,
   messages and dsm questions. The same thing is never pushed twice. Rec: yes.
3. File a plan for the phone's Shortcuts. It starts with one command: `anfs rpc` behind a
   forced-command SSH key, one key per grant, restricted to the tailnet (`from=`) with no pty. Then
   four documented Shortcuts: "What's open" (Siri speaks the counts), "Tell the coordinator"
   (dictated, then `agm message send`), "Capture" in the share sheet (a message to the
   coordinator, who files it), and the Action button opening the coordinator's session
   (`mx show`, then `claude://code/<id>`). Rec: yes.
4. Answer messages and approvals on the ui's Waiting page with buttons (`agm message answer`
   through the write grant), and put the count in the push (`app_badge`) so the icon is right
   while the app is closed. Rec: yes.
5. Presence: one signal for whether you are at the Mac or away, set by the Mac's idle state or a
   phone Focus through a Shortcut. It would route `anfs notify` (OS notification or push) and hold
   back Claude's pushes (`CLAUDE_CLIENT_PRESENCE_FILE`). Rec: kiv, until 1–3 are used.
6. Build none of these: a native iOS app, widgets or Live Activities; anfs features in
   AppleScript; a third-party push service. Rec: yes.

## Installing the Shortcuts (the person's question, 2026-12-27)

The person: how would the Shortcuts get onto the phone, as seamlessly as possible, alongside the
PWA? The coordinator's answer:
- A PWA cannot install Shortcuts (no web API), so they are separate from "Add to Home Screen"; the
  closest to seamless is a **Phone page in the ui** listing them, each an **Add** button: a signed
  `.shortcut` file opens Shortcuts' own Add sheet (one tap, one confirm; import questions fill
  anything per phone once). The Mac signs them (`shortcuts sign`, macOS's own), built by a command
  first (`anfs phone ...`), the page on top; versioned with anfs, so the page can say which are
  out of date and re-adding replaces.
- **Pairing first**: Shortcuts' SSH action uses a key it generates on the phone (never imported),
  so the first shortcut sends its public key to the ui (the person's tailnet login, the write
  grant), and the command installs it as a forced-command key (`from=` the tailnet, no pty).
- **What iOS keeps manual**: personal automations (a time, a Focus, a place) are made in the
  Automation tab, pointing at an installed shortcut; the Action button and Back Tap are assigned in
  Settings; Siri needs nothing (a shortcut's name is its phrase). The page says the two steps for each.
- Open: whether a shortcut can be compiled from text (the file format is Apple's, undocumented) or
  is authored once by hand in Shortcuts and exported into the repo; the spike decides.

Asked (answered below):

7. Q3's plan includes the install flow: an `anfs phone` command that pairs a phone and serves
   signed Shortcuts, then the ui's Phone page (Add buttons, pairing first, the manual steps for
   automations, the Action button and Back Tap), the shortcuts versioned with anfs. Rec: yes.

**Decided:** (the person, 2026-12-27) Q7 yes.

## What the Shortcuts could do, harness-neutral (2026-12-27)

The person: when they work through the Claude app the flow is good, but a user whose harness is not
Claude has no Claude endpoint on the phone; harness apps (Codex, Gemini) will have their own, so
the angle is anfs's own facilities, usable from the phone whatever the harness. The coordinator's
view: anfs's channel is already harness-neutral (asks recorded on items, answers by alias, agm
messages, approvals, the document store, events), so the phone talks to anfs, and any harness's
coordinator reads the answer when it wakes; a harness's own app is an extra, never the path.
Shortcuts by what the person does: glance (what's open, by voice; status; a morning brief), answer
(an ask by voice, "venture Q29 yes"; an approval from its push), capture (share sheet, a dictated
idea, a photo as an attachment), tell (a space's coordinator), lookup (an item's summary read
aloud, a search), and context (a Focus or CarPlay: asks read aloud while driving, answered by voice).

Asked (answered below):

8. The phone's path is anfs's own channel, harness-neutral: every Shortcut and the PWA talk to
   anfs (asks on items, answers by alias, agm messages, approvals), so they work the same whatever
   harness runs the coordinator; a harness's own app (Claude's Remote Control) is an extra, never
   required. Rec: yes.

**Decided:** (the person, 2026-12-27) y all: Q1 yes (the push keys are the person's step in their
secrets manager, then an agent adds the routes and the writers); Q2 yes; Q3 yes (a plan, with Q7's
install flow); Q4 yes; Q5 kiv, until Q1-3 are in use; Q6 yes; Q8 yes.

## Log

### 2026-12-27

- Q1 and Q4 built: anfs/technical's anfsd routes tell the person of message.sent and approval.requested (anfs 8a2c084; bus status: 2 rules; anfs bus test sent via osascript); ANFS_UI_WRITERS is the tailnet login; the ui restarted, /rws 200
  Waiting on you: a button per answer a message's kind takes (Approve and Refuse, Redispatch and Dismiss). Each runs agm message answer <id> <answer> --via ui -y as the ui's job; the browser confirms first; writers only; agm's refusal is shown under the buttons (kernel 2f8abbe6). anfs notify send --badge N puts app_badge in the push, and the ui-kit's service worker sets it (sdk 14b4a23, vendored again into ui and fleet-ui).
  Tests: the wim plugin's 114 runs (1 failure, also on main: hides_kind_first); the ui's rake (4 failures, all also on main); webpush.bats and notify.bats 15 of 15; sw_test.mjs 5 of 5; ownership, layering and calls ok.
  Headless check (Playwright's headless shell, a trial ui on the plugin's fixtures) at 1440x900 and 390x844, light and dark: the buttons are 96x36, and 96x44 on a phone; both confirms were asked; a refusal and a needs-a-terminal line were shown; no page errors.
  Still open: who passes --badge (Q9). The push keys are the person's step.
- The person (2026-12-27): building this does not wait on fleet, but the person's own testing of it comes after fleet (the push keys, the phone's pairing, a host's state are fleet's).

## Who sends the badge's count (2026-12-27)

Q4 is built: the buttons on Waiting on you, `anfs notify send --badge N` (the push's `app_badge`),
and the service worker that sets it. Nothing passes `--badge` yet. The icon's number is the rail's
Work count (items that need you, questions, notices: `wim count` and `dsm count`, summed by the ui).
anfsd's notify sink sends the pushes, and it knows only its own inbox (approvals and unhandled
work, which the Work count leaves out), so it cannot pass that number.

**Needs the person:**

9. Which count goes in a push, and who works it out. (a) One command for "what waits on you",
   `anfs waiting count` (core, summing what each package declares: wim's items, dsm's questions
   and notices, agm's messages). anfsd's sink passes its total as `--badge`, and the ui's badge
   reads the same command, so the two always match. (b) The service worker fetches the ui's
   count when a push arrives, and the payload's `app_badge` is only the fallback. Nothing to
   compute at send time, but it needs the phone to reach the ui over the tailnet at that moment.
   (c) anfsd passes its inbox count (approvals and unhandled work) as it is, so the closed icon
   counts something different from the open app. Rec: a. It also brings the messages into the
   icon's number, which today leaves them out even though Waiting on you lists them.
