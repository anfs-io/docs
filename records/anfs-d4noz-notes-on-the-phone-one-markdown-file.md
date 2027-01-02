---
type: item
id: anfs-d4noz
title: "Deferred: Notes on the phone: one markdown file, edited in the ui, voice through the keyboard"
kind: plan
state: draft
unit_id: 8mw2aomzbf
needs: person
name: potter
created_at: "2026-12-19T20:43:56+08:00"
generated: {by: claude-code, at: "2026-12-19T20:42:59+08:00"}
---

# Deferred: Notes on the phone: one markdown file, edited in the ui, voice through the keyboard

**Needs the person:** answer the numbered questions at the end.

The ask (2026-12-19): an Obsidian-style catch-all for thoughts on a walk, in the anfs ui installed
on the phone over the tailnet. One file first: open it, type, delete, `- [ ]` checkboxes, the file
edited directly. Then voice: tap, and dictated text streams in (Wispr Flow may already do it).
Research only; nothing built.

## What the ui has today (what this must fit)

- The ui runs in a container with its source and every mount **read-only**
  (core/containers/ui/compose.yml). It writes nothing itself: a write is a tool verb run through
  the toolkit API (`anfs rpc`), allowed by the package's `meta.rpc.write` (dsm's package.yml),
  called from a plugin's `action` as a **job** (`plugin_act`, plugin_routes.rb). A job answers
  with a flash and, when it ends, a Turbo morph of the page.
- A write from another machine (the phone) is refused unless `ANFS_UI_REMOTE_ACTIONS=1` (app.rb
  `may_act?`). There is no login (anfs-3u87v proposes Tailscale identity headers).
- CSP `default-src 'self'`, an importmap with a nonce, Stimulus controllers in public/controllers,
  vendored ESM in public/vendor (Stimulus, Turbo, Mermaid). No service worker. The manifest is
  `display: standalone`.
- FORMAT.md 2.9.1 (dsm): a `type: note` under `notes/` is a "loose" document; the Documents pages
  already list and render it, and `dsm search` finds it.

## Recommendation

**1. The file.** A configured path, defaulting to `notes/inbox.md` in this document store (anfs-dev
docs), `type: note`, `title: Inbox`. Plain markdown below the front matter, which the editor
never shows. The gain: agents see it with `dsm search` and `dsm show`, so "turn my walk notes
into items" is one ask, and it renders in Documents for free. If it should be private, point the
setting at a file in a personal repo (an Obsidian vault on the Mac works too, as long as it is a
git repo); the tool does not care which.

**2. Who writes it.** A small stack package, `notes`: a tool with `show <name> --json` (text,
blob sha) and `save <name> --base <sha> --text <text>`, and a ui plugin (one page), the shape of
kernel/packages/dsm. `meta.rpc: {read: [show], write: [save]}`. One gap in core: a plugin's
write today is a job that ends in a morph; a save needs a **synchronous** answer (the new sha, or
a conflict) and no refresh under the cursor. Add a plugin "call" (rpc, JSON answer) beside
`plugin_act`, with the same checks (origin, CSRF, may_act?). That is the one core change.

**3. The editor: a plain `<textarea>`** with a Stimulus controller (~150 lines), `font-size:
16px` (no iOS zoom), `autocapitalize="sentences"`, `enterkeyhint="enter"`, full height above the
keyboard (`100dvh`, `visualViewport`). Enhancements: a toolbar with "☐ new checkbox" (inserts
`- [ ] ` at the line start, or toggles the current line's `[ ]`/`[x]`), and Enter on a checkbox
line continues the list. Tapping a box in place needs a rendered view; first slice: toggle the
line the cursor is on. Why not the others:
- **CodeMirror 6**: ~250 KB min (view, state, commands, lang-markdown), ~80 KB gzipped, needs a
  bundling step to vendor; contenteditable on iOS has had dictation and third-party-keyboard
  input bugs. Its gain (highlighting, tap targets) is small for an inbox. Later, if wanted.
- **Lexxy** (anfs-447lz, deferred): stores HTML; the file must stay markdown, so a round trip on
  every save. Wrong tool for this; keep it for item bodies.

A textarea is also the field every iOS keyboard, Wispr Flow included, handles best.

**4. Saving safely.**
- Every input writes a draft to `localStorage` (keyed by path) at once; a save is sent 1.5 s
  after typing stops, and on `visibilitychange` to hidden (`fetch` with `keepalive`).
- The save carries the base blob sha; the tool refuses when the file's sha differs. On a conflict
  the page shows the file's text and keeps the person's draft under it (a "Use mine" / "Use
  theirs" pair); no merge in the first slice. Later: `git merge-file` with the base, as the file
  is mostly appended to.
- Offline or flaky: status line "Saved", "Saving", "Kept on this phone"; retry on `online` and on
  load (a draft newer than the server's sha wins, after the same check). Without a service worker
  the page will not open with no signal at all; a small one caching the page and its assets is the
  second slice.
- Git: the save writes the file; it commits when the last note commit is over 10 minutes old,
  and on page hide (`notes: capture`, no item trailer). A walk is then a few commits, not hundreds.
  No push from the tool; the store's own push routine pushes it.

**5. Voice: the keyboard already does it; give it a good text field.**
- **Wispr Flow** is a keyboard extension (iOS 18.3+, Full Access and the microphone); it inserts
  text into any text field, which includes a textarea in Safari or a home-screen web app. Its docs
  say nothing of web views; the risk is its "open Flow to record, then return you" route (when
  in-keyboard recording is off, or Lockdown Mode): returning to a home-screen web app may not work
  and need the swipe back. Test on the phone; nothing to build.
- **iOS dictation** (the keyboard's mic) works in any web text field, the home-screen app included.
- **Web Speech API**: unreliable. Listed unsupported or limited on iOS; reports say it fails or goes
  silent in home-screen web apps, with regressions reported on iOS 27 betas (WebKit bug 321436).
  Not worth building on.
- **MediaRecorder plus Whisper** (whisper.cpp on the Mac, or an API): works in a home-screen app,
  but it is a recording, not a stream, unless chunked; a microphone prompt each session; a
  transcription service to run. Only if the keyboard paths fail, or for long voice memos.

**6. The page.** `/notes`, the plugin's `nav "Notes", "/notes", section: :work, icon:` (a pencil),
following the anfs-ui-page skill (a show page, not a list; specs; the headless Chrome check at
390x844). On the phone: a place in the tab bar, or a "Note" button on Home that opens `/notes`
with the cursor at the end. A home-screen shortcut straight to it: the manifest's `shortcuts`
(`/notes`), which iOS ignores, so on iOS a second home-screen icon added from `/notes` does it.

## Steps

1. Core: a plugin's synchronous write ("call": rpc, JSON answer, the write checks), with specs. S.
2. Package `notes`: the tool (`show`, `save` with the sha check and the commit rule), the setting
   (path, default `docs:notes/inbox.md`), specs. S to M.
3. The plugin page: textarea, Stimulus controller (draft, debounce, conflict, status, checkbox
   button), the nav entry, Home's Note button; specs and the headless check. M.
4. Turn on writes from the phone: `ANFS_UI_REMOTE_ACTIONS=1`, or a narrower grant (writes allowed
   from the tailnet for this plugin only), or anfs-3u87v's Tailscale identity first. Your call.
5. Later: a service worker (offline open), tap-to-toggle in a rendered view, more files (a list,
   new from the page), conflict merge, voice extras only if the keyboard falls short.

First slice (steps 1 to 4): about two days of agent work.

## Questions

1. The file: `notes/inbox.md` in this document store (agents can read it; it is pushed with the docs),
   or a private path (a personal repo, your Obsidian vault on the Mac)? Which?
2. A `notes` package with its own plugin, or a verb of `anfs` and a core page?
3. Writes from the phone: `ANFS_UI_REMOTE_ACTIONS=1` now (all writes, no login, tailnet only), a
   grant for notes saves only, or wait for Tailscale identity (anfs-3u87v)?
4. Git: commit at most every 10 minutes and on leaving the page, or a commit per save, or no
   commits (the file only, committed by hand or by an agent)?
5. The phone entry: a tab-bar place for Notes, a "Note" button on Home, or both?
6. Before step 3: will you try Wispr Flow and the keyboard mic in an existing ui text field (the
   Items search box) in the home-screen app, and say whether text lands and Flow returns you?

Deferred by the person (2026-12-19), until he decides how he wants to write docs and keep track
of ideas inside the app; this is that question more than a notes page. What he said so far:

- Pick the space to take notes in, then its document store's `inbox.md` (in any of the document stores,
  not only anfs-dev's): one inbox per store, the space selector first.
- Voice is a nice-to-have, not part of the work: the phone's keyboard (the iOS mic, Wispr Flow)
  already dictates into a plain text field, which costs nothing. The "about two days" above was
  never voice: it is the editor, saving through a tool verb, conflicts and drafts, and allowing
  writes from the phone.
