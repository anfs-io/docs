---
type: item
id: anfs-60csf
title: "The ui's heat map: where a person's attention goes in a demo, kept local, with consent"
kind: idea
state: done
unit_id: 8mw2aomzbf
name: stencil
created_at: "2026-12-31T07:48:21+08:00"
closed_at: "2026-12-31T09:20:32+08:00"
needs: person
generated: {by: claude, at: "2026-12-31T07:48:22+08:00"}
---

# The ui's heat map: where a person's attention goes in a demo, kept local, with consent

## Why

The person (2026-12-31): in our first demos (confetti anfs-11wbv, the first internal person, Friday 2027-01-01, then others) we want feedback on where a person's attention goes in the ui: a heat map of the mouse (moves, clicks, scrolls), and where they hesitate.

## What

- **Record** a ui session in the browser: pointer moves, clicks, scrolls, the page and the viewport, with timestamps. rrweb (MIT, the recorder behind most session-replay tools) records the DOM's changes and events as JSON; a small part of our own would record only pointer events.
- **Keep it on the machine**: written by the ui to a local file per session (never sent out), the person's consent asked first (a banner, off by default, on for a demo), masked text inputs and anything sensitive, deleted on request.
- **Show it** in the ui: a heat map over each page (clicks and dwell, by viewport), and a replay of a session.
- Options weighed: rrweb with our own viewer (light, local); OpenReplay or PostHog self-hosted (heat maps and replay built in, but heavy containers); Grafana Faro into our telemetry (front-end traces, no heat maps). Rec: rrweb, local.

## Questions

1. For Friday, or after? Rec: after (the freeze is Friday 17:30; for Friday, a screen recording made with her consent gives the same feedback).
2. rrweb with our own viewer, or a self-hosted product (OpenReplay, PostHog)? Rec: rrweb.
3. Where the ask shows: over every page until this browser answers (built), or on Home only? Rec: every page (a person who never opens Home is still asked; one answer silences it).
4. How long an answer lasts: Record until the browser quits, Not now a year (built)? Rec: as built (recording never outlives the browser session the person said yes in).
5. A page's heat map by its exact path (built: every item's page is its own map), or by its route (`/:org/items/:item_id`, one map for all item pages)? Rec: by path for Friday; by route after the demo, as the telemetry's route names do it.
6. Recordings are the ui's own (no command, against "the command first, then its ui"): add `anfs ui recording list|show|rm` later? Rec: later, with a retention setting (`ANFS_UI_RECORDING_DAYS`); for now a recording stays until deleted on the page.

## Log

### 2026-12-31

- state: draft → done (claude): built and live; questions 3-6 built as their Rec
- Built and live (kernel 07437a34..8765623c, merged ff, `anfs ui restart`): the ui's Recordings. Turn it on in the browser to record: the ask over every page ("Record this session to improve anfs: your mouse, clicks and scrolls stay on this computer", **Record** / **Not now**), or Admin › Observe › Recordings (`/admin/recordings`) › Record this browser; a red **Recording** in the top bar while on, which stops it. rrweb 2.3.1 (MIT) vendored in `containers/ui/public/vendor/rrweb` (sha512-pinned, its licence beside it, `bin/vendor-rrweb`), loaded only while on; every input's text masked, `[data-sensitive]`, the CSRF token and hidden inputs blocked; batches to `POST /admin/recordings/<id>/events` (guarded as a write, only while the consent cookie is on), a file per tab under the ui's state (`~/.local/state/anfs/tools/anfs-ui/recordings/<id>.ndjson`, 0600). The page lists recordings (when, how long, pages, Delete) and the pages recorded; a recording's replay (play, scrub, speed, its pages as jumps); a page's heat map per width (phone under 640, tablet to 1023, desktop) of clicks or where the pointer rested, over the latest visit's snapshot. `ANFS_UI_RECORDING=0` (`anfs ui config set`) turns it all off. Questions 3-6 above are built as their Rec.
- Checked: `test/recordings_test.rb` (20 tests) and the ui's suite (458 runs; the 4 failing are main's own: AppActions, AppRunningJob, HelpContents, StatusMeaning), RuboCop clean, `bats packages/ui/tests` 12/12, `anfs tool validate`, ownership, layering, calls. Headless (a job preview, port 9308, off the bus) at 1440 light and 390 dark: asked, recorded a short session (moves, clicks, a scroll, a Turbo visit), replayed it, drew both heat maps, deleted one, stopped from the indicator; screenshots in [the screens](anfs-60csf-the-ui-s-heat-map-where-a-person-s.screens/). Live after the restart, recording off: the ask shows, nothing of rrweb or the recorder loads, Recordings opens empty.
- Measured (1440, median of 7 loads, three pages): off loads no recorder bytes (only the import map names the files); on, the load event +5 ms at most, the main thread's whole time with the first snapshot +21 to +41 ms (Events, the largest page).
- Seen on the way, not this item's: Home's "Questions for you" links go to `/items/<id>` (unplaced), a 404 in the live ui; the Events page renders `style="day"` attributes, 90 CSP errors in the console per load.

- The person (2026-12-31, later): for Friday, before the 17:30 freeze: part of the demo. Reverses the earlier reading of "go ahead" as after. Built now: rrweb, local, consent, off by default.
- Q1 (for Friday or after): after, the Rec, given by the person (2026-12-31: "go ahead"); for Friday a screen recording with her consent.
