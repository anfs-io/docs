---
type: item
id: anfs-s6ld2
title: "Bash 3.2 on macOS: the floor's re-exec keeps PATH, so hooks and children run /bin/bash"
kind: plan
state: done
unit_id: cross-platform
blocked_by_ids: [anfs-384f5]
name: shebang
created_at: "2026-12-28T06:41:08+08:00"
closed_at: "2026-12-28T10:39:06+08:00"
generated: {by: claude-code, at: "2026-12-28T06:40:05+08:00"}
---

# Bash 3.2 on macOS: the floor's re-exec keeps PATH, so hooks and children run /bin/bash

The person (2026-12-28): agents keep rewriting scripts for macOS's `/bin/bash` 3.2 although
Homebrew's bash is installed; settle it once. Investigated read-only on the person's Mac (macOS
27.2, Homebrew bash 5.3.20, `/bin/bash` 3.2.57); nothing on the host was changed.

## The finding in one line

The shebang is not the cause: every host script is `#!/usr/bin/env bash`. PATH is. `lib/anfs/bash.sh`
re-execs a tool under bash 5 when it starts on 3.2, but it leaves PATH as it was, so everything
that tool starts (a container's `bind` or `upgrade` hook, an edge, a git hook's piece, `bash -c`)
looks `bash` up again and finds `/bin/bash` 3.2. Agents then see 3.2 failures in hooks and tests,
and write the hook for 3.2 instead of fixing PATH.

## Spec

### Cause 1 (the main one): the floor's re-exec does not reach children

`anfs_bash_require` (kernel `distro/lib/anfs/bash.sh`) does
`ANFS_BASH_REEXEC="$newer" exec "$newer" "$script" "$@"` and nothing else: PATH keeps `/bin`
ahead of Homebrew. pcm runs a resource's hooks through `hook_run` → `service_run` → varlock →
the hook's own `#!/usr/bin/env bash` (`packages/pcm/home/.local/lib/pcm/deps.sh`); edges through
`fnox exec`; the git hook runner its pieces by path. Each finds 3.2.

Reproduction (any file sourcing the real `bash.sh`, run with launchd's default PATH):

```bash
L=~/.local/share/anfs/sources/anfs/kernel/distro/lib/anfs
printf '#!/usr/bin/env bash\necho "$BASH_VERSION $BASH"\n' > probe; chmod +x probe
printf '#!/usr/bin/env bash\nsource %s/bash.sh\necho "tool: $BASH_VERSION"\n./probe\nbash ./probe\n' "$L" > tool; chmod +x tool
env PATH=/usr/bin:/bin:/usr/sbin:/sbin ./tool
# tool: 5.3.20(1)-release
# 3.2.57(1)-release /bin/bash      <- the child, through env bash
# 3.2.57(1)-release /bin/bash      <- the child, through `bash x`
```

### Cause 2: launchers that put /bin before Homebrew

Interactive and login shells are fine: anfs's `.bashrc` and `.base.zsh` put Homebrew back in front
after macOS's `path_helper`. These start anfs code with a system-first PATH (each checked
2026-12-28):

| Launcher | PATH it gives | Reproduction |
|---|---|---|
| Claude Desktop (the app, its MCP and extension helpers) | `/usr/bin:/bin:/usr/sbin:/sbin`, the helpers then `/usr/local/bin:/opt/homebrew/bin:~/.local/bin` after them | `ps eww -o command= -p <helper pid> \| grep -o ' PATH=[^ ]*'`; the space's `.mcp.json` starts `bash -c` from there |
| A GUI app (an editor's git, a git client): launchd's default | `/usr/bin:/bin:/usr/sbin:/sbin` | a repo with a `#!/usr/bin/env bash` pre-commit, then `env -i HOME=… PATH=/usr/bin:/bin:/usr/sbin:/sbin git commit --allow-empty -m x` prints `hook: 3.2.57` |
| ssh's remote command (`ssh mac cmd`: `zsh -c` with sshd's PATH) | `/usr/bin:/bin:/usr/sbin:/sbin`; `~/.zshenv` only sets ZDOTDIR and there is no `$ZDOTDIR/.zshenv`, so not even `~/.local/bin` | `env -i HOME=$HOME PATH=/usr/bin:/bin:/usr/sbin:/sbin /bin/zsh -c ./probe` → 3.2, and no `pcm` on PATH |
| `env -i` (core's `tool.sh` `_tc_run`, tests) | `/usr/bin:/bin` | `env -i ./probe` → 3.2 |
| `path_helper` in a login shell with no anfs rc (`sh -l`, `/etc/profile` alone) | `/etc/paths` first; `/etc/paths.d/homebrew` puts `/opt/homebrew/bin` last | `PATH=$(eval "$(/usr/libexec/path_helper -s)"; echo $PATH) ./probe` → 3.2 |

Checked and not a cause: login and interactive zsh and bash with anfs's rc (`env -i HOME=$HOME
/bin/zsh -lc ./probe` → 5.3), nested `bash -l` and `zsh -l`, tmux, Claude Code started in a
terminal (its hooks and Bash tool inherit the terminal's PATH), the `io.anfs.*` launchd plists
(Homebrew before `/usr/bin`; core's `service-path.bats`), anfsd's runs (they keep the plist's
PATH), mise (no bash shim). `sudo` was not tried (no sudo in this job).

### Cause 3: tests that run on a system PATH

77 bats files set `PATH=…:/usr/bin:/bin` with no Homebrew. Under them a hook or fixture with `env
bash`, or a fake written `#!/bin/bash` (10 bats files write such fakes), runs 3.2. Some tests now
assert 3.2 on purpose outside the bootstrap set: extensions' `containers/postgres/tests/upgrade.bats`
(`use_bash 3`, "the hooks run under whatever bash is first on PATH") and
`containers/authentik/tests/bind.bats` ("under macOS's bash 3.2").

### Cause 4: the written rule invites it

Kernel AGENTS.md ("The bash floor is 5.2") lists the entry points that source `bash.sh` (the tools,
pcm's edges, pmm's step runners, the git hook runner) and says a library a tool sources
needs none. A resource's hooks are in neither list, so they are written for "whatever bash the
host has first" (`containers/postgres/upgrade` line 38). agm's Claude Code hook
(`packages/claude/home/.local/lib/agm.d/claude/hook`) keeps to 3.2 to avoid sourcing a library.
The habit spreads: 301 uses of the 3.2 empty-array idiom `${a[@]+"${a[@]}"}` in 55 non-test
files (bash 4.4 and later do not need it), and 22 non-test files say they keep to 3.2, about half
of them the real bootstrap set.

### Where Homebrew's bash comes from

Declared, as anfs's rule wants: the tap's `anfs-core.rb` has `on_macos do depends_on "bash"`, and
kernel `install.sh` brews it before any tool runs. anfs/bash deliberately does not declare it (so
`ppm remove bash` cannot take the bash ppm runs on). `/opt/homebrew/bin` reaches PATH from
`/etc/paths.d/homebrew`, which `path_helper` puts after `/bin`, and from the rc's `brew shellenv`
and `ensure_path`, which put it first. Homebrew's `opt/bash/bin` holds only `bash` and `bashbug`.

### `#!/bin/bash`

40 files. All but the test fakes are VM images' steps and `test.sh` files that run in Linux
guests (bash 5 there), and `anfs/images/anfs-test-macos/test.sh`, which checks a vanilla Mac on
purpose. No host tool or hook uses it.

### Linux

Debian 13 and Fedora ship bash 5.2 or newer at `/bin/bash`: any lookup meets the floor, the
re-exec never runs. Nothing below changes Linux behaviour; option 1's PATH change runs only after
a re-exec or on macOS.

### When this is done

- When an anfs tool starts on macOS's 3.2 with a system-first PATH, every bash it starts (a
  hook through `env bash`, `bash x`, `bash -c`) shall run bash 5.2 or newer.
- When a process outside anfs (a harness, git, launchd, a person) starts an anfs bash script,
  that script shall run bash 5.2 or newer, or exit 69 saying how to get one.
- No file outside the named bootstrap set shall be written or tested for 3.2; the validates shall
  say so.
- Linux shall behave as before (its suites unchanged).

## Options

1. **`bash.sh` carries the floor to children.** On re-exec, export PATH with the floor bash's
   directory first; when already on 5.2+ but on macOS with `type -P bash` = `/bin/bash` (a bash 5
   started by path under a system PATH), the same. Prefer `$HOMEBREW_PREFIX/opt/bash/bin`
   (only bash and bashbug) over `/opt/homebrew/bin`, so no other tool is shadowed; the candidate
   list gains it first. A prototype (a copy in the job's scratch, four lines) passes the
   reproduction above: the child through `env bash` and through `bash x` both report 5.3 from
   `/opt/homebrew/opt/bash/bin/bash`; it still parses under `/bin/bash -n`. No fork on the 5.2
   path but one `type -P` on macOS.
2. **One rule for who sources `bash.sh`.** A script started by an anfs tool inherits the floor
   (option 1) and needs no guard: a resource's hooks are plain bash 5. A script started by
   anything else (a harness's hook, git's hook runner, a launchd job, a person) sources `bash.sh`
   first. agm's Claude Code hook loses its 3.2 exception: the re-exec costs about 20 ms (measured:
   34 ms against 12 ms a run) and only when the harness gave it a system PATH.
3. **A check in the validates** (one shared check in `lib/anfs/validate.sh`, run by `anfs tool
   validate`, `ppm validate package` and `pcm validate container`): `#!/bin/bash` in a file run on
   the host (a tool, a resource's hook, a test fake) fails, an image's guest step is allowed; a
   file that says it keeps to 3.2 and is not in `ANFS_BOOTSTRAP_LIBS`, `PPM_BOOTSTRAP_LIBS` or the
   named few fails.
4. **Tests.** Drop the 3.2 cases from postgres's `upgrade.bats` and authentik's `bind.bats`; a
   test's PATH that must be minimal starts with the floor bash's directory (core's test helper),
   never a bare `/usr/bin:/bin`, fixed as each file is touched (with option 1 a tool under test
   already passes the floor on).
5. **The standard, written.** Kernel AGENTS.md's "The bash floor" block: children inherit the
   floor; the two-way rule of option 2; the bootstrap set by name is the only 3.2 code; a test's
   PATH. The anfs-tool, pcm-containers and pmm-images skills say the same in a line each.
6. **ssh's remote commands** (outside the toolkit's own processes): anfs/zsh ships a
   `$ZDOTDIR/.zshenv` that puts Homebrew and `~/.local/bin` on PATH for `zsh -c`. It changes the
   person's live shell, so its merge waits for the person's go.
7. **Change the Mac's PATH itself** (`/etc/paths` order, or `launchctl config user path`):
   host-wide, needs sudo and a reboot, does not fix `env -i`; option 1 makes it unnecessary.
   Not recommended.

Rejected without a question: `#!/opt/homebrew/bin/bash` shebangs (breaks Linux and Intel Macs);
a `BASH_VERSINFO` guard in `cli.sh` (too late: a tool's own top level runs before it, and
`bash.sh` already is that guard, sourced first).

## Questions

Asked (answered below): beside this item (`dsm question list anfs-s6ld2`).

**Decided** (the person, 2026-12-28): Q1–6 yes; Q7 no (no host-wide PATH change); Q8 no: the existing
3.2-shaped code is converted in one sweep, with the rest of this item, after planet (anfs-384f5)
has moved the spaces and the session has restarted.

Q6's `$ZDOTDIR/.zshenv` is its own item, butter (anfs-3x0ts), which waits on the person's go.

- Q1: option 1, `bash.sh` exports the floor bash's directory (Homebrew's `opt/bash/bin`) first on
  PATH. Rec: yes.
- Q2: option 2's rule; agm's Claude Code hook sources `bash.sh`. Rec: yes.
- Q3: option 3's check in the three validates. Rec: yes.
- Q4: option 4, drop the two 3.2 test cases now; minimal test PATHs fixed as touched, no sweep.
  Rec: yes.
- Q5: option 5, the standard in kernel AGENTS.md and the three skills. Rec: yes.
- Q6: option 6, `$ZDOTDIR/.zshenv` for ssh's remote commands, its own item, your go before the
  merge. Rec: yes.
- Q7: option 7, change the Mac's PATH host-wide. Rec: no.
- Q8: the existing 3.2-shaped code outside the bootstrap set (postgres's `upgrade`, authentik's
  `bind`, the `${a[@]+…}` idiom): converted when next changed, as the floor's rule already says
  for parallel arrays. Rec: yes.

## Log

### 2026-12-28

- state: draft → done (claude-code)
- Built and merged (2026-12-28): kernel fbda0efe 28453f4e 80b5fa20 328396b9 3472a280, extensions d794ed3 c1a8f9b dba6df9 2aeafdc; ff-merged, not pushed. 48 /bin/bash shebangs and about 1,050 empty-array guards gone from 209 files; rpi-imager and ruby's postinstall on the floor. Left 3.2-safe on purpose: lib/anfs/bootstrap.list's set, the tools' preambles before bash.sh, .bashrc's environment half, claude-import's scripts sent over ssh, a macOS guest's image steps. Q6 filed as butter (anfs-3x0ts).
- Order (the person, 2026-12-28, later): built now, after planet landed and before fleet's prep items; replaces the earlier 'just before fleet' note.
- Order (the person, 2026-12-28): after planet and the remaining fleet prep items, just before the fleet epic's first build item; placed when the fleet epic is laid out.
