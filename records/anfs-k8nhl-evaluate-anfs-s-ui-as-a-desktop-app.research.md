---
type: document
kind: research
created_at: "2026-12-24T15:31:47+08:00"
description: "A desktop shell adds a second runtime, signing and an updater for gains a finished PWA mostly gives; stay a web app, finish the PWA, a native shell only for tray and hotkey"
generated: {by: claude-code, at: "2026-12-24T15:29:19+08:00"}
---

# Research: Evaluate: anfs's ui as a desktop app (Electron, Tauri, a native shell, a PWA, Herdr mods)

For [anfs-k8nhl](anfs-k8nhl-evaluate-anfs-s-ui-as-a-desktop-app.md).

Read 2026-12-24; nothing installed or run. Our side: the ui unit, anfs-0ha10 (one ui, native),
anfs-02x3x, anfs-ts6zw, anfs-9w6ck, anfs-qu9s8 (tsm), anfs-x3638 (updates' page), anfs-3u87v (ui
auth), anfs-fwwy9 and anfs-ch4yp (the installed app), anfs-mwz3 (Orca, Electron), the Herdr app's
mods (anfs-t1eky-herdr-plugins.research.md); kernel `packages/ui` (package.yml, README),
`containers/ui` (README, `public/manifest.webmanifest`), `distro/lib/anfs/notify.sh`, kernel
AGENTS.md (the toolkit API's grants, "Nothing in home outside XDG"), ppm's README (casks). Their
side: the sources at the end. Baseline: none; no earlier evaluation of a desktop shell for the ui
(`dsm search electron|desktop|PWA`: only Orca's, which is about an IDE, not our ui).

## 1. What we have (2026-12-24)

- **The app**: Roda + Phlex, Turbo and Stimulus, Tailwind through `tailwindcss-ruby` ("No Node"),
  run by Puma under `anfs-ui __serve` as a user service (`io.anfs.ui` launchd agent, or
  `anfs-ui.service` on Debian) on 127.0.0.1:9292; installed by `ppm install anfs/ui`, removed by
  `ppm remove anfs/ui` (service, bundle, state; the Ruby when ppm brewed it). Every tool's pages
  are a plugin (`meta: {ui: {plugin:}}`); the app reaches the tools only through `anfs rpc` (read
  and write grants: on macOS a TCP port and a token held in the environment, on Linux the grant's
  socket).
- **Who may write**: a request from 127.0.0.1 is the person's; one through `tailscale serve`
  carries `Tailscale-User-Login` and writes only when that login is a writer (tsm's policy, else
  `ANFS_UI_WRITERS`; anfs-qu9s8, anfs-3u87v).
- **It is already an installable web app.** `manifest.webmanifest` (`display: standalone`,
  `display_override: ["minimal-ui"]`, 192/512 and maskable icons, apple-touch-icon); Chrome's
  installed app on the Mac has back, forward, reload and a link pill in its title bar (anfs-fwwy9,
  anfs-ch4yp, ui 0.30.0); on the phone it is a Home Screen web app over the tailnet's HTTPS
  (`https://<mac>.<tailnet>.ts.net`). Missing: a **service worker**, **Web Push**, the **badge**,
  manifest `shortcuts`; no `navigator.serviceWorker`, `Notification` or `setAppBadge` anywhere
  in the app or its plugins.
- **Notifications today** are the CLI's: `anfs notify` (ANFS_NOTIFY_CMD, e.g. ntfy; else
  terminal-notifier or osascript on macOS, notify-send on Linux; `ANFS_NOTIFY=off`). Nothing
  reaches the phone unless ANFS_NOTIFY_CMD is pointed at a push service, and
  records/roi3zadogj-dev-speed/pipeline.md records OS notifications not showing up through osascript.
- **The rule**: what a person uses ships as the command, then its ui, which only calls the CLI
  through RPC (this space's AGENTS.md); every change to the machine shown and reversible; tools
  write only under XDG, except a path another program reads only from its own place
  (`~/Library/LaunchAgents`: kernel AGENTS.md). ppm already speaks casks (tsm declares
  `cask: [tailscale]`); our homebrew-tap has `Formula/` only.
- **The order the person set** (2026-12-25): the REST grammar and validate step 1, then the SDK
  rebuilt (anfs-ts6zw), then the ui framework on it (anfs-02x3x), then new plugins (tsm,
  anfs-qu9s8).

## 2. The options

### Electron

Chromium and Node bundled (v45.8.2, 2026-12-18; a major every 8 weeks, three supported; MIT).
The runtime alone is ~121 MB (darwin-arm64) or ~124 MB (linux-x64); Goose's app zip is ~184 MB.
Auto-update is Squirrel.Mac (signed builds only) or electron-updater (AppImage, deb, rpm); a Mac
build outside the App Store needs the Apple Developer Program, signing and notarization. Its
security checklist treats `http://127.0.0.1:9292` as remote content: no Node in that page, a
minimal `contextBridge` preload checking the sender's URL for anything native.

- Gains: tray, native notifications, global shortcut, `anfs://` (setAsDefaultProtocolClient),
  one window, start the service when it is down.
- Costs: Node and Chromium as a second runtime (the ui has avoided Node on purpose), a JS
  codebase for the shell, a CI that builds and signs per OS, an updater that is not `anfs
  upgrade`, a rebuild every 8 weeks to stay on a supported Chromium.
- The phone: nothing; it still uses the web app. Other hosts: one app per desktop, pointed at a
  host's URL.
- Reuse: the Roda/Phlex app unchanged if the shell only loads the URL.
- Install: a cask in our tap (into /Applications, outside XDG: Homebrew's place, like tailscale's
  cask) or a deb; reversible by `ppm remove`.

### Tauri v2

System webview (WKWebView on macOS, WebKitGTK 4.1 on Debian), a Rust core (v2.13.1, 2026-12-12;
v3 in alpha; Apache-2.0/MIT); "a minimal Tauri app can be less than 600KB". Plugins: notification,
deep-link, global-shortcut, autostart, single-instance, updater (signature mandatory; on Linux
AppImage only, not deb); the tray is core (`tray-icon`; no tray events or tooltips on Linux).
Mobile (iOS, Android) exists, with notification and deep-link on both.

- **The remote URL and IPC**: `WebviewUrl::External("http://127.0.0.1:9292")` loads it; by
  default the page gets **no** Tauri API ("only accessible to bundled code"); a capability with
  `remote.urls` grants commands to that origin, and on Linux Tauri cannot tell an iframe from the
  window. So a shell that only loads the ui and keeps the tray, hotkey and deep links in Rust
  gives the page nothing new: the safe shape.
- Costs: Rust to build (rustup; on Debian libwebkit2gtk-4.1-dev and four more -dev packages),
  signing and notarization for a downloaded Mac build, a second updater unless ppm rebuilds it,
  two webviews to test (WebKitGTK lags WKWebView; our Turbo and Stimulus pages are tested in
  headless Chrome today).
- The phone: Tauri mobile is a separate app store build: no gain over the Home Screen web app.

### A thin native shell (ours)

macOS: one Swift file (WKWebView in an NSWindow, an NSStatusItem with the waiting count, a
global hotkey through Carbon's RegisterEventHotKey or NSEvent, `anfs://` in Info.plist's
CFBundleURLTypes, UNUserNotificationCenter) built **on the host by its package's install**
(`swiftc`, from the Command Line Tools Homebrew already needs), ad-hoc signed. Built locally, it
carries no quarantine attribute, so Gatekeeper does not ask for notarization (*unsure* for
UNUserNotificationCenter with an ad-hoc signature: it may need a real identity; the
notifications can stay the web app's or `anfs notify`'s). Debian: WebKitGTK through GJS or
Python's gi with an AppIndicator: a second, smaller shell. webview/webview (C, MIT) or Wails
(Go, v3.2.0) could make it one codebase at the price of a toolchain.

- Gains: the same as Tauri's, with no new runtime on macOS and nothing to sign or download.
- Costs: two small shells (Swift, then GTK) to keep, and an app bundle somewhere Launch Services
  finds: under `$XDG_DATA_HOME/anfs-ui-shell/anfs.app` (Launch Services registers it at first
  open; a Dock pin works from any path; Spotlight skips hidden directories), with a link in
  `~/Applications` the one path outside XDG (as LaunchAgents is). Updated by `ppm upgrade`
  (rebuilt), removed by `ppm remove`: no second updater.
- Reuse: the app unchanged; the shell has no bridge to the page.

### A PWA (finish what we have)

Installed from the browser: Chrome on the Mac and Debian ("Install app"), Safari 17+ on macOS 14+
(File > Add to Dock: its own window and Dock icon, notifications under its own name, a badge),
iPhone's Home Screen, GNOME Web on Debian. A secure context: 127.0.0.1 counts; the tailnet name
over HTTPS (tsm's serve) counts; the tailnet over plain http does not.

- **Web Push**: a service worker, a `PushManager.subscribe` with our VAPID public key, and the
  host sending each message encrypted (RFC 8291) to the subscription's endpoint (Apple's,
  Google's or Mozilla's push service). On iOS 16.4+ only for Home Screen web apps, the
  permission asked from a tap. This is the one gain no desktop shell gives: **approvals and
  messages on the phone**, through the same app.
- **Badging API**: `navigator.setAppBadge(n)` on the Dock or Home Screen icon (iOS 16.4+; on
  Apple's platforms shown once notifications are allowed: *unsure* for macOS).
- Manifest `shortcuts` (Waiting on you, Messages) on the icon's menu (Chromium; *unsure* for
  Safari). Protocol handlers take only `web+anfs:`, never `anfs://`, and are Chromium's
  (experimental).
- Offline: the data is the host's and live; offline is a cached page saying the ui does not
  answer (`anfs ui start`), nothing more. A web app cannot start the service.
- Costs: a service worker (cache only the shell and the hashed assets `Anfs::Assets` already
  names; never a page with data), the VAPID key pair (the secrets manager, never a file of ours),
  the subscriptions (state, per host), a push sender (the `web-push` gem, or a small signer of
  our own on openssl), and one outward call per notification.
- The phone and the fleet: every host's ui is its own origin (`<host>.<tailnet>.ts.net`), its own
  installed app and its own subscriptions; works today on any host with anfs/ui and tsm's serve.
- Reuse: the app as it is, plus a service worker and a Stimulus controller.
- Install: nothing on the machine; the browser installs and removes it.

### A plain local web app (as now)

Zero cost; no badge, no push, no offline page. The installed Chrome app is already "one window".

### The Herdr app's mods

JS on QuickJS describing native GPUI elements: no HTML, no DOM, so none of the Phlex views can
be loaded: every view rewritten against a mod API that changes nearly every release, for the
person running the Herdr app only (it is optional, anfs-t1eky). It has `systemNotify`,
`setBadge` and `exec`; its home is code execution as the person (anfs-97sld's list). The
attention part (agm's sessions, approvals waiting, a badge, step in) is already proposed there
(anfs-t1eky's research, ideas 2, 3, 5), calling only anfs's commands: a view beside the ui, not
its home.

## 3. What agent tools ship (read 2026-12-24)

| Tool | Shell | Over a local server? |
|---|---|---|
| Goose (aaif-goose/goose 1.64.0, Apache-2.0) | Electron 45, `ui/desktop` | yes: spawns `goose serve` on 127.0.0.1, random port, a secret |
| OpenCode (anomalyco/opencode 2.6.7, MIT) | native Rust ("Rune", GPU), CEF only for a browser pane; dmg ~178 MB, deb ~159 MB | yes: an HTTP/SSE/WS client of the server, `service.json` discovery |
| Herdr app (herdrdev/herdr-app, Apache-2.0) | native Rust, GPUI, JS mods on QuickJS | yes: herdr-core runs the agents; quitting the app leaves them |
| Zed 1.33.0 | native Rust, GPUI | no |
| Warp | native Rust (UI crates MIT, client AGPL-3.0) | no |
| Claude desktop | Electron (*unsure*: Linux ships a deb that does not update itself and shows Chromium's sandbox error) | the same engine as the CLI |
| Codex app | Electron (its developers, secondary: *unsure*) | *unsure* |
| Cursor | a VS Code fork, so Electron (*unsure*: no primary page says so) | no |
| Conductor | Tauri with a Phoenix server, later Electron (both secondary: *unsure*) | yes (*unsure*) |
| Crystal | Electron; deprecated 2026-02 for Nimbalyst | not checked |

The pattern: agent tools keep the agents in a local server or daemon and attach a window to it.
Those that started from a web stack wrapped it in Electron (Goose, Codex, Cursor, Claude
desktop); those that wanted speed went native (OpenCode moved off a web stack to Rust; Zed, Warp,
Herdr). No tool we could confirm uses Tauri. None of them is a Ruby server-rendered app; every
Electron one bundles its own UI code, where ours lives on the host's server and is shared by the
phone and every browser. Our server and its RPC already are what their sidecars are; the window is
the only part we lack, and the browser's installed app is a window.

## 4. Security

- Today: the page's authority is the viewer (127.0.0.1, or a tailnet login in the writers); the
  app's authority is its RPC grant (token or socket), which never reaches the page.
- A PWA adds none: a service worker runs in the page's origin with the page's rights; a push
  payload carries a title and a link, never a secret; a notification's click opens the page, and
  an approval stays a write the page makes (CSRF, the viewer, the grant). Notification action
  buttons that write would bypass the page: not offered.
- A shell with no bridge (Tauri without `remote.urls`, our Swift shell) adds none to the page;
  the shell itself runs as the person and reads what it shows through the same URL (its tray
  count from a read endpoint, or `anfs rpc` with the read grant).
- Electron with a preload, or Tauri with `remote.urls`, gives JS from 127.0.0.1:9292 native
  calls; any XSS in a page (Markdown of items, a plugin's view) becomes a native call. Not wanted.
- Web Push makes the host call Apple's, Google's or Mozilla's push service: the one outward
  dependency, no account, the payload end-to-end encrypted; the endpoints are per browser.

## Sources (read 2026-12-24)

- Electron: https://api.github.com/repos/electron/electron/releases,
  https://www.electronjs.org/docs/latest/tutorial/electron-timelines,
  https://www.electronjs.org/docs/latest/tutorial/updates,
  https://www.electron.build/docs/features/auto-update,
  https://www.electronjs.org/docs/latest/tutorial/code-signing,
  https://www.electronjs.org/docs/latest/tutorial/security
- Tauri: https://api.github.com/repos/tauri-apps/tauri/releases, https://v2.tauri.app/start/,
  https://v2.tauri.app/reference/webview-versions/,
  https://github.com/tauri-apps/plugins-workspace, https://v2.tauri.app/learn/system-tray/,
  https://v2.tauri.app/plugin/localhost/, https://v2.tauri.app/plugin/updater/,
  https://docs.rs/tauri/latest/tauri/enum.WebviewUrl.html,
  https://v2.tauri.app/security/capabilities/, https://v2.tauri.app/reference/acl/capability/,
  https://v2.tauri.app/distribute/, https://v2.tauri.app/start/prerequisites/
- Shells: https://github.com/wailsapp/wails, https://github.com/webview/webview,
  https://neutralino.js.org/docs/
- Installed web apps: https://support.apple.com/en-us/104996,
  https://developer.apple.com/videos/play/wwdc2023/10120/,
  https://help.gnome.org/epiphany/browse-webapps.html,
  https://developer.mozilla.org/en-US/docs/Web/Security/Secure_Contexts,
  https://tailscale.com/kb/1312/serve,
  https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/,
  https://web.dev/articles/install-criteria,
  https://html.spec.whatwg.org/multipage/system-state.html#safelisted-scheme,
  https://developer.mozilla.org/en-US/docs/Web/Manifest/protocol_handlers
- Agent tools: https://github.com/aaif-goose/goose/tree/main/ui/desktop,
  https://github.com/anomalyco/opencode/tree/dev/packages/desktop, https://herdr.dev,
  https://github.com/herdrdev/herdr-app, https://github.com/zed-industries/zed,
  https://github.com/warpdotdev/warp, https://code.claude.com/docs/en/desktop-linux,
  https://learn.chatgpt.com/docs/app, https://simonwillison.net/2026/Feb/2/introducing-the-codex-app
  (secondary), https://github.com/stravu/crystal
