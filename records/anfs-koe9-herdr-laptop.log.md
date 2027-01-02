# Log: 01-herdr-laptop

## Facts, 2026-12-12

Checked before building, as the plan asks. Nothing was installed into the person's HOME, PATH,
`~/.local` or `/Applications`. Before starting: `command -v hc herdr` found nothing, and so did
`pgrep -fl herdr`. Every run used a temp HOME under the session scratchpad, with `XDG_*` and
`HC_SESSION=probe`. `SSH_CONNECTION` was set so the core started directly, not as a launchd job
in the person's gui domain. Afterwards no `hc` process or `dev.herdr.*` launchd job was left,
and nothing was in `~/.local/bin` or `~/.local/share/herdr-core`.

Versions: herdr-core 0.1.23 (`releases.herdr.dev/core/latest.json`), Herdr app 0.1.21
(`app/latest.json`, `core_min` 0.1.11), herdr TUI 0.9.5 (GitHub release). Sources: the two
install scripts (downloaded and read), herdr-core `master` (README, CHANGELOG,
`docs/{security,commands,templates,machines}.md`, `schema/README.md`,
`src/platform/{macos_launchd,systemd,unix_login}.rs`, `cli/update.rs`, `client.rs`), herdr-app
`master` (README, `distribution/install.sh`, `src/{core_bin,programs,update,setup,settings,hc}.rs`),
herdr TUI `master` (`docs/next/.../integrations.mdx`, `src/integration/`).

### 1. herdr-core's install

- **The script** (`https://releases.herdr.dev/core/install.sh`, POSIX sh) fetches
  `core/latest.json` (with `HC_VERSION=X`, `core/X/manifest.json`, an exact version), downloads
  `core/<v>/herdr-core-<os>-<arch>.tar.gz` and checks its SHA-256 against the manifest. Nothing
  signs the manifest separately. The script trusts HTTPS and the release server. Targets:
  macos/linux × x86_64/aarch64, plus windows; Linux builds are static.
  - On **macOS** (as a user, into `$HOME`), the tarball's **`Herdr Core.app`** is checked with
    `codesign` (team `2W9652Q7QR`, id `dev.herdr.core`) and installed with
    `herdr-core --hc-install-bundle`. Tested in a temp HOME, it wrote
    `~/.local/share/herdr-core/{versions/<hash>/,current,active/,Herdr Core.app,install.lock}`, plus
    `~/.local/bin/herdr-core` and `~/.local/bin/hc`, both symlinks to
    `…/current/Contents/MacOS/herdr-core`.
  - On **Linux**, it installs the bare binary as `~/.local/bin/herdr-core` and links `hc` to it.
  - It links `hc` only if no `hc` is on PATH. `HC_INSTALL_DIR` changes `~/.local/bin`.
  - If a core is already there, the script updates it in place (`hc update --from`, terminals
    kept). It refuses an older version (downgrading needs `hc update --from … --force`).
  - A fresh install does not start a core.
- **No service is installed.** The CLI, or the app, starts a core when it needs one:
  - **macOS:** a one-shot launchd job in `gui/<uid>`, label `dev.herdr.core.<pid>.<ns>`. Its
    plist sits under `/tmp/hc-launchd-*` and is deleted. This gives the core its own coalition,
    so quitting the app doesn't kill it. There is no LaunchAgent in `~/Library/LaunchAgents`.
    Over SSH, the core is spawned directly.
  - **Linux:** transient `systemd-run --user` units. Surviving logout needs
    `loginctl enable-linger`, which hc warns about. Not needed on the laptop.
  - A newly started core takes its environment from the person's **non-interactive login shell**
    (`$SHELL -l -c`), not from whatever started it (0.1.23).

  So stack/herdr declares no launchd or systemd unit (plan item 2's "if a service" does not apply).
- **Update:** `hc update` (latest), `hc update --version X` (meaning *at least* X),
  `hc update --from <file>`. If the binary's path contains `/Cellar/`, `/nix/store/` or
  `/mise/installs/`, `hc update` refuses and says to use that package manager instead
  (`client::installed_by_path`).
- **mise:** no registry entry for herdr-core. `mise registry` has only `herdr` (the TUI:
  `aqua:herdrdev/herdr`, `github:herdrdev/herdr`). herdr-core's GitHub releases are **empty**
  (tags only, `v0.1.23`…); its builds are published only on `releases.herdr.dev`. So
  `aqua:`/`ubi:`/`github:` can't install it. Only mise's `http:` backend could, pointed at
  `releases.herdr.dev/core/{version}/herdr-core-{os}-{arch}.tar.gz`. Not tried. Two
  consequences:
  - hc and the app would treat a mise core as package-managed: neither would update it.
  - On macOS it would run from inside a bundle under `mise/installs/`, and nothing documents that.
- **hc has no completion command** (`hc completion` / `completions`: unrecognized). For the
  `anfs_complete` in plan item 2, we write it by hand from `hc --help`.

### 2. The desktop app

- **No cask.** The script (`https://releases.herdr.dev/app/install.sh`) installs:
  - **macOS:** `~/Applications/Herdr.app` (the user's Applications folder, not
    `/Applications`), `lsregister`'d, and links `~/.local/bin/herdr-app`. Apple Silicon only:
    the manifest has no `macos-x86_64` build, and the script refuses Intel Macs.
  - **Linux:** `~/.local/share/herdr-app/`, `~/.local/bin/herdr-app`, a `.desktop` file and an
    icon.
- **The core:** the app script runs the core's installer only if `~/.local/bin/herdr-core` is
  missing and no `herdr-core` is on PATH. If one exists it is left alone ("the app updates it").
  The app carries no core of its own (`core_bin.rs`). It looks for one in this order:
  1. `core` in its `settings.json` (`~/.config/herdr-app/`);
  2. its own PATH;
  3. the usual places: `~/.local/bin`, `/opt/homebrew/bin`, `/usr/local/bin`, mise shims, nix,
     cargo, `~/.local/share/herdr-core/current/…`;
  4. the login shell's PATH.

  A candidate counts only if `--version` says `hc …`. So if stack/herdr has installed the core
  first, the app uses that core. stack/herdr-app should `depends: [herdr]`.
- **The app keeps the core updated.** Updates are on by default (`updates: auto|notify|off` in
  its `settings.json`; the env var `HERDR_APP_NO_UPDATE` also turns them off). The app checks
  `app/latest.json` and `core/latest.json` every hour. It offers or applies a newer core of the
  same generation, and runs `hc update` on its first start after an app update. A core whose
  path marks it package-managed is never updated. **Consequence:** a pinned `HC_VERSION` in
  stack/herdr is only where the core starts. The app moves it forward unless its updates are
  `off`/`notify` or the core is mise-managed.

### 3. How herdr-core starts an agent

Tested in the temp core with a probe script and a temp `.zshenv`/`.zprofile`/`.zshrc`. The
`.zshrc` defined a function `probefn` and exported `PROBE_ZSHRC`:

| How it starts | What runs | Login exports | `.zshrc` (functions) |
| --- | --- | --- | --- |
| `hc run <prog> [args]` (argv) | **exec'd directly by the holder** (`herdr-core hold`) | yes (the core's login env) | **no**: `hc run probefn` → `spawn_failed: No such file or directory` |
| `hc run "<line>"` (a quoted line) and templates' `command:` | `sh -c <line>` (plain `sh`, not `$SHELL`, not interactive) | yes | no |
| `hc run --bg` with no program (a pane's shell) | `$SHELL -l`, interactive (`$-` has `i`); `shell = [...]` in `~/.config/herdr-core/config.toml` changes it | yes | **yes**: `probefn` worked |
| `hc run zsh -ic probefn` | zsh, interactive | yes | **yes** |
| **The app's agent menu** (`programs.rs`) | **`$SHELL -lic '"$@"; exec "$0" -li' $SHELL <agent>`** on macOS (`-ic` on Linux) | yes | **yes** |

So **fnox's wrappers apply** in two cases:
- agents started from the app (its menu, or typed into a pane's shell);
- agents started with an explicit `zsh -ic`/`-lic`.

They **do not apply** to `hc run pi`, a template's `command: pi`, or an agent started by another
agent (`hc run --bg … pi`). The config's `shell = [...]` affects only shells (no program), not
explicit commands. herdr has no setting that runs every command through the person's shell.

Not tested (risk): kept panes resumed after a reboot or core crash. The program's OSC 7577
resume command (pi sends one) runs again "without Pi's environment". If that is exec'd or run by
`sh -c`, a resumed pi has no keys. Check it in the smoke test.

### 4. `herdr integration install` on herdr-core

- **It is the TUI's command** (`herdr`, 0.9.5), not hc's and not the app's:
  - `hc --help` has no `integration`.
  - The app's repo has no integration code.
  - The TUI's integration scripts do nothing unless `HERDR_ENV=1`, `HERDR_SOCKET_PATH` and
    `HERDR_PANE_ID` are set (`assets/claude/herdr-agent-state.sh`, pi's `.ts`, opencode's
    `.js`). The TUI's server sets them; herdr-core terminals set only
    `HC_SCOPE HC_SESSION HC_TERMINAL_ID HC_TERMINAL_SOCKET` (the probe's env). The app passes
    only `TERM`, `COLORTERM` and `TERM_PROGRAM=herdr` (`hc.rs`).

  So **under herdr-core the integrations are inert**: they report to a TUI socket that isn't there.
- **herdr-core needs no integration for status.** Status is whatever the program reports through
  **OSC 7501**; hc never guesses from the screen (README, `schema/README.md`). The harnesses
  report it themselves:
  - **pi 1.9.1:** tested. In the temp core, with no integration installed, `hc get` gave
    `"status":{"app":"pi","state":"idle"}`. pi's CHANGELOG and `docs/terminal-setup.md`
    document OSC 7501, and OSC 7577 for resume.
  - **opencode 2.5.1:** found in the binary (`]7501;state=`, `setProgramStatus`, OSC 7577
    strings). Not run, because it might reach the person's running opencode server.
  - **Claude Code 2.1.345:** the binary has "OSC 7501 reply" strings, and the app maps the 7501
    app name `claude-code` to Claude. No OSC 7577, so a Claude pane comes back as a plain shell.
    Not run, so as not to touch the person's Claude login in the keychain. **Confirm in the
    smoke test.**
- **What the TUI's install writes, and whether it merges.** Run in a temp HOME against a crafted
  `settings.json` with stack/claude's entries (`…/wsm.d/claude/hook` on SessionStart, Stop,
  UserPromptSubmit and SessionEnd, plus `statusLine`) and chorus's (`…/chorus/claude/hook` on
  SessionStart and PreToolUse), and with OpenCode and pi files that weren't herdr's:
  - **claude:** writes `~/.claude/hooks/herdr-agent-state.sh` (v11) and **appends** one
    SessionStart entry: matcher `^(startup|resume|clear|compact|fork)$`, command
    `bash '<home>/.claude/hooks/herdr-agent-state.sh' session`, timeout 10.
    - It is a **targeted edit, not a rewrite**: every other entry, `statusLine`, `permissions`,
      `model` and the formatting were kept. The diff is only the added entry.
    - Reinstalling leaves the file byte-identical.
    - It needs `~/.claude` to exist; `CLAUDE_CONFIG_DIR` is honoured.
    - chorus's own merge filter (its `MERGE`, run with yq over the result) kept herdr's entry,
      since herdr's command doesn't match `/chorus/claude/hook$`. stack/claude's filter
      (`/wsm.d/claude/hook$`) is the same kind.
  - **opencode:** writes `plugins/herdr-agent-state.js`, `herdr-tui-session.js` and
    `herdr-opencode/tui.js`.
    - It appended `"./herdr-tui-session.js"` to `tui.jsonc`'s `plugin` list, keeping the comment
      and the other plugin.
    - It created `cli.json` (`{"plugins": ["./herdr-opencode"]}`).
    - It left `opencode.json` and our `plugins/chorus.ts` alone.
  - **pi:** writes `~/.pi/agent/extensions/herdr-agent-state.ts` (v9), and nothing else.
    `PI_CODING_AGENT_DIR` is honoured.
  - **uninstall** (all three) brought every file back byte-identical to the original, except
    one: `~/.config/opencode/cli.json` was left behind as `{}`.

### 5. herdr-core's security model (`docs/security.md`)

- The core runs commands as the account that runs it. It is not a sandbox.
- **Anyone who can connect to the API can run commands and read and write files as you.** There
  is no API password and no per-client check. "Other programs running as your account are part
  of the trust boundary."
- **The socket:**
  - Where: `$XDG_RUNTIME_DIR/herdr-core/` if set, else `/run/user/<uid>/herdr-core/`, else the
    session's state directory.
  - On this Mac there is no `XDG_RUNTIME_DIR` and no `/run/user`, so it will be in
    `~/.local/state/herdr-core/default/` (as `default.sock`; the anfs shell sets
    `XDG_STATE_HOME=~/.local/state`).
  - The core creates its state and socket directories **0700**, but does not fix the permissions
    of directories that already exist. In the probe, the directory was `drwx------` and the
    socket `srwxr-xr-x`. `~/.local/state` here is 0755 and `herdr-core/` doesn't exist yet, so
    it will be made 0700.
  - `HC_SESSION` sessions are not security boundaries.
  - `HC_SOCKET` or the config's `socket` can move the socket; keep it in a directory only the
    person can enter.
- **State** (`~/.local/state/herdr-core/<session>/`) holds screens, history and logs, unencrypted;
  treat it as private (terminal output may contain secrets).
- **Remote:** SSH does login, host keys and encryption, and hc adds nothing on top. Adding a
  machine gives local clients that account's commands, files and terminals, and
  `machine add --install`/`update` copies the hc binary there.
- **Updates:** a SHA-256 checked against an HTTPS manifest, with no separate signing key. On macOS
  the bundle is codesign-checked against Herdr's team ID.
- On the laptop, only the person's user can reach the socket, as the plan wants. Nothing extra is
  needed, provided the state directory is created by hc (0700).

### What changes in the plan

- **Decision 1 holds** (herdr-tui rename; stack/herdr is herdr-core; stack/herdr-app installs
  nothing, `depends: [herdr]`).
  - Correction: the app goes in `~/Applications`, and on macOS it is Apple Silicon only.
  - New: **the app updates the core** by default, so stack/herdr's version pin only sets the
    starting version. The person picks one:
    - **(a)** treat the pin as a floor (hc's own `--version` means "at least");
    - **(b)** stack/herdr-app sets `"updates": "notify"` in `~/.config/herdr-app/settings.json`
      (a config file, not an install);
    - **(c)** install the core with mise's `http:` backend, so both hc and the app see it as
      mise-managed and never update it (needs a test on macOS: the signed bundle from inside
      `mise/installs`).
- **Item 2:** no service to declare (the core starts on demand). Completions are hand-written.
  Removal has to undo by hand what the script wrote:
  1. `hc server stop`, after asking: it ends terminals;
  2. `~/.local/bin/{hc,herdr-core}`;
  3. `~/.local/share/herdr-core`;
  4. state `~/.local/state/herdr-core` (the person's, kept unless asked).
- **Decision 2 (integrations by callback) is not needed.**
  - `herdr integration` is the TUI's command (stack/herdr would have to install the TUI just to
    run it), and what it installs does nothing under herdr-core.
  - Status in herdr-core comes from OSC 7501, which pi (tested), opencode and Claude Code (binary
    evidence) send themselves.
  - Proposal: **drop item 3** (the callback). Harness packages stay herdr-agnostic, with no
    `meta.herdr`.
  - If the TUI is ever installed (stack/herdr-tui), its integrations merge safely: tested above,
    keeping stack/claude's and chorus's entries.
  - `records/cwsm3qeznf-harnesses.md` open question 4 can note that herdr-core needs nothing written into the
    harnesses.
- **Decision 3 (launch rule): needed, but only for `hc run`/templates/agents started by agents.**
  The app already starts agents through `$SHELL -lic`. For the CLI path, the general rule in
  stack/herdr is that agent commands go through the shell:
  - templates use `command: zsh -lic pi` (or a small `hc`-side helper, e.g. an `hcr` that runs
    `hc run "$@"` via `$SHELL -lic`);
  - or fnox gives the core the keys some other way. Exporting them from the login profile would
    put every key into every terminal, which goes against fnox's design.
  - Check kept-pane resume (OSC 7577) in the smoke test.

### Recommendation for building

1. Rename stack/herdr to stack/herdr-tui, as decided.
2. **stack/herdr:** `install.sh` runs the vendor script with `HC_VERSION` pinned (as stack/tailscale
   does on Linux), on both macOS and Linux. Unless (c) above is chosen: until it is tested, the
   vendor script is the documented path, and the app finds and supports it. Hand-written
   completions, an `hc` alias file, a README, and the removal described above.
3. **No integration callback.** Keep a bats test asserting stack/herdr doesn't touch
   `~/.claude/settings.json`.
4. **stack/herdr-app**, installing nothing: it prints the app's install line. If the person picks
   (b), it also manages `updates` in the app's `settings.json`.
5. **The launch rule**, for the CLI path only, kept small.
6. **The smoke test**, which must also check:
   - Claude Code's and opencode's state shows (OSC 7501);
   - a pi started from the app has its keys;
   - a kept pi pane resumed after `hc server stop`/`start` has its keys.

## Build, 2026-12-12

The decisions are the plan's "After the facts". Stack commits:
- `a5d0be4`: the rename.
- `6ee5a83`: herdr and herdr-app.

Nothing was installed on the machine. The tests ran against stubs in temp HOMEs.

1. **stack/herdr-tui 0.2.0** is today's stack/herdr, renamed (`git mv`):
   - `brew: [herdr]`, its `config.toml`, the `hr*` aliases (now in `20-tools/herdr-tui.sh`);
   - a README naming it the TUI and pointing to `records/o4o7nbggje-herdr-tui.md`;
   - **stack/firstmate 0.1.5 now depends on `herdr-tui`**: it drives the TUI's sessions and
     workspaces, not herdr-core.

   The other references in the docs are history and stay: BACKLOG's version tables, `notes/`,
   firstmate-foundation/01, shell-frameworks/02's log.
2. **stack/herdr 0.2.0** is herdr-core.
   - **Install.** `install.sh` `post_install` runs the vendor installer, downloaded to a temp file
     first so a failed download is said rather than piped into `sh`. It passes
     `HC_VERSION=$HERDR_CORE_MIN` (0.1.23) and `HC_INSTALL_DIR=~/.local/bin`.
     - It runs only if no installed core says `hc x.y.z` at or above the pin. It looks at
       `~/.local/bin/herdr-core` first, then `herdr-core`/`hc` on PATH, and ignores an `hc` that
       isn't herdr's.
     - So it never downgrades. A failure is a `ppm_fail`.
     - `system: {linux: [curl, tar]}`; no service.
   - **Removal.**
     - `pre_remove`: if a core or holder of this user is running (`pgrep -u <uid> -f
       '(^|/)(hc|herdr-core) (serve|hold)'`), it stops it only with `-y` or a "y" at the
       question. Without a terminal and without `-y`, it refuses, which aborts the removal
       (`-f` goes past).
     - `post_remove`: deletes `~/.local/bin/herdr-core`, `~/.local/bin/hc` (only if it is the
       installer's link to herdr-core) and `~/.local/share/herdr-core`. If a core still runs, it
       leaves them and says how to finish.
     - State and config are kept.
     - A reinstall (`keep_tracker`) leaves everything alone.
   - **`20-tools/herdr.sh`.**
     - `hca [hc run options] [--] <agent> [args...]` runs `hc run <opts> -- "${HCA_SHELL:-$SHELL}"
       -lic '<agent> <args>'`, each argument single-quoted (`'` becomes `'\''`). Options that take
       a value (`--name --cwd --on --label --parent --timeout`) carry it.
     - The hc completion is small and hand-written: hc has no completion command, so
       `anfs_complete` doesn't fit. It is in bash (`complete -F`) and zsh (`compdef`, queued
       until compinit by stack/zsh): the commands, then `machine`/`server`/`file`'s subcommands,
       then files. There are no terminal names, because listing them would start a core.
       `hca` completes as a command.
   - **README:** what runs where, macOS and Linux, the launch rule (a table, plus
     `command: zsh -lic <agent>` for templates), security, Linux hosts later
     (`hc machine add`), removal.
3. **stack/herdr-app 0.1.0** (`platforms: [macos]`, `depends: [herdr]`) installs nothing.
   - `post_install` prints where to get the app (herdr.dev/download, or the curl line): it goes
     in `~/Applications/Herdr.app`, Apple silicon only, and reuses stack/herdr's core.
   - It sets `"updates": "notify"` in `$HERDR_APP_HOME` or `$XDG_CONFIG_HOME/herdr-app/settings.json`,
     the path the app uses:
     - the file is created with only that key if missing;
     - otherwise only that key is set, through yq (a core ppm component), written atomically,
       with every other key and the key order kept;
     - the key is set only when missing or `auto` (the app writes `auto` as no key); a person's
       `off`/`notify` is kept;
     - a file that isn't a JSON object is left untouched and is a `ppm_fail`.
   - `post_remove` takes the key out only if it still says `notify`.
4. **The stack's `docs/ai.md`** has a short herdr section.

**Tests.** Only these suites ran:
- `timeout 300 bats packages/herdr/tests </dev/null`: **24/24 ok**.
  - `install.bats`: the pin and the skip, the version compare (0.1.100 > 0.1.23), a foreign `hc`,
    download and installer failures, removal with the core stopped, running without `-y`, with
    `-y`, and past `-f`; a foreign `hc` kept, reinstall, the `pgrep` pattern.
  - `shell.bats`: parses in `/bin/bash` 3.2, bash 5 and zsh; `hca`'s argv in bash and zsh;
    quoting round-trips through `sh -c` (`'`, spaces, `$`, backticks, empty, backslashes);
    options and `--`, `HCA_SHELL`, usage errors; completion registration and lists in both
    shells.
- `timeout 300 bats packages/herdr-app/tests </dev/null`: **8/8 ok**. They cover create, merge
  keeping keys and order, auto/off/notify, a file that isn't JSON or isn't an object, the
  `HERDR_APP_HOME`/`XDG_CONFIG_HOME` paths, removal, and that nothing is installed.
- herdr-tui has no tests.

Also checked live, in the temp core from the facts: `hc run -- /bin/zsh -lic '<line>'` takes
`--`, runs the interactive rc (the `probefn` function) and gets quoted arguments back unchanged.

**Deviations from the coordinator's brief.**
- "yq/jq-free" was read as "with yq, safely": yq is always there (a core ppm component), and
  the app reads `settings.json` as strict JSON (serde_json), so a real JSON edit is safer than
  text edits.
- Not in the brief, added: herdr-app's removal takes its key back out, so install and removal
  match; firstmate's dependency moved to herdr-tui.
- The interactive question in `pre_remove` (the tty branch) has no test (bats has no
  terminal); the `-y` and no-terminal branches do.

**Open.**
- Whether a pi pane that the core resumes after a stop or reboot has its keys (Verification 6).
- Whether Claude Code and opencode show their state (Verification 5).
- Linux hosts, and herdr-app on Linux: later, with the phone.

## The person's smoke test (2026-12-12)

- The app: a sidebar of Spaces, "Search or run" (⇧⌘P), tabs (`+`), an **Agents** panel ("Agents show
  up here once they report their status"), the machine selector ("This computer"). No separate
  agent menu seen yet; ⇧⌘P to check.
- **pi with the Anthropic model, typed in the app's zsh pane: works (keys from the fnox wrapper) and
  shows in the Agents panel with no integration installed** (OSC 7501, as fact 4 said).
- Seen: powerlevel10k's two-line prompt redrawn on every pane resize (the app's terminal reflows);
  cosmetic. Relevant to `records/4f5q1rp3x1-prompts.md`.
- pi with NVIDIA, opencode and Claude Code in app tabs: work, and show in Agents.
- `hca --bg --name p1 pi` (bash): started (t3), answered with keys. `hc run --bg --name p2 pi`: no
  keys, as expected.
- `hc server stop`/`start`: the app's panes came back as `zsh` (the pane's program), the agent gone;
  `hc run`/`hca` terminals without `--keep` ended. `hca --keep --bg --name p3 pi`: came back as a
  shell, pi gone (no resume of the agent). Either way the shell is the person's, so `pi -c`
  continues with keys. No keys problem; documented in stack/herdr's README.
- ⇧⌘P (a palette that may start agents): not checked.

**Verified 2026-12-12** (the person): herdr-core and the app on the laptop with all three harnesses.
