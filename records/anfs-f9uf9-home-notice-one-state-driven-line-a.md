---
type: item
id: anfs-f9uf9
title: "Home notice: one state-driven line, a button, a session dismiss; plugins add theirs"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T07:03:56+08:00"
closed_at: "2026-12-19T07:03:56+08:00"
generated: {by: claude-code, at: "2026-12-19T06:57:44+08:00"}
---

# Home notice: one state-driven line, a button, a session dismiss; plugins add theirs

Point 4 of anfs-nqwgb: a notice at the top middle of Home, after Tailscale's "Did you know": an
icon, one line, a primary button to where it is dealt with, a dismiss. From the toolkit's state,
one at a time by tone: a failing check (the bus down, a plugin that did not load, commands failed
today, a kind's status in a bad tone), what waits on the person (each plugin attention with lines),
a newer version (ppm list's outdated packages). Dismissed per notice for the browser's session (a
session cookie); a notice that changes comes back. Plugins add theirs with `notice { ... }`.

Not done, noted: updating from the notice (the button goes to the filtered Packages page: a kind's
row offers remove, not install, on an outdated package, and Home runs nothing); a source behind its
upstream (nothing is fetched: `anfs src list` cannot say so without a new call).

## Log

### 2026-12-19

- state: draft → done (claude-code)
- (claude-code) core df4f3c5 ui 0.24.0: Anfs::Notice, Anfs::Notices, Views::Notice, the notice
  controller (public/notice.js), the plugin hook (Anfs::PluginNotices); c8667b7 0.24.1 and 422a81a
  0.24.2: the notices not shown hidden by [&[hidden]]:hidden (app.css is the lowest layer, no
  preflight, so the flex utility beat the hidden attribute; specs passed, the browser showed all
  three). Verified in headless Chrome at 1440x900 and 390x844, light and dark: one shown, its
  button goes to its page, a dismiss shows the next and holds over a reload.
