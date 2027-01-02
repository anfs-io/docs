---
type: item
id: anfs-5w57c
title: "ui 0.25.0: the rail drew unstyled after a Turbo visit; styles.css's version ignored app.css"
kind: bug
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T07:20:13+08:00"
generated: {by: claude-code, at: "2026-12-19T07:20:11+08:00"}
---

# ui 0.25.0: the rail drew unstyled after a Turbo visit; styles.css's version ignored app.css

The person (2026-12-19, screenshot): after ui 0.25.0 the rail drew as a bare bulleted list. The
server's app.css had the rail's rules; the browser kept the old one. styles.css (which @imports
app.css into the app layer) was versioned by its own content only, and its link was not
Turbo-tracked, so a Turbo visit kept the old stylesheets while the new markup arrived.

## Log

- 2026-12-19: core ui 0.25.1: Anfs::Assets.bundle versions styles.css by its own and app.css's
  digests; its link and plugins' stylesheet links are data-turbo-track="reload", so a changed
  stylesheet reloads the page on the next visit. Specs: 290, 0 failures; RuboCop clean.
- 2026-12-19: the person still saw it after Cmd-R in 0.25.1 (incognito fine): the browser kept
  /app.css itself. core ui 0.26.1 serves styles.css with the @import at app.css's versioned URL.
