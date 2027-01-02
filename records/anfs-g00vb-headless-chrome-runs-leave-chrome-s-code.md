---
type: item
id: anfs-g00vb
title: "Headless Chrome runs leave Chrome's code_sign_clone copies behind: 765 GB, the disk full"
kind: bug
state: draft
name: puffin
created_at: "2026-12-23T03:30:20+08:00"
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
or quit Chrome cleanly; and a check (anfs tool validate, or a doctor) that warns when the folder
grows. Find every place that launches Chrome headless (skills, ui tests, axi, agents' scripts).

Screenshots and the binary to use (chrome-headless-shell or Chrome for Testing, which make no clone; chrome-devtools-axi), and every place we launch headless Chrome: [anfs-pi1lb](anfs-pi1lb-screenshots-firstmate-s-chrome-devtools.md).

## Log

### 2026-12-27

- Rebased onto main and merged ff-only: kernel@8b40d308, extensions@e961fe2
  - kernel@8b40d308 (was e625941): the skill's description keeps main's "anfs/wim's ui/ is the
    example", now "headless browser check".
  - extensions@e961fe2 (was adf74a8), firstmate 0.1.8 (main had 0.1.7 already): the browser and
    browser.env under main's `~/.local/share/anfs/tools/firstmate` (8eed8d6), not
    `~/.local/share/firstmate`; package.yml keeps main's layer and service_path.
  - Tests: `packages/firstmate/tests/browser.bats` 6/6 (npx stub, temp HOME); kernel
    `tests/ownership.sh`, `layering.sh`, `calls.sh` pass. No other `channel: "chrome"` or Google
    Chrome launch in kernel, extensions or the sdk's ui-kit. anfs/firstmate is not installed here
    and both skills are linked live: nothing to reinstall.
  - On 2026-12-27 one `code_sign_clone` (2.9 GB) is left, against 341 (765 GB) on 2026-12-23.

  Left: the warning when the clone folder grows waits on anfs-pi1lb Q7 (not yet answered); Linux
  libraries for Chrome for Testing; the agents' ad-hoc scripts outside the sources.

### 2026-12-23

The person approved anfs-pi1lb's recommendations 1-5 for this bug. On branches `g00vb`, not merged
or pushed: kernel@e625941, extensions@adf74a8.

- **anfs-ui-page** (kernel): the check runs Playwright's own headless browser (`chromium.launch()`
  with no `channel`: its chromium-headless-shell), never `channel: "chrome"`, the clones' main
  source. "The headless Chrome check" is "The headless browser check".
- **ux-design** (extensions, ours, anfs-xbpk): critique.md's one-shot screenshot uses
  chrome-headless-shell fetched by `npx @puppeteer/browsers install chrome-headless-shell@stable`,
  not `/Applications/Google Chrome.app`; chrome-devtools-axi and Playwright with no `channel`
  listed first.
- **anfs/firstmate 0.1.7** (extensions): chrome-devtools-axi 0.1.39 -> 0.1.46, which has
  `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH` (chrome-devtools-mcp's `--executablePath`; it wins over
  `CHROME_DEVTOOLS_AXI_CHANNEL` in launch modes, ignored with `AUTO_CONNECT` or `BROWSER_URL`).
  install.sh fetches Chrome for Testing at `meta.firstmate.chrome` (159.0.8154.112, stable today)
  with `@puppeteer/browsers` at `meta.firstmate.browsers` (3.3.3) into
  `~/.local/share/firstmate/browsers`, prunes other versions, and writes the path to
  `~/.local/share/firstmate/browser.env`; firstmate.toml's `[env]` reads it (`_.file`; skipped
  when missing) and sets `CHROME_DEVTOOLS_AXI_IDLE_TIMEOUT_MS=900000` (an idle bridge quits with
  its browser). `npm:chrome-devtools-mcp` 1.17.0 is pinned (axi takes the one on `PATH`, not
  `npx @latest`). `firstmate doctor` fails without the browser; `pre_remove` stops the bridge.
  README, "chrome-devtools-axi's browser".
- **Docs**: records/026wmf03oc-roda-apps.md names the binary (Chrome for Testing or a headless shell, never
  the installed Google Chrome); anfs-3u87v recommendations 5-7 amended (chrome-devtools-axi, text
  first, on Chrome for Testing; Playwright for scripted flows and pixel baselines only, without
  `channel: "chrome"`).
- **Tests**: `packages/firstmate/tests/browser.bats` 6/6 (npx stub; mise reads the `[env]`; doctor).
  `anfs tool check packages/firstmate`: the same as on main (libraries and completion fail, as
  before). Proved on this Mac: the real install.sh step fetched Chrome for Testing 159, and
  chrome-devtools-axi 0.1.46 with chrome-devtools-mcp 1.17.0 opened a page (the text snapshot),
  took a screenshot and stopped: no process left, no `com.google.Chrome.code_sign_clone` folder.
  The shell's `--screenshot` line of critique.md, run with 158, the same. The roundtrip (podman)
  was not run.

Open: the warning when `$TMPDIR/../X/com.google.Chrome.code_sign_clone` grows (pi1lb
recommendation 7); Linux libraries for Chrome for Testing are not declared by the package; the
agents' ad-hoc scripts outside the sources.
