---
plan: agents/03-ui (ui-time)
job: ui-time
created_at: "2026-10-24T14:00:00+08:00"
---

# Log: ui-time (local times, Activity's empty state, Push)

Three small ui changes the person asked for (the third added during the job). Core commits `6a7d470` and the confirm after it, on branch ui-time, not pushed.

## What changed

**1. Times in the viewer's zone.** The container runs in UTC and the person opens the ui from other machines, so the browser converts, not the server.

- `Views::Clock#clock(time)` (components.rb) writes `<time datetime="<UTC ISO 8601, ms>" title="<full UTC>" data-controller="local-time">` with UTC text as the fallback (`HH:MM:SS UTC` today, `Mon D HH:MM UTC` otherwise); nil is the usual muted `–`.
- Used for every time the pages show: Events' Time column, Activity's Started, each panel's "Last changed", and the bus line's "since" (overview and Events).
- `public/local_time.js` (pure: `short`, `full`) and `controllers/local_time_controller.js`: the time alone when it is today in the browser's zone, else the date and time (the year when not this year); the title is the full date and time with the zone and its IANA name.
- A Stimulus controller per `<time>` connects for every element written, so the event stream's Turbo replaces get it too, with no extra wiring.
- Sorting is untouched: cells keep `data-sort-value` (ISO UTC), which the sort controller reads before the text.
- `EventLog.time` now keeps UTC (`.utc`, was `.localtime`); `clock` uses `getutc` so it never mutates the caller's Time.
- No `TZ` in the container; the README says so.

**2. Activity's empty state.** "Nothing has been run from here yet." is replaced by: what shows here (commands started from this dashboard, with their output), a list of every kind with a button, linked to its page with what its button does (from `Anfs::KINDS` with an `action`, each phrase in `Views::JobList::DOES`; a spec keeps the two in step), that the list is in memory and a restart clears it, and that terminal commands are not listed.

- A viewer who may not act (another machine without `ANFS_UI_REMOTE_ACTIONS=1`) also reads why they see no buttons; `JobList` takes `may_act:` from the app.
- There is no heading on `/jobs` (the layout gives Activity none), so the one-line description sits at the top of the panel when it has rows: "Commands started from this dashboard, newest first. Cleared when the ui restarts."

**3. Push on unpushed sources.** Sources' kind gets an `action`: `push` for a row whose status includes `unpushed` (`unpushed` and `dirty, unpushed`: `anfs src push` pushes commits regardless of uncommitted changes). It runs `anfs src push -y <source>` as a dashboard job (Jobs, the API strips `-y` and adds yes), so it is in Activity, with the same rules as the other buttons: offered only on rows that say so (422 otherwise), local-only unless `ANFS_UI_REMOTE_ACTIONS=1` (403), same-origin, and it asks "Push <source>?" the way Remove asks (`data-turbo-confirm`, `Views::Panel::CONFIRM`), the coordinator's decision after this log's first version.

- A failure keeps git's stderr in the job's output (local: `popen2e`; API: the stream carries stdout and stderr) and shows its last line as the reason in Activity and under the source's row.

## Decisions

- JS formatting is tested: the ui already runs `node --test spec/js` from sort_spec when node is on PATH, so `spec/js/local_time_test.mjs` joins it (fixed locale `en-GB` and explicit zones; the tooltip test only matches parts, as ICU punctuation varies by version).
- Locale (12/24 h, date order) is the browser's; only the shape (time today, date and time otherwise) is fixed.
- The server's fallback says `UTC` so a page without JS never passes UTC off as local.
- Version: the pre-commit hook did not bump (`containers/ui — already 0.3.3 since 0.3.2 was pushed`): ui stays 0.3.3 until the next push.

## Tests

- `bundle exec rspec`: 114 examples, 0 failures (106 before; 8 new), node 11/11 inside it; `bundle exec rubocop`: 39 files, no offenses.
- Run as `anfs work run ui-time core -- <iso> <cmd> </dev/null`: `env -i`, HOME, every `XDG_*` and TMPDIR under the job's TMPDIR, gems in `$TMPDIR/bundle` (`BUNDLE_PATH`), a no-op `mise` on PATH for the ruby install's reshim plugin. No podman, no ui container, no bus.

## By hand, after merge

- `pcm down ui && pcm up ui` (`app.rb`, `lib/` and `public/` changed; views alone would reload).
- Hard-reload the browser once so the new `app.js` and controller load.

## Decided

- The premise that a push from the ui fails was that the container has no credentials. But commands go through the toolkit API, which runs `anfs src push` on the host as the person (launchd on macOS), unattended: with an agent key or a credential helper that needs no prompt, it succeeds. Decided: Push confirms, as Remove does.
- `no upstream` sources get no Push (`anfs src push` never sets an upstream): fine.
- A page left open past midnight keeps "today" times until its next re-render: fine.

## Open questions

- None.
