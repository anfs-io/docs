---
type: item
id: anfs-iwhln
title: "Launch agent did nothing: the ui's secret changes on every restart and its dialogs hide a 403"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: spinach
created_at: "2026-12-31T14:40:04+08:00"
closed_at: "2026-12-31T15:19:04+08:00"
generated: {by: claude, at: "2026-12-31T14:40:05+08:00"}
---

# Launch agent did nothing: the ui's secret changes on every restart and its dialogs hide a 403

## Report

The person (2026-12-31, from the remote Mac): on rjayroach/technical, Launch agent, Open Code, Start: the dialog stayed, nothing changed, no sign of anything. The ui log: `POST /rjayroach/technical/sessions 403` after "Not decoding session: HMAC invalid". The ui's session secret is per process (ui_kit/roda.rb: `SecureRandom.random_bytes(64)`), so every `anfs ui restart` (several today) invalidates every open page's cookie and CSRF token; the write gets an empty 403, and the dialog shows nothing.

## Fix

1. A persistent secret: made once, kept in the ui's state (0600, never printed, never in a repo), read at start; a restart keeps open pages working.
2. Every ui write that fails says so where the person acted: the dialog shows the error (403: "This page is out of date: reload and try again", with a Reload button; other errors their message), never silence. Across the ui's forms and dialogs, through the shared part.
3. Launch agent's Start shows progress (starting…, then the session's page or the error).
Tests: a restart between page load and write keeps the write working; a 403 shows the message.

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed: the ui's session secret is a file of its state, a failed write says so beside its form, Launch agent shows its Start (kernel 0bdcc8c9, sdk 2f8bb2d)
  Cause, as the report said: the ui-kit's Roda plugin gave Roda's sessions `SecureRandom.random_bytes(64)` per process, so every `anfs ui restart` made each open page's session cookie and CSRF token invalid, its next write an empty 403 ("Not decoding session: HMAC invalid"), which Launch agent's dialog drew as nothing.

  Fixed at the source, the ui-kit (sdk 2f8bb2d), vendored into containers/ui (kernel 0bdcc8c9):
  1. The secret is a file of the ui's state: `Anfs::UIKit::SessionSecret` (ui-kit `lib/anfs/ui_kit/session_secret.rb`), `secret_file:` in the kit's config, by default `$ANFS_STATE_HOME/tools/<name>/session.secret`; `anfs-ui __serve` names it (`_ANFS_UI_SESSION_SECRET_FILE=$ANFS_UI_STATE_HOME/session.secret`). Made once, read at every start. Tests: ui-kit writes_test "a page open across a restart still writes" (a second app class, as a new process, reading the same file, accepts the first's cookie and token) and session_secret_test (0600 whatever the umask, the same at the next start, 8 starts at once make one secret, a link or a directory refused, others-readable or wrong-size replaced); the ui's app_test SessionSecretFileTest; ui.bats checks `__serve`'s variable.
  2. A failed write says so where the person acted: the kit's `refuse(status, message)` answers plain text (JSON to a fetch that asks; `REFUSALS` by status), a token that does not check answers 403 "This page is out of date: reload and try again." with `anfs-reload: 1`, a write that raised answers 500 with its first line, not the failure page. `public/write_errors.js` (every Turbo form, installed by app.js) shows the message before the form, inside its dialog, with Reload for a page out of date; it clears when the form is sent again. Tests: writes_test (the stale 403 and its header, a refusal as text and as JSON, a raised write's line), test/js/write_errors_test.mjs (7), agm's "a refused Start says why".
  3. Launch agent's Start keeps the dialog: its answer (a Turbo Stream into `agm-launch`) shows "Starting <harness>…" with a spinner and its last output line, read again every second (`/<space>/sessions/new/<job>`, `launching_controller.js`); then it opens the session's page (found in the space's sessions by the name agm said it started), or says "Started" with Close while the list lacks it, or says "<harness> did not start" with the output's last lines, See its output, Close and Try again (the choices again). A Start while one runs follows that one. The kit's `plugin_act` takes a block for its answer; `plugin_job(id, subject)` finds one of the plugin's jobs again. Tests: agm sessions_test (4 new). The plugin helper's RecordingJobs now keeps its jobs by id.

  Not changed: containers/fleet-ui (deprecated, on hold) still vendors the kit of 2026-12-28 with a per-process secret; re-vendoring it would bring three days of unrelated kit changes into a container nobody runs.

  Tests: ui-kit 152 runs, 6 fail, the same 6 as sdk main (RPC typed results: rpc_test, rpc_servers_test, concurrent_test); RuboCop clean on every file touched (its other offenses are main's). The ui's suite 478 runs, 4 fail, the same 4 as main (AppActionsTest, AppRunningJobTest, HelpContentsTest, StatusMeaningTest). Plugins: agm 36 pass, RuboCop clean; core, dsm, fleet, pcm, pmm, rsm pass; wim 1 fail, also on main (items_test "hides kind first"). ui.bats 12 pass; tests/ownership.sh, layering.sh, calls.sh pass.

  Headless check (Playwright's headless shell, a trial ui in the dev image on loopback 9330 over FakeTools and scripted jobs, no agent session started), at 1440x900 and 390x844, light and dark: open Launch agent; restart the server with the same secret between page and Start: Start works (no 403), shows "Starting Harness One…" then a failed Start's alert, output and Try again; Try again, untick Remote Control, Start: the session's page opens; then the secret deleted and the server restarted: Start shows "This page is out of date: reload and try again." above the buttons with Reload (68x32 desktop, 76x44 phone); Reload reloads, and Start then works. No page errors; the only console line is the browser's own for the intended 403. Live after `anfs ui restart`: session.secret 0600, 64 bytes; a refused Start answers 422 with its message, a stale token 403 with the out-of-date message and anfs-reload.

  Security review of the secret's handling (the security-audit skill, guidance mode, on the change):
  - Where: `~/.local/state/anfs/tools/anfs-ui/session.secret`, outside every repo and image; its path in the environment, never its bytes; `ppm remove anfs/ui` takes it with the state. Tests write it only in temp directories.
  - Made: 64 bytes of SecureRandom (Roda's minimum; its cipher and HMAC keys derive from it), written to a file of its own beside it (O_CREAT|O_EXCL|O_NOFOLLOW, 0600 and fchmod 0600, fsync), then link()ed into place, which never overwrites: a start that loses the race reads the winner's. The parent is made 0700 when it is missing.
  - Read: opened O_NOFOLLOW (a link refused), checked on the open descriptor (fstat: no gap between check and read): a regular file, this user's, no group or other bits, exactly 64 bytes. Others-readable or the wrong size: replaced by a new one (rename, atomic) with a warning naming the path; not this user's or not a file: the ui refuses to start, naming the path.
  - Never printed: errors and the warning name the path and the reason only (session_secret_test checks the warning does not hold the bytes).
  - What a leak would give: a session holds only its CSRF secret (the ui has no login). Writes stay guarded by may_act? (loopback, or a tailnet login ANFS_UI_WRITERS lists through the serve), the Origin check and the SameSite=strict cookie; a forged cookie and token pair gives nothing a same-user process could not do already. Sessions keep Roda's limits (max_seconds, max_idle_seconds); the secret never rotates by itself: to end every session, delete the file and `anfs ui restart`.
  - Residual: a filesystem without link() (some network mounts) would refuse the start; the container way (on hold) keeps the secret only for its container's life; the 500 line a raised write answers is what the failure page already showed.
