---
type: item
id: anfs-g00vb
title: "Headless Chrome runs leave Chrome's code_sign_clone copies behind: 765 GB, the disk full"
kind: bug
state: draft
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T03:30:20+08:00"}
---

# Headless Chrome runs leave Chrome's code_sign_clone copies behind: 765 GB, the disk full

Found 2026-12-23: the Mac's data volume was 100% full (752 MB free of 460 GB).
`$TMPDIR/../X/com.google.Chrome.code_sign_clone` held 341 clones of Chrome (about 2.2 GB each,
765 GB in all), made since 2026-11-15, the newest on 2026-12-22. macOS Chrome clones itself at each
launch and removes the clone when it quits normally; a killed instance leaves it. Our headless
runs (the anfs-ui-page skill's headless Chrome check, agents' screenshots, the ui's browser
tests) are the likely source: each launch, killed rather than quit, leaves a copy.

The person clears it by hand (Chrome quit, the folder's contents removed).

Fix: our headless runs use chrome-headless-shell (or Chromium), which does not make the clone;
or quit Chrome cleanly; and a check (anfs tool check, or a doctor) that warns when the folder
grows. Find every place that launches Chrome headless (skills, ui tests, axi, agents' scripts).

Screenshots and the binary to use (chrome-headless-shell or Chrome for Testing, which make no clone; chrome-devtools-axi), and every place we launch headless Chrome: [anfs-pi1lb](anfs-pi1lb-screenshots-firstmate-s-chrome-devtools.md).
