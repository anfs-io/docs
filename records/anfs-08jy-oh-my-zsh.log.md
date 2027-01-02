---
plan: shell-frameworks/01-oh-my-zsh
job: shell-frameworks
created_at: "2026-12-11T20:02:26+08:00"
summary: stack/zsh 0.2.0 is plain zsh that stands alone (completion, history in XDG state, options, keys, aliases, a prompt); stack/oh-my-zsh 0.1.0 holds oh-my-zsh, powerlevel10k and the instant prompt at pinned commits
---

# Log: records/anfs-08jy-oh-my-zsh.md

Worked in the job's worktrees `~/work/shell-frameworks/{stack,docs}`, branch `shell-frameworks`.
Nothing was installed, pushed or merged. The live checkouts under `~/.local/share/anfs/sources/`
are still on main and were not changed. Core was read there, never edited. The real dotfiles and
state were not touched. Two real things were read: this Mac's OMZ revisions, to pin them, and the
size and location of its history file. One real file was copied into a temp HOME: p10k's
`gitstatusd` binary. Every run used a temp `HOME`, with every `XDG_*` and `ZDOTDIR` inside it and
`env -i`. oh-my-zsh, powerlevel10k and zsh-history-substring-search were cloned into
`$TMPDIR/omz-read.FIBt` for reading and for the by-hand timings. No install script of theirs was
run.

## 1. What plain zsh took over from oh-my-zsh

I read oh-my-zsh's `oh-my-zsh.sh` and `lib/*.zsh` at the pinned commit and grepped every shipped
`~/.config/{sh,zsh}` snippet in core, stack, anfs-dev, rjayroach and cnfs. The shipped files call
oh-my-zsh in only these places:

- stack/zsh's `lsar`, which calls OMZ's `lsa`;
- `$PPM_FPATH` = `$ZSH_CUSTOM/completions`, on fpath only because OMZ puts it there;
- stack/rails's `rails.zsh`, which unaliases OMZ's rails plugin's `rp`/`rs`. That is guarded and
  still correct.

Core's `anfs.zsh` autoloads `add-zsh-hook` itself. Core's `ppm.zsh`, `anfs.zsh` and stack/solana
use `$PPM_FPATH` by name and hard-code no path, so no core reader breaks.

What the daily shell depended on, now stack/zsh's own:

| Area | Now in stack/zsh | Was |
| --- | --- | --- |
| compinit | once per shell, dump `$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION`, `-i`; `bashcompinit`; `zsh/complist` | OMZ's compinit, dump in `$ZSH/cache` |
| completion styles | menu select; case-insensitive then partial-word `matcher-list`; `special-dirs`; `list-colors`; kill/processes styles; cd `tag-order`; `use-cache` (in XDG cache); menuselect `^o`; `auto_menu`, `complete_in_word`, `always_to_end`, no `menu_complete`, no `flow_control` | OMZ `lib/completion.zsh` (same values) |
| completions directory | `PPM_FPATH=$XDG_DATA_HOME/zsh/completions`, on fpath from `00-env/zsh.zsh` | `$XDG_DATA_HOME/omz/custom/completions` |
| history | `HISTFILE=$XDG_STATE_HOME/zsh/history`, set outright; `HISTSIZE=50000`, `SAVEHIST=10000`; `extended_history`, `hist_expire_dups_first`, `hist_ignore_dups`, `hist_ignore_space`, `hist_verify`, `share_history` | macOS `/etc/zshrc` sets `HISTFILE=${ZDOTDIR:-$HOME}/.zsh_history` (2000/1000), and OMZ, which only sets a HISTFILE when none is set, kept it and raised the sizes |
| options | `auto_cd`, `auto_pushd`, `pushd_ignore_dups`, `pushd_minus`, `interactive_comments`, `multios`, `long_list_jobs`, `WORDCHARS=''`; `bracketed-paste-magic` + `url-quote-magic`; `add-zsh-hook` and `is-at-least` autoloaded | OMZ `lib/{directories,misc,completion}.zsh` |
| keys (30-ui, after `bindkey -v`) | Up/Down prefix history search; Home, End, Delete, Shift-Tab, Backspace, Ctrl-arrows; `^R`; `^X^E` and vicmd `v` edit-command-line. Bound in emacs, viins and vicmd, both in the terminal's default sequence and in terminfo's | OMZ `lib/key-bindings.zsh` |
| aliases (30-ui) | `lsa` (for `lsar`), `l`, `la`, `ll`; `ls` in colour (`LSCOLORS` and `ls -G` on macOS, `--color` and `dircolors` on Linux); `grep --color --exclude-dir`; `...`, `....`, `.....`, `-`, `md`, `rd` | OMZ `lib/{directories,theme-and-appearance,grep}.zsh` |
| pager | `PAGER=less` and `LESS=-R`, only when unset | OMZ `env_default` |
| prompt | plain: `user@host` when over ssh, the directory, the git branch (`vcs_info`), the last status when it failed. Only when no package owns the prompt | p10k |

Not taken over, because nothing we ship calls it and it is OMZ's own convenience:

- the terminal title (`termsupport`): Ghostty's shell integration sets titles;
- `colors`/`$fg`; the `diff --color` wrapper; the `omz_history` alias;
- the `1`…`9` and `d` directory-stack aliases, `......`, `_` (sudo), `afind`;
- `take`, `clipcopy`, `open_command`, the `git_*` prompt functions, the async git prompt;
- `zle-line-init` smkx. Both sequence forms are bound instead.

The plugins' aliases (`gst` and the rest) stay with oh-my-zsh.

## What was built

**stack/zsh 0.2.0** (a minor bump: oh-my-zsh leaves it):

- `.zshrc` keeps only the base:
  - the early hook: it sources `$ZDOTDIR/instant-prompt.zsh` first when a package ships that file,
    and it names no framework;
  - XDG, `ensure_path`, Homebrew, the band loop;
  - after the loop, `_zsh_compinit`.
- `00-env/zsh.zsh` sets `PPM_FPATH`, puts it on fpath and makes the directory. It also sets the
  pager defaults.
- `10-lib/completion.zsh` holds the styles, a `compdef` that queues its calls until compinit has
  run, and `_zsh_compinit`:
  - it runs compinit unless something already has (`$+_comps`); `-f` forces it;
  - then it replays the queue.
- `10-lib/history.zsh` sets the history. The first start copies the old file, as described
  under "By hand, for the person" below.
- `10-lib/options.zsh` sets the options.
- `10-lib/aliases.zsh`: `PPM_FPATH` moved out of it, and `zsrc` calls `_zsh_compinit -f`.
- `30-ui/zsh.zsh` holds the keys and the aliases. `30-ui/prompt.zsh` holds the plain prompt.
- `install.sh` no longer clones anything. It only sets the login shell.
- `package.yml` has the new description. The Fedora `hostname` entry went to oh-my-zsh.
- `tests/zsh.bats` (12 tests) and `tests/helper.bash`, which oh-my-zsh's tests share.

**stack/oh-my-zsh 0.1.0** (new; `depends: [zsh]`):

- `pins` lists `<dir> <url> <commit>` for oh-my-zsh, powerlevel10k and
  zsh-history-substring-search.
- `install.sh` `post_install` clones each checkout into `$XDG_DATA_HOME/omz`, or uses the one
  already there, and checks the pin out detached:
  - it fetches only when the commit is missing;
  - it leaves alone a checkout already at its pin and detached;
  - something in the way that is not a git checkout is a `ppm_fail`, and nothing is overwritten;
  - it then removes `custom/completions` (deviation 6).
- `post_remove` removes `$XDG_DATA_HOME/omz`, `$XDG_CACHE_HOME/oh-my-zsh` and
  `$XDG_CACHE_HOME/p10k-*`, each `:?`-guarded.
- `10-lib/oh-my-zsh.zsh` loads oh-my-zsh:
  - it sets `ZSH`, the theme and today's plugin list unchanged, and turns the updater off
    (`zstyle ':omz:update' mode disabled`);
  - it moves `ZSH_CACHE_DIR` and `ZSH_COMPDUMP` to `$XDG_CACHE_HOME/oh-my-zsh`;
  - it sources `oh-my-zsh.sh` once per shell, so `zsrc` does not load it again;
  - it returns at once when the checkout is missing;
  - it sets `ZSH_PROMPT_OWNER=oh-my-zsh` when a theme is set.
- `30-ui/p10k.zsh` was moved here with `git mv`; its content is unchanged.
- `instant-prompt.zsh` holds p10k's instant-prompt block.
- A README, and `tests/oh-my-zsh.bats` (13 tests).

Also, stack's `docs/pde.md` now has a Zsh section rewritten and a new Oh My Zsh section.

Stack commit: `836bf32` on `shell-frameworks`.

## The decisions the plan left to me

**The compinit double load.** oh-my-zsh runs compinit itself, and plain zsh skips its own when it
sees one ran. It is not the other way round because oh-my-zsh puts its plugins' directories on
fpath immediately before its compinit. Telling OMZ not to run compinit would mean plain's compinit
ran without those directories, and the plugins' completions would be lost. To make "plain skips"
independent of the order of files in a band (ADR anfs-001: order within a band must not matter):

- `$PPM_FPATH` goes on fpath in `00-env`, so OMZ's compinit finds it wherever its snippet sorts.
- Plain's compinit runs once, from `.zshrc` after the loop. `_zsh_compinit` checks `$+_comps`
  (compinit's own array): when OMZ has run, plain only replays any queued `compdef`.

Tested with the stub and checked by hand with the real oh-my-zsh: one compinit, OMZ's, with its
dump in `$XDG_CACHE_HOME/oh-my-zsh`.

**The instant prompt: kept**, through the generic early hook in `.zshrc` (`instant-prompt.zsh`,
shipped by stack/oh-my-zsh). Times are in ms on this Mac (zsh 5.9, arm64), in a temp HOME with
only stack/zsh, plus stack/oh-my-zsh where named, linked. `HOMEBREW_PREFIX` was set, so `brew
shellenv` did not run (a nested shell's case), and the cwd was not a git repository.

`zsh -i -c exit`, ×10 after two warm-up runs, with no terminal, so the instant prompt is inactive:

| Setup | Runs | Typical |
| --- | --- | --- |
| plain stack/zsh 0.2.0 | 45–52 | 47 |
| oh-my-zsh + p10k, instant-prompt hook present | 91–102 | 95 |
| oh-my-zsh + p10k, no instant-prompt file | 92–102 (a first, colder series: 109–120) | 95 |
| before: stack main's zsh 0.1.11 (OMZ sourced in `.zshrc`) | 91–96 | 94 |

In a pseudo-terminal (zsh's `zpty`), ×10: time to the first prompt on screen / time until a
command typed at once has run:

| Setup | First prompt | Ready |
| --- | --- | --- |
| plain | 60–74 | 61–76 |
| oh-my-zsh + p10k, instant prompt, cache warm | 27–35 (typ. 29) | 166–202 (typ. 170) |
| oh-my-zsh + p10k, no instant prompt | 130–143 (typ. 135) | 135–148 (typ. 140) |
| before (stack main) | 27–35 | 166–177 |

With the instant prompt, the prompt appears about 105 ms sooner, 29 ms against 135 ms. That is
what the person sees, and it is as before the move. It costs about 30 ms until the shell is
ready, which today's setup pays too. In plain zsh the hook is one `[[ -r ]]` test, too small to
measure. Running once without the instant prompt makes p10k drop its cache, so the next start
needs a warm-up. That is p10k's behaviour; the numbers above are warm.

Without a terminal, the two oh-my-zsh setups cost the same (about 95 ms). The plugins and p10k
roughly double plain zsh's startup.

## Deviations from the plan, and why

1. **compinit runs after the band loop, not in 10-lib before 20-tools.** A `compdef` called
   before it is queued, and `_zsh_compinit` replays it. This makes the double-load rule
   independent of the order of files in a band. It also means a completion that `zcomp` writes in
   20-tools completes in that same shell: before, it needed the next shell. With oh-my-zsh,
   compinit still runs in 10-lib (OMZ's own), so that gain is plain-only (open question 4).
2. **`PPM_FPATH` is set and put on fpath in `00-env/zsh.zsh`**, not in 10-lib, so whoever runs
   compinit finds it.
3. **The plugin list has 15 entries, not 14.** It is today's list unchanged. The plan miscounted.
4. **"Only when nothing else set one" is a variable, `ZSH_PROMPT_OWNER`.** A framework sets it
   before 30-ui. p10k sets `PROMPT='%m%# '` (zsh's default) at load and builds the real prompt in
   precmd, so "has PROMPT changed" cannot tell on Linux. stack/zsh's prompt sets the variable to
   `zsh` itself, so `zsrc` does not load it twice.
5. **Keys and the ls/directory aliases are in `30-ui/zsh.zsh`**, as the ADR's bands put keys and
   interactive aliases. Completion, history and options are in 10-lib, as planned.
6. **`post_install` removes OMZ's `custom/completions`.** The plan let the old directory go with
   OMZ. But oh-my-zsh puts `$ZSH_CUSTOM/completions` on fpath ahead of the new `$PPM_FPATH`, so
   the old, stale `_anfs`, `_ppm` and the rest (26 files on this Mac) would have won over the ones
   `zcomp` regenerates. They are generated files, and OMZ's git ignores `custom/`.
7. **OMZ's caches moved** from `$ZSH/cache` to `$XDG_CACHE_HOME/oh-my-zsh`, and so did its dump;
   `post_remove` removes them. The kubectl and helm plugins regenerate their cached completions
   once.
8. **The pins are this Mac's current commits**, not upstream's heads, so the move neither clones
   nor changes anything here:
   - oh-my-zsh `ee24ce51` (2026-12-09);
   - powerlevel10k `efc9ddd9` (2026-01-07);
   - zsh-history-substring-search `14c8d2e0` (2026-01-15).

   All three are on upstream master; I checked in the temp clones. `post_install` detaches the
   existing checkout, which is on `master` and clean, at the same commit.
9. **The history copy happens in the snippet, at the first start, not in `install.sh`.** It works
   however stack/zsh 0.2.0 arrives (an upgrade runs no remove hook), and it is a copy, never a
   move.
10. **The `every shipped snippet` test also links core's packages from the live checkout** (read
    only; `ANFS_TEST_CORE` overrides). Stack's snippets call `anfs_on`, which is core/anfs's.
    core/podman is left out because its `podman.zsh` runs `podman machine start` with no guard on
    podman (open question 2).
11. stack/zsh's Fedora entry went: `linux: [zsh]` covers it, and `hostname` (for p10k) is now
    stack/oh-my-zsh's.

## Tests

`cd ~/work/shell-frameworks/stack && timeout 300 bats packages/zsh/tests packages/oh-my-zsh/tests </dev/null`:
**25/25 ok, 17.6 s.**

- **stack/zsh (12 tests):**
  - plain zsh starts with nothing on stderr, and compinit runs once with its dump in XDG cache;
  - the completions directory is on fpath;
  - `zcomp` from a 20-tools snippet writes `_mycmd`, completed in the same shell; a queued
    `compdef` is replayed;
  - `zsrc` reloads with no error and runs compinit a second time;
  - history: the state file is used; the old `$ZDOTDIR/.zsh_history` is copied, left as it was,
    and not written to; a command typed in an interactive shell lands in the state file;
  - `lsar` works with no framework;
  - options and keys, including that `bindkey -v` still holds;
  - the prompt, including the branch in a git repo, and a `%` in a branch name is escaped;
  - no framework name appears in stack/zsh's code;
  - every snippet of stack, with core's, loads with no error, tools absent.
- **stack/oh-my-zsh (13 tests)**, against a stub `oh-my-zsh.sh`:
  - it is sourced once, with the theme, the plugins, the updater off and `PPM_FPATH` already on
    fpath;
  - compinit runs once (OMZ's) and the stub plugin's completion is registered;
  - `zsrc` does not source it again;
  - the plain prompt is not set;
  - removed (checkout gone, snippet linked), and removed (package unlinked as well): the plain
    shell;
  - `instant-prompt.zsh` sources the cache only when there is one.

  `install.sh`, against local bare repos:
  - pins checked out detached, and a second run does nothing;
  - the old completions directory is removed;
  - a moved pin is fetched and checked out, and the others stay;
  - a non-git directory in the way gets `ppm_fail` and is kept;
  - `post_remove` removes the checkout and caches only;
  - the real `pins` file has three https lines with full ids.

By hand, with the real oh-my-zsh, p10k and history-substring-search at the pins:

- The real `install.sh` ran against local `file://` clones: three checkouts at the pins.
- With stack/zsh and stack/oh-my-zsh linked: no stderr, one compinit (OMZ's), and p10k's precmd
  hooks without `_zsh_prompt_precmd`. `ZSH_PROMPT_OWNER=oh-my-zsh`, and `gst` is defined.
- With every stack and core snippet linked as well, minus podman, tools absent: clean.
  `rails.zsh` unaliased `rp`/`rs`.
- The timings above.

## Not run

- No `ppm install` or `ppm remove`: the hooks were run by sourcing `install.sh` with `ppm_fail`
  and `debug` stubbed. Not verified: whether ppm moves the `30-ui/p10k.zsh` link from stack/zsh to
  stack/oh-my-zsh cleanly. It should: stack/zsh is a dependency, so it is installed first, and
  `meta_cleanup_stale` drops the link that is no longer shipped.
- No real terminal (Ghostty). Prompts and timings were taken through `zpty`. The instant prompt
  on screen, and the key bindings as typed, were not seen; `bindkey` output was checked instead.
- Linux not run: the `ls --color`/`dircolors` branch, Fedora's `hostname`.
- The snippets were not loaded with their tools present (mise, fzf, fnox, op, podman and so on):
  the tests keep Homebrew off PATH so no snippet runs a real tool.
- The cloning from GitHub in `post_install` (network) was not run. `file://` clones of the real
  repos were used instead.
- No other package's suite was run, and not cim's.
- Side effect, temp only: my first by-hand run let `.zshrc` run `brew shellenv` in a temp HOME,
  and Homebrew downloaded its API data into that temp HOME (network). Later runs set
  `HOMEBREW_PREFIX`.

## By hand, for the person

1. After the merge, run `ppm install stack/oh-my-zsh`. It installs stack/zsh 0.2.0 first.
   - `post_install` finds `~/.local/share/omz` already at the pins (no clone, no fetch) and
     detaches its `master` at the same commit.
   - It removes `~/.local/share/omz/custom/completions`.
   - If ppm reports a conflict on `~/.config/zsh/30-ui/p10k.zsh`, run `ppm install stack/zsh`
     first and then `ppm install stack/oh-my-zsh`.

   Until stack/oh-my-zsh is installed, a new shell is plain.
2. Open a new terminal. It should look as before (p10k, the plugins' aliases).
   - Its first start regenerates the completions into `~/.local/share/zsh/completions`, so it is
     a little slower once.
   - The first start after the instant-prompt cache is rebuilt shows the prompt late once.
3. **Your history file.** Today it is `~/.config/zsh/.zsh_history` (372 KB, written today).
   - Why it is there: macOS's `/etc/zshrc` sets `HISTFILE=$ZDOTDIR/.zsh_history`, and oh-my-zsh
     kept it.
   - The first new shell copies it to `~/.local/state/zsh/history` and uses that file from then
     on. The old file is left where it is, unchanged.
   - Shells already open keep appending to the old file until they close, and those lines are not
     in the new file. To lose nothing, close the other terminals before step 1.
   - `~/.zsh_history` (18 KB, December 2025) is older, is not used, and is left alone.
4. The plan's check: `ppm remove stack/oh-my-zsh`, then a new terminal should be plain.
   - It should have the plain prompt.
   - `anfs`, `chorus` and `ppm` should complete.
   - History should be kept.

   Then `ppm install stack/oh-my-zsh` again.
5. Leftovers you may delete, and nothing reads:
   - `~/.config/zsh/.zcompdump*`, written by the old `zsrc` and `ppm`'s reload;
   - `~/.local/share/omz/cache` (OMZ's old cache dir).

## chorus friction

- No edit was blocked. Every change was in the job's worktrees on `shell-frameworks`, and `chorus
  brief` said so plainly.
- **The guard sees only Edit and Write.** Most files in this job were written through Bash
  (heredocs, small scripts, `git mv`). chorus checked none of those. Had I been in a live checkout
  on main, nothing would have stopped them. The guard covers the tool, not the change.
- **The brief points at the main source, not the job's copy of it.** Run in the stack worktree, it
  names `~/spaces/anfs-dev/docs` as where the work is written down. The plan I built from, and the
  log and status I changed, are in the job's docs worktree, `~/work/shell-frameworks/docs`. Only
  the job's prompt told me which copy counts. The plan in the main source still says `ready`.
- **Where findings go was contradictory.** The skill says findings go to the project's backlog.
  The job said docs may get the log and the plan's status only. I followed the job, so the
  findings are below, as open questions, for someone to move into the backlog.
- The skill's `references/method.md` still describes `chorus/units/`, not the source's `units/`.
  This is already known (chorus plan 05).

## Open questions

1. **core's `ppm.zsh` `_ppm_shell_reload`** calls `zsrc` and then a bare `compinit`. That is two
   compinits per reload, and the second writes `$ZDOTDIR/.zcompdump`. `zsrc` already runs compinit
   (now `_zsh_compinit -f`), so core could drop its own. Not changed: it is core's.
2. **core's `podman.zsh`** runs `command podman machine start` on macOS with no check that podman
   is installed. With core/podman linked and podman absent, every shell prints `command not found:
   podman`.
3. **core's README.md** (line 72) still says stack/zsh is "zsh with oh-my-zsh and powerlevel10k".
4. With oh-my-zsh installed, a completion that `zcomp` writes in 20-tools is registered from the
   next shell only, because OMZ's compinit runs in 10-lib (as before). Plain zsh registers it in
   the same shell. Worth a cheap fix later: `autoload` and `compdef` only the files newer than the
   dump?
5. zsh-history-substring-search is cloned and pinned but not loaded (commented out today, kept
   so). Keep cloning it, or drop it from `pins`?
6. The plain prompt does not escape `$` in a branch name for a shell that turns `prompt_subst` on
   (stack/zsh does not, and OMZ only loads with a theme that owns the prompt). Only `%` is
   escaped.

## Merged and installed (2026-12-12)

- Docs branch rebased onto main (`ad60f44`); stack fast-forwarded to `836bf32`. Not pushed.
- `ppm install stack/zsh`, then `ppm install stack/oh-my-zsh`: no dangling links. A fresh
  `zsh -i` loads OMZ from `$XDG_DATA_HOME/omz` with the p10k theme; `zcomp`, `os` and `load_conf`
  are defined. The person's new Ghostty tab looks as before: the frameworks are still installed,
  only their package moved.
- **History**: the first new shell copied `~/.config/zsh/.zsh_history` (macOS's `$ZDOTDIR`
  default, the live one, 10,337 lines; `~/.zsh_history` was a stale file from 2025) to
  `$XDG_STATE_HOME/zsh/history`. The old terminals kept writing to the old file, which zsh rewrote
  on exit, so they were compared entry by entry after the person closed them. 13 entries were in
  the old file only: 1 from 13:16, and 12 from June and September that `hist_save_no_dups` had kept
  only once in the new file. They went in by timestamp. `SAVEHIST=10000` trims the oldest on the
  next write.
- Open questions 1–3 are done by plan 02 (`02-portable`). 4–6 stay open here.

