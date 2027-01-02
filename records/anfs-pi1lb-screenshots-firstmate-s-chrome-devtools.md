---
type: item
id: anfs-pi1lb
title: "Screenshots: Firstmate's chrome-devtools-axi, and a headless Chrome that leaves no clone"
kind: idea
state: draft
needs: person
name: plumber
created_at: "2026-12-23T03:43:04+08:00"
generated: {by: claude-code, at: "2026-12-23T03:41:46+08:00"}
---

# Screenshots: Firstmate's chrome-devtools-axi, and a headless Chrome that leaves no clone

Bug: [anfs-g00vb](anfs-g00vb-headless-chrome-runs-leave-chrome-s-code.md) (341 killed headless
Chrome launches, 765 GB of `code_sign_clone`). Related: [anfs-3u87v](anfs-3u87v-ui-auth-tailscale-identity-passkeys.md)
(recommendation 5 proposes chrome-devtools-axi on the system Google Chrome).

## Spec

The person, 2026-12-23: Firstmate's author is said to have built something that makes taking
screenshots very efficient; find what it is, how it works, and whether it removes our need for
headless Chrome. Compare with a long-lived headless browser we reuse, chrome-headless-shell,
Playwright's, and macOS `screencapture` of a real window, on token cost, speed, headless on
Debian, no disk leak, and how a skill would use it. List every place in our sources that
launches Chrome headless. Focus: incorporate, replace.

## Verdict

The tool is [chrome-devtools-axi](https://github.com/kunchenguid/chrome-devtools-axi) (Kun Chen,
MIT, 0.1.46, 472 stars, 32 commits in 90 days, 23 contributors; a separate repo, not in
Firstmate, which only names it in its briefs: `bin/fm-brief.sh`, `AGENTS.md`). It is not a new
way to capture pixels. It saves tokens by not taking screenshots: `open` returns an
accessibility-tree text snapshot with refs, in TOON, truncated at about 16k chars, with next-step
hints, and `screenshot <path>` writes the image to a file the agent reads only when the look
matters. A detached bridge (localhost:9224) keeps one chrome-devtools-mcp and one browser alive
across commands, so there is one launch per session, not per check. Underneath it is still
headless Chrome: by default the installed Google Chrome (`--channel=stable --headless
--isolated`), the very binary that leaves the clone. So it does not remove headless Chrome; it
reduces the launches and the tokens. The leak itself is fixed by the binary, not the tool: the
clone is made by the full Chrome app only (`code_sign_clone_manager.mm`: the feature
`MacAppCodeSignClone`, on by default, compiled out of Chrome for Testing, cleaned only by a helper
the browser starts on a normal exit; a SIGKILL leaves the clone). chrome-headless-shell is not
the Chrome app and makes none: tried here, a 1280x800 screenshot in 1.8 s, and a launch killed
with `kill -9` left no clone and no process.

## The comparison

| Way | Tokens to the agent | Speed | Headless on Debian | Disk leak | Verdict |
|---|---|---|---|---|---|
| chrome-devtools-axi (on Google Chrome, its default) | lowest: text snapshot, image only on demand; author's benchmark 79k input tokens/task vs 185k raw chrome-devtools-mcp | one launch per session, then per command | yes (node, a Chrome) | yes on macOS, at each killed bridge (its stop escalates to SIGKILL of the group) | integrate, with the binary below |
| chrome-devtools-axi with `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH` = Chrome for Testing or chrome-headless-shell | the same | the same | yes | none from the clone (profile in a temp dir, `--isolated`) | the one to take |
| A long-lived headless browser we reuse (one per host, CDP on loopback; axi's `CHROME_DEVTOOLS_AXI_BROWSER_URL` or `MCP_SERVER_URL` attaches) | the same as axi | no launch at all | yes (a pcm container or a user service) | only if it is Google Chrome and killed | watch: worth it when several agents check at once |
| chrome-headless-shell, its own `--screenshot` | a full image per check (~1.1-1.6k tokens at 1280x800-1440x900, *unsure*, Claude's resize rule) and no DOM, no console | 1.8 s a shot, measured | yes (Debian package or the Chrome for Testing download) | none | adopt as the binary, and for one-shot shots |
| Playwright's (`chromium.launch()` with no `channel`) | as the script prints; images if it takes them | a launch per script | yes | none: headless uses Playwright's chromium-headless-shell (cached here, `ms-playwright/chromium_headless_shell-1223`) | keep for scripted flows and pixel baselines (anfs-1fws), without `channel: "chrome"` |
| Playwright with `channel: "chrome"` (what we do now) | the same | the same | needs Google Chrome installed | yes: the 341 clones | stop |
| macOS `screencapture -l <window>` of a real window | a full image | fast | no: needs a GUI session, Screen Recording permission, a visible window | none | ignore for agents; fine for the person |

## Where we launch Chrome headless (rg -L, 2026-12-23)

1. `kernel/skills/anfs-ui-page/SKILL.md` ("The headless Chrome check"): Playwright from npx,
   `channel: "chrome"`, headless Google Chrome. The main source of the clones.
2. `docs/standards/roda-apps.md` (around line 376): says each changed page is "checked in headless
   Chrome"; it names no binary.
3. `extensions/skills/ux-design/references/critique.md` ("Taking screenshots"):
   `/Applications/Google Chrome.app/.../Google Chrome --headless=new --screenshot`, and
   `npx playwright screenshot` as the fallback. Also mirrored in `.claude/skills/ux-design/` and
   `.agents/skills/ux-design/`.
4. `extensions/packages/firstmate/home/.config/mise/conf.d/firstmate.toml`: `npm:chrome-devtools-axi`
   0.1.39; Firstmate's crewmates are told to use it for any browser work (`bin/fm-brief.sh`), and
   `bin/fm-lavish-url.sh` runs it in its own session. Default binary: Google Chrome.
5. anfs-3u87v recommendation 5 (proposed, not built): chrome-devtools-axi on "the system Google
   Chrome".
6. Agents' ad-hoc scripts, outside the sources: Playwright `chromium.launch({ channel: "chrome" })`
   in the scratchpad (`headless.cjs`, `check.mjs`, `hw0r8.mjs`, `ivt4w.mjs`, `c49.mjs`,
   `scroll.js`, from the skill in 1). They call `browser.close()`, but a Bash timeout kills them
   first; also nine `chrome-*` profile directories left there.
7. Not a launcher: the ui's tests (`kernel/containers/ui/test`: Minitest with rack-test, `test/js`
   under `node --test`) start no browser. penpot's exporter (`extensions/containers/penpot`) runs
   headless Chromium inside its own container, not on the Mac.

## Ideas to lift

1. Text first, image on demand: a check reads the accessibility snapshot and the console, and
   takes a screenshot to a file only for the look (lands in anfs-ui-page and ux-design).
2. One browser per session, reused across commands, with an idle timeout
   (`CHROME_DEVTOOLS_AXI_IDLE_TIMEOUT_MS`) so an abandoned one quits itself (lands in the
   chrome-devtools-axi package of anfs-3u87v).

## Risks

- chrome-devtools-axi runs `npx -y chrome-devtools-mcp@latest` unless `CHROME_DEVTOOLS_AXI_MCP_PATH`
  is set (anfs-3u87v already says pin it). Fast-moving: 47 npm releases since 2026-03-27.
- chrome-devtools-mcp with chrome-headless-shell as `--executablePath`: Puppeteer supports the
  shell, but this pairing was not run here (*unsure*); Chrome for Testing is the safe default.
- Chrome for Testing and the shell are downloads to pin and update (Puppeteer's
  `@puppeteer/browsers`, or Playwright's own); both are already in this Mac's caches.
- The benchmark is the author's own, unreplicated.

**Needs the person:**

1. The binary: every headless run uses chrome-headless-shell or Chrome for Testing, never the
   installed Google Chrome? Recommendation: yes. It closes anfs-g00vb's cause whatever kills the
   run.
2. anfs-ui-page and roda-apps.md: drop `channel: "chrome"` (Playwright's default is its headless
   shell) and name the binary in the standard? Recommendation: yes, a task, XS.
3. ux-design's critique.md: replace the Google Chrome `--screenshot` line with chrome-headless-shell
   (Debian: the same, from the Chrome for Testing download), keeping its flags? Recommendation: yes.
4. anfs-3u87v recommendation 5: the chrome-devtools-axi package sets
   `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH` to a pinned Chrome for Testing (or the shell, once tried)
   and `CHROME_DEVTOOLS_AXI_IDLE_TIMEOUT_MS`, instead of the system Google Chrome; firstmate then
   depends on it? Recommendation: yes, amend 3u87v rather than file a new item.
5. Then make chrome-devtools-axi the agents' way to check a page (snapshot and console first, a
   screenshot to a file for the look), with Playwright kept only for pixel baselines?
   Recommendation: yes, after 3u87v recommendation 7's trial.
6. A long-lived shared browser per host (a pcm container on Debian): not now; revisit when
   several agents check pages at once. Recommendation: watch.
7. The check anfs-g00vb asks for (warn when `$TMPDIR/../X/com.google.Chrome.code_sign_clone` holds
   more than a few clones) stays, as the guard for the person's own Chrome and any run that slips
   back to it? Recommendation: yes.

## Follow-ups proposed (not filed)

- task, unit ui: anfs-ui-page, roda-apps.md and ux-design use the headless shell (2 and 3).
- edit of anfs-3u87v recommendation 5 (4).

## Follow

For anfs-pu32: "follow chrome-devtools-axi: the agents' browser CLI; watch its binary defaults and
the chrome-devtools-mcp pin."

## Sources (read 2026-12-23)

- https://github.com/kunchenguid/chrome-devtools-axi (README, `src/bridge.ts` launch args and
  shutdown, `src/client.ts` stop), commit 5640dd5 of 2026-12-22; npm registry for the version.
- https://github.com/kunchenguid/firstmate (`AGENTS.md`, `bin/fm-brief.sh`, `bin/fm-lavish-url.sh`),
  commit ed7ea46 of 2026-12-17.
- https://axi.md (the AXI principles, the browser benchmark).
- https://chromium.googlesource.com/chromium/src/+/main/chrome/browser/mac/code_sign_clone_manager.mm
  (the clone, its cleanup helper, `kMacAppCodeSignClone`, the Chrome for Testing exclusion).
- Tried on this Mac: chrome-headless-shell 158.0.8127.88 from `~/.cache/puppeteer`, a screenshot
  and a `kill -9`; no clone, no process left.
- Our side: `extensions/packages/firstmate`, `records/l3u66vvm1l-firstmate-foundation.md`,
  `records/op6dkcqdek-orchestrators-eval.md`, anfs-3u87v, anfs-g00vb.
