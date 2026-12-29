---
type: item
id: anfs-z4jh4
title: "bosun: the Ruby harness spike as a harness package, tested e2e as a space's coordinator"
kind: plan
state: draft
name: lilac
created_at: "2026-12-24T17:08:35+08:00"
generated: {by: claude-code, at: "2026-12-24T17:08:34+08:00"}
---

# bosun: the Ruby harness spike as a harness package, tested e2e as a space's coordinator

The person (2026-12-25): package the Ruby harness spike (`~/.local/share/anfs/spaces/cnfs/partitia/spikes/harness/diy`, its own repo, no remote, about 1,300 lines on the official `anthropic` gem: the loop, tools, guardrails, compaction, phases, skills, sessions; written 2026-12-11) and test it as a space's coordinator, overriding the host's coordinator harness. Ruby is on every host for the ui, so it is a candidate for the default coordinator harness if it can be built out. The API key is the person's, later; mocks until then.

**Decided:** (the person, 2026-12-25) yes to all: (1) the package is `anfs/bosun`, the command `bosun`; (2) it lives in extensions as a harness package (`meta.harness`, as claude, opencode and pi), the code copied from the spike without its credentials, history, `tmp/` and `.ruby-lsp/`, the spike left as it is; (3) its tests are Minitest, replacing the RSpec specs; (4) a fake Anthropic API (a local HTTP server with scripted replies, reached by `ANTHROPIC_BASE_URL`) for the e2e tests and as a regression suite; (5) e2e in temp-HOME spaces now; a real space (marketing) takes it as coordinator once the person has set the key, on the person's go; (6) whether it becomes the default coordinator harness waits for the e2e and a period on a real space, then an eval against Claude Code.

## Log

### 2026-12-24

- Built (claude-code), one commit each, on main:
  - kernel: agm and wsm choose a space's coordinator harness by the cascade. The space's
    `agm.coordinator.harness` (any harness's name, or none), else its parent's up to its root
    space, else the machine's: AGM_COORDINATOR_HARNESS, else the installed harness that meets the
    `coordinate` contract (`meta.harness.contracts`) at the highest `meta.harness.priority` (a
    tie: none). `agm harness show` lists contracts and priority; `agm session show <space>` says
    the harness and where it comes from; `agm __coordinator_harness` is wsm install's plumbing.
    agm's schema names no harness (the `.layering-allow` entry is paid).
  - extensions: `anfs/bosun` 0.1.0, and `anfs/claude` 0.7.0 (contracts [coordinate], priority
    20; bosun's is 10, so claude stays the default, as (6) says).
- bosun, from the spike's working tree: settings in bosun.env, the key from the environment
  only; state in XDG; skills from the shared folders. At its start it loads `wsm run` and
  `agm hook run start` into its system prompt, and every file edit asks `before-edit` first.
  Headless (no terminal on stdin, or `--headless`) it never prompts: stdin is its input, and at
  a space's root whose harness is bosun it takes the coordinator, listens with `agm __listen`,
  and releases at its end. A question goes through one method, the `ask` tool (an
  `agm message send` note now; anfs-1yo3j's kinds go behind it).
- Tests:
  - Minitest: 258 tests (the specs converted, the spike's git hint dropped), 0 failures;
    RuboCop: no offenses.
  - The fake Messages API (WEBrick, SSE as the docs give it), with the real anthropic gem 2.25
    against it.
  - `packages/bosun/tests`: 9 of 9, run with BOSUN_TEST_BUNDLE, a scratch bundle built from
    rubygems.org; no host install.
  - The e2e (`coordinator.bats`) runs in a temp HOME on core's real agm and wsm, with a session
    host that runs real processes. The space takes bosun from its parent. `agm session new bosun`
    starts it, and `agm session ls` shows HARNESS bosun, COORDINATOR yes. A note wakes it, and the
    scripted replies make it read a file, run a command, and answer with `agm message send`
    (from `bosun:<8>`). The guard refuses its edit on the default branch. Release by claim and
    stop both work.
  - Nothing reached api.anthropic.com, podman, brew, ssh, launchctl, herdr or curl: a fake stands
    in for each and is checked.
  - Kernel: agm, coordinator, listen and the wsm suites (137 + 103 runs) pass; ownership,
    layering and calls are clean; `anfs tool validate agm`'s grammar row fails on main too.
  - claude's agm, guard and hook: 31 of 31.
- Left as they were:
  - wsm, with no agm installed, still records `claude` (WSM_CO_FALLBACK, under anfs-6g8un).
  - `agm session new` with no harness named still defaults to claude.
- **Needs the person:**
  - (1) Set the key (fnox: ANTHROPIC_API_KEY for `bosun`, or `ant auth login`). Then, on your
    go, choose bosun for marketing (`agm: {coordinator: {harness: bosun}}`, `wsm install`,
    `agm session new bosun --dir <marketing's root>`). Way back: take the line out and install
    again. Rec: yes, after the key.
  - (2) Headless, bosun runs every tool without asking. File edits still pass agm's guard; bash
    is not inspected, as Claude Code's adapter does not inspect it either. Rec: keep this for the
    trial, and give runs their tool rules (`agm.coordinator.tools`) later.
  - (3) Drop WSM_CO_FALLBACK and `session new`'s claude default: a machine with no agm records
    none, and session new takes the space's coordinator harness. Rec: yes, under anfs-6g8un.
  - (4) Nothing ran on Debian yet. The lock covers x86_64 and aarch64 Linux. Rec: run
    `packages/bosun/tests` on the next Debian host.
