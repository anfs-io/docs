---
type: item
id: anfs-k8nhl
title: "Evaluate: anfs's ui as a desktop app (Electron, Tauri, a native shell, a PWA, Herdr mods)"
kind: idea
state: ready
unit_id: 8mw2aomzbf
needs: person
tags: [ecosystem]
name: quark
created_at: "2026-12-24T15:31:47+08:00"
generated: {by: claude-code, at: "2026-12-24T15:29:16+08:00"}
---

# Evaluate: anfs's ui as a desktop app (Electron, Tauri, a native shell, a PWA, Herdr mods)

## Spec

The person, 2026-12-25: "build an Electron app, like so many people do these days". Focus:
replace (a desktop app instead of the ui in a browser) and lift (what agent tools ship). Today's
ui: anfs/ui, Roda + Phlex under Puma, the user service io.anfs.ui on 127.0.0.1:9292, the phone
through tsm's serve, every read and write through `anfs rpc` with its grant.

## Plan

The options in full, the agent tools' pattern, security and sources:
[the research](anfs-k8nhl-evaluate-anfs-s-ui-as-a-desktop-app.research.md).

**Verdict.** Don't build an Electron app. The ui is already an installed web app
(the manifest, Chrome's installed window with back and reload: anfs-fwwy9, anfs-ch4yp). What
the person would gain from a desktop app is mostly notifications for messages and approvals, a
badge, one window. A finished **PWA** gives all three on the Mac, on Debian **and on the phone**,
with no second runtime, nothing to sign and no updater beside `anfs upgrade`. The Roda/Phlex app
stays as it is. Only a menu-bar item, a global hotkey, `anfs://` links and starting the ui when
it is down need a shell. When the person wants those, a thin native shell built on the host
(Swift WKWebView first, Tauri if Linux matters as much) loads the same 127.0.0.1:9292 with no
bridge to the page. Electron is the pattern of tools whose UI ships inside the app (Goose,
Codex, Cursor). Ours lives on the host's server, so wrapping it buys a 120 MB Chromium, Node, a
signing account and an 8-week upgrade treadmill for what the browser already gives.

| Option | Gains | Costs | Phone, fleet | Install, XDG | App reused | Verdict | Why |
|---|---|---|---|---|---|---|---|
| Electron | tray, notifications, hotkey, `anfs://`, one window | Node and Chromium (~121 MB runtime), JS shell, signing and notarization, its own updater, a major every 8 weeks | phone: no; a host: a URL each | cask to /Applications or deb; reversible | unchanged (loads the URL) | **ignore** | the second runtime the ui avoided ("No Node"), for gains a PWA mostly gives |
| Tauri v2 | the same, ~1 MB plus the OS webview | Rust to build, signing for a downloaded build, updater AppImage-only on Linux, WebKitGTK to test | phone: an app-store build, no gain | cask or deb; or built by ppm | unchanged; no IPC to the remote page by default | **watch** | the safe shape if a shell is wanted on both OSes |
| Native shell (Swift, later GTK) | tray with the waiting count, hotkey, `anfs://`, start the ui | two small shells to keep | phone: no | built on the host by its package, ad-hoc signed; `$XDG_DATA_HOME`, a link in `~/Applications` | unchanged; no bridge | **deferred** (rec. 4) | the smallest shell; nothing downloaded, signed or self-updating |
| PWA, finished | push (messages, approvals), badge, shortcuts, an offline page, one window | a service worker, VAPID keys, subscriptions, one push call each | **phone: yes** (iOS 16.4+ Home Screen); every host its own origin | none: the browser installs it | unchanged, plus a worker and a controller | **adopt** (rec. 2) | the only option that reaches the phone |
| Plain web app (now) | nothing new | none | yes | none | yes | baseline | already "one window" in Chrome's installed app |
| Herdr app's mods | a pane, `systemNotify`, `setBadge` | every view rewritten (GPUI elements from JS, no HTML), churn each release, Herdr users only | no | the app's home, code execution | **rewritten** | **lift** (as anfs-t1eky has it) | a view of runs beside the ui, not its home |

**Ideas to lift**

1. The local server is the product, the window a client (Goose's `goose serve` on 127.0.0.1
   with a secret, OpenCode's client with `service.json` discovery, Herdr's core outliving the
   app). We have it: anfs/ui and `anfs rpc`; any shell later only loads the URL. Lands: ui.
2. A count of what waits on the person on the icon (Herdr's `setBadge`, every chat app): the
   Badging API from the rail's Waiting on you count (dsm's plugin, `DsmUi::Counts`). Lands: ui.
3. Notifications that open the thing waiting (Herdr's `systemNotify` then `agent.focus`): a push
   whose click opens the item or the approval, approving still a write on the page. Lands: ui,
   `anfs notify` (core).
4. A shell with no bridge (Tauri's default for remote URLs): if ever built, the page gets no
   native call, so an XSS in a page never becomes one. Lands: rec. 4.

**Our distinct ground**: one app for the Mac, Debian, the phone and every host of the fleet,
server-rendered from the host, with authority in the RPC grant and the tailnet login, never in
the page. **Behind**: nothing reaches the phone when an approval waits (`anfs notify` is the
Mac's notification centre or ANFS_NOTIFY_CMD); no badge; no menu-bar status.

**Risks**: Web Push is an outward call to Apple's, Google's or Mozilla's push service (no
account, the payload encrypted end to end); iOS web push needs the Home Screen app and a tap to
allow; a service worker that caches a page with data would show stale state (cache only the
hashed assets and an offline page); Safari's badge and `shortcuts` support on macOS are *unsure*;
a native shell's notifications with an ad-hoc signature are *unsure*.

**Needs the person:**

1. No Electron, and no shell that brings a second runtime (Node, Chromium): the ui stays the
   Roda/Phlex app anfs/ui serves, opened in a browser or as the installed web app?
   Recommendation: yes.
2. Finish the installed web app, in this order: (a) the badge, the Waiting on you count on the
   icon (`navigator.setAppBadge`), one Stimulus controller in the layout, no server change;
   (b) a service worker caching only the hashed assets and an offline page ("the ui is not
   answering: `anfs ui start`"), and manifest `shortcuts` (Waiting on you, Messages); (c) Web
   Push for messages and approvals, CLI first: `anfs notify` gains a web-push channel, its
   subscriptions a noun of their own (`anfs notify subscription list|create|remove`, named by
   anfs-gptfs's grammar), the VAPID key pair in the secrets manager, the subscriptions in
   anfs's state per host; the ui's "Notify me here" a write through RPC. (a) and (b) now,
   in core's ui; (c)'s ui part after anfs-02x3x, as the order for new plugins says?
   Recommendation: yes.
3. Web Push's outward call (the host to the browser's push service; no account; nothing but a
   title and a link in it) is accepted, each browser opting in by the browser's own prompt, the
   host's switch `ANFS_NOTIFY`'s as today? Recommendation: yes.
4. The desktop-only extras (a menu-bar item with the waiting count, a global hotkey, `anfs://`
   links, starting the ui when it is down) wait until the person misses one in daily use; then a
   package `anfs/ui-shell`: on macOS a Swift WKWebView shell built on the host by its install
   (Command Line Tools, ad-hoc signed, nothing downloaded), the bundle under `$XDG_DATA_HOME`
   with a link in `~/Applications` the one path outside XDG, no bridge to the page, upgraded and
   removed by ppm; Tauri instead only if Debian's desktop needs the same? Recommendation: yes,
   deferred.
5. The Herdr app's mods are not a home for the ui's views; the attention mod stays as anfs-t1eky's
   research proposes (sessions, approvals, badge, links), calling only anfs's commands?
   Recommendation: yes.
6. The ui's Help says how to install it on each computer and phone: Safari's Add to Dock on the Mac (macOS 14+),
   Chrome's Install app on the Mac and Debian, Add to Home Screen on the iPhone over the
   tailnet's HTTPS? Recommendation: yes, with step 2(a).
7. Push's key pair, the person's (a secret: no agent makes or reads it): the steps are core's
   docs, `guides/dashboard-app.md` ("Push notifications"); then `anfs notify show` says `Web
   push: ready`, Notify me here in the Mac's installed app and on the iPhone, and the anfsd rules
   (`on: message.sent` and `on: approval.requested`, `notify: person`) in the space.yml of each
   space that should push.

**Follow-ups proposed** (not filed):

- task, ui: the badge, the Waiting on you count on the installed app's icon (rec. 2a, 6).
- task, ui: a service worker, an offline page, manifest shortcuts (rec. 2b).
- plan, ui (and core's notify): Web Push for messages and approvals, CLI first (rec. 2c, 3).
- idea, ui, deferred: anfs/ui-shell, a native shell with no bridge (rec. 4).

**Follow**: for anfs-pu32, "follow Tauri v3 (in alpha): the remote-URL capability model and a
deb updater, if a shell is ever built".

**First step**: rec. 2(a), the badge: a `badge` Stimulus controller on `<body>` sets
`navigator.setAppBadge(count)` from the rail's Waiting on you count on each Turbo render (clears
at 0; does nothing where the API is absent), checked in headless Chrome with `--app=` as
anfs-ch4yp was, then on the Mac's installed app and the phone.

**Decided:** (the person, 2026-12-25) (1) yes: no Electron, no second runtime; the ui stays the Roda/Phlex app, in a browser or as the installed web app. (2) now: (a) the badge, (b) the offline page and manifest shortcuts, and also: when a new version of the ui is served, the page reloads itself, no "new version, reload" notice for the person to act on (at a quiet moment: no unsaved input, else at the next navigation). (c) push notifications for messages and approvals in this item, the CLI first (`anfs notify`'s web-push channel, its subscriptions) and its ui part together, not after anfs-02x3x. (3) push's outward call accepted (by taking (c)). Open: 4, 5, 6.

## Log

### 2026-12-24

- state: draft → ready (claude-code)

(4)–(6) kept in view by the person (2026-12-25): nothing waits on them; (6), the Help page, is being built with (2) anyway.

- Built (2)(a), (b), the reload and (c), and (6) (claude-code). Commits: sdk 8f21a99 (the
  toolkit: the badge, reload and push controllers, `pwa.js`, `sw.js`, the offline page, the boot
  id the page updates send); kernel 053b17ed (`anfs notify`: a group, `send` its default, `show`,
  `subscription list|create|remove`, RFC 8291/8292 with openssl only, the key pair from the
  environment else `ANFS_SECRETS_CMD get NAME`, the subscriptions in
  `$ANFS_STATE_HOME/notify/subscriptions/`, endpoints only at the push services'
  hosts) and 1741ef3b (the ui: the badge from the rail's Work count, `public/offline.html`, the
  manifest's shortcuts, Notifications in Observe with Notify me here, the Help guide
  `guides/dashboard-app.md`). There was no "new version, reload" notice: the signal is the ui
  process's boot id, sent on each page-updates connect; a page drawn by another process reloads
  when no field holds unsent input and no dialog is open, else the next Turbo visit is a whole
  load.
- Checked: the ui's tests (396 runs, the 3 or 4 failures that fail on main too), dsm's and
  agm's plugins, ui-kit's (node 71, Ruby the same 4 as main), RuboCop; webpush.bats 9/9 (a fake
  push service and a fake secrets command), notify.bats, rpc-declared.bats (its one failure fails
  on main too); ownership, layering, calls exit 0; `anfs tool validate` no new fail. Headless
  Chrome for Testing, `--app=`, a trial ui on 9393: 17/17 (standalone, the badge set to the count
  on load and each visit, the worker active, only `?v=` assets and the offline page kept, the
  reload held while the search field had input and done once it emptied, else on the next visit,
  the offline page with `anfs ui start` and back once the ui answers, Notifications at 1440 and
  390, light and dark, no page errors).
- Open: the key pair (step 7); anfsd passes no `--link` yet, so a push opens `/` (runtime);
  fleet-ui not vendored again; a push through a real browser and push service not tried (the
  person's); the glossary's "notification" not widened.

**Decided:** (the person, 2026-12-25) on the ui agent's report, yes to all: the badge counts the rail's Work number; auto-reload by the ui process's boot id; a push opens what it is about (anfsd passes the link, a runtime change, with anfs-1e99h's work); "notification" widens in the consumers' glossary to a push to the person's devices (the desktop's or a phone's); the VAPID key is the person's (tier 3, the desk list), with routes `{on: message.sent, notify: person}` and `{on: approval.requested, notify: person}`.
