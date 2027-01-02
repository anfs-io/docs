---
type: document
kind: research
created_at: "2026-12-27T10:52:03+08:00"
generated: {by: claude-code, at: "2026-12-27T10:51:43+08:00"}
description: "The phone reaches anfs best through push and writers already built, and the CLI over SSH from Shortcuts; AppleScript and a native app add little"
---

# The phone with anfs: research and sources

These are the facts behind pocket (anfs-mhofg), checked on 2026-12-27. A fact not confirmed is
marked unconfirmed.

## AppleScript and its phone-side counterparts

- AppleScript and JXA run only on macOS. On iOS their counterparts are Shortcuts, together with
  its automations, Siri, the Action button, Back Tap, Focus filters, widgets, the share sheet,
  URL schemes and App Intents. Live Activities belong to native apps only.
- The Mac runs AppleScript, `osascript` and its own Shortcuts (`shortcuts run <name>`). The phone
  can trigger them only over SSH or with a relay app such as Hyperduck, because iOS has no native
  "run on my Mac".
  Sources: https://support.apple.com/guide/shortcuts-mac/apd455c82f02/mac ,
  https://www.macstories.net/reviews/automation-april-hyperduck-leverages-the-power-of-url-schemes-to-control-your-mac-from-an-iphone-or-ipad/

## iOS web apps (PWA), 2026

- Web Push (16.4+) requires the app to be installed to the Home Screen with a manifest of
  `standalone` or `fullscreen`. Permission is asked only from a user gesture. Notifications follow
  Focus, and the manifest `id` syncs Focus settings across devices.
  https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/
- Declarative Web Push (18.4+) needs no service worker. Its payload is `web_push: 8030` with a
  `notification` object that has a `title` and a `navigate` URL, plus `app_badge` for the badge.
  `tag` coalescing has been reported broken (bug 293457).
  https://webkit.org/blog/16535/meet-declarative-web-push/ , https://bugs.webkit.org/show_bug.cgi?id=293457
- The Badging API (16.4+) can be updated while a push is handled, and is governed by notification
  permission.
- Action buttons on notifications: not supported as of 2023, when only "View" appeared, and the
  declarative format has only `navigate`. Their 2026 status is unconfirmed, so assume none.
  https://developer.apple.com/forums/thread/726793
- Web Share Target is not supported, while `navigator.share` (sharing out) is. File Handling and
  `launch_handler`: no evidence of support (unconfirmed). https://firt.dev/notes/pwa-ios/
- Background Sync, Periodic Sync and Background Fetch are not supported.
  https://www.magicbell.com/blog/pwa-ios-limitations-safari-support-complete-guide ,
  https://developer.apple.com/forums/thread/786360
- Storage: secondary sources put the quota at about 60% of the disk for an installed app. Whether
  the 7-day ITP eviction applies to installed apps is unconfirmed. This does not matter to anfs,
  whose service worker keeps only assets and an offline page.
- `webkitSpeechRecognition` has been in Safari since 14.5. Whether it works in standalone mode is
  contested, and an open bug (2026-08) reports results stopping after media plays. Keyboard
  dictation works in any field.
  https://bugs.webkit.org/show_bug.cgi?id=321436 , https://whatpwacando.today/speech-recognition
- In iOS 26, every site added to the Home Screen opens as a web app by default.
  https://heise.de/-10749652
- Safari 27 (WWDC26) has nothing new for web apps or push. It adds Service Worker static routing
  and an MCP server for agents (press report).
  https://webkit.org/blog/17967/news-from-wwdc26-webkit-in-saf ,
  https://9to5mac.com/2026/09/17/webkit-blog-breaks-down-whats-new-with-safari-27-for-developers-including-mcp-support/
- The EU DMA: Home Screen web apps were kept in the EU. Third-party engines are allowed for web
  apps in principle, but none had shipped by 2025.
  https://www.macrumors.com/2024/03/01/apple-walks-back-decision-to-disable-eu-web-apps/

## The Claude iOS app

- Its App Intent is "Ask Claude", reached from Siri, Spotlight, the share sheet and Shortcuts.
  It has a widget for a new chat, dictation and a photo; Control Center and Lock Screen controls;
  and the Action button set to "Open Claude". Custom widgets that Claude builds are in beta on iOS
  26.4+. There is no "start voice conversation" intent (unconfirmed).
  https://support.claude.com/en/articles/10263469-use-claude-app-intents-shortcuts-and-widgets-on-ios ,
  https://support.claude.com/en/articles/10302511-access-claude-for-ios-on-your-lock-screen-control-center-and-action-button
- Its links are `claude://code`, `claude://code/{session-id}` and `claude://code/new?q=&mode=&repo=&branch=`.
  They also work as universal links under `https://claude.ai/code/...`.
  https://support.claude.com/en/articles/14898120-open-the-claude-mobile-app-with-a-link
- Remote Control is started with `claude remote-control` (`claude rc`), `--rc` or `/rc`. It makes
  outbound HTTPS only, and its transcripts are kept on Anthropic's servers. Permission prompts and
  AskUserQuestion are forwarded to the phone. Two `/config` toggles control pushes, "Push when
  Claude decides" and "Push when actions required", and `CLAUDE_CLIENT_PRESENCE_FILE` holds
  pushes back while you are present. Channels push events from a server of your own into a
  session. https://code.claude.com/docs/en/remote-control
- Push delivery is reported to be unreliable at times, and a push is not withdrawn once the ask
  is answered elsewhere.
  https://claudeissues.com/issue/76900-bug-mobile-push-notifications-are-never-revoked-after-the-session-is-answered-on

## Shortcuts

- Run Script over SSH authenticates with a password or a key generated inside Shortcuts
  (ed25519 or RSA, never imported). It runs one command and returns the output. It works with any
  sshd the tailnet can reach.
  https://twocanoes.com/shortcuts-for-macadmins , https://dev.rosemaryorchard.com/blog/shortcuts-adds-support-for-ssh-keys
- Automations can run without asking for many triggers (location, Wi-Fi, Bluetooth, email,
  message, NFC). Regressions were reported on 18.2. Whether Focus and app-open triggers can run
  without asking is unconfirmed.
  https://support.apple.com/guide/shortcuts/apd602971e63/ios
- The Action button and Back Tap can run any shortcut. Dictation inside an Action-button shortcut
  reportedly falls back to a text field.
  https://support.apple.com/guide/shortcuts/apd897693606/ios , https://developer.apple.com/forums/thread/770847
- "Use Model" (iOS 26) runs a model on the device, on Private Cloud Compute or through ChatGPT. It
  could turn a dictated sentence into the person's answer grammar before it is sent.
  https://support.apple.com/guide/shortcuts/tpg3vrvwmclv
- Live Activities need ActivityKit (a native app with APNs tokens), so there is no PWA path.
  https://developer.apple.com/documentation/activitykit/starting-and-updating-live-activities-with-activitykit-push-notifications

## Tailscale

- HTTPS on `*.ts.net` needs MagicDNS and HTTPS Certificates, which `tailscale serve` provisions.
  Machine names appear in the public Certificate Transparency logs.
  https://tailscale.com/kb/1153/enabling-https
- Its Shortcuts actions are Connect, Disconnect, Toggle, Get Status, ping and exit-node
  actions. Starting each anfs shortcut with Connect makes it work when the VPN is off.
  https://tailscale.com/docs/features/mac-ios-shortcuts
- The macOS GUI build of Tailscale cannot serve Tailscale SSH, so plain sshd is the target. On
  this Mac sshd listens and `RunSSH` is false.

## Push services besides Web Push

- ntfy self-hosted: instant iOS delivery needs the ntfy.sh upstream relay. Only the message's
  id and a hash of its topic go upstream. Its iOS action buttons are unconfirmed.
  https://docs.ntfy.sh/known-issues/ , https://docs.ntfy.sh/config/
- Pushover's actions were Open URL and Acknowledge, and custom HTTP buttons are unconfirmed. Its
  messages go through Pushover's servers. https://support.pushover.net/i231-actionable-notifications
- Bark works on iOS only, through APNs, with a self-hostable server and optional encryption.
  Action buttons are unconfirmed. https://github.com/Finb/Bark
- Verdict: none of these beats the Web Push already built, and each is a second notifier.

## anfs today, as read on this Mac (2026-12-27)

- The ui is `kernel/containers/ui`, with its manifest at `public/manifest.webmanifest`. The
  service worker and push controller are the toolkit's: `vendor/anfs-ui-kit/public/sw.js`,
  `pwa.js` and `controllers/push_controller.js`. A push carries `{title, link}` and nothing else,
  and the link is opened on this origin only.
- The guard is `may_act?` in `anfs-ui-kit/lib/anfs/ui_kit/roda.rb`. A request with
  `Tailscale-User-Login` may write only from loopback (the serve) and only for a login in the
  writers list (`Anfs::Writers`: tsm's policy, else `ANFS_UI_WRITERS`, else none). On this Mac
  `ANFS_UI_WRITERS` is unset, `ANFS_UI_REMOTE_ACTIONS=0`, and tsm has no `policy` command.
- Notifications: `anfs notify send <title> <message> --link --group`. anfsd's notify sink
  (`runtime/go/internal/notify`) acts on `anfsd.routes` `notify: person` rules, groups events in
  a 10-second window, and sends at most one a minute per space. Here `anfs notify show` reports
  no VAPID key and 0 subscriptions, and `anfs bus status` reports that no space turns any rule on.
- What can be answered in the ui: dsm's questions (the docs plugin, `dsm answer`). The Waiting
  page lists messages with only the command `agm message answer <id>`.
- The CLI over SSH: `anfs rpc --grant read|write` (JSON-RPC on stdin), `agm message
  send|count|answer`, `wim`, `dsm question ls` and `mx show <space>`.
- Related items: ladder (anfs-4ojg; answered by anfs-0ha10's writers), catkin (anfs-0cdi,
  answering in the ui), potter (anfs-d4noz, notes on the phone), quark (anfs-k8nhl, the PWA),
  giraffe (anfs-amrf, a terminal from the ui), onyx (anfs-qu9s8, tsm's policy).

## The forced-command sketch (for recommendation 3)

- The person's `authorized_keys` gets one line per key:
  `from="100.64.0.0/10,fd7a:115c:a1e0::/48",command="<anfs's ssh entry> --grant read",no-pty,no-port-forwarding,no-agent-forwarding,no-X11-forwarding <key from Shortcuts>`,
  and a second key with `--grant write`.
- The entry reads the JSON-RPC request from stdin, or from `SSH_ORIGINAL_COMMAND` when Shortcuts
  sends the request as the script text, and runs it as `anfs rpc` does, under that grant. Nothing
  else can run with the key.
- Each Shortcut is then a JSON request plus "Speak Text" or "Open URL". The recipes belong in
  core's docs, in a guide beside `dashboard-app.md`, and are not shipped as code.
