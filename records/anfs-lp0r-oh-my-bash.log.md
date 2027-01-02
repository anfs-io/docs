---
plan: shell-frameworks/03-oh-my-bash
job: oh-my-bash
created_at: "2026-12-12T15:19:31+08:00"
summary: stack/oh-my-bash 0.1.0 holds oh-my-bash at a pinned commit, loaded from bash/10-lib (font theme, git/ansible/kubectl plugins, ls aliases, completions only where nothing else completes); our aliases, PROMPT_COMMAND entries, completions and mise's cd survive it; +~60 ms startup; stack/bash 0.2.1 gets a plain-shell test
---

# Log: records/anfs-lp0r-oh-my-bash.md

Worked in the job's worktrees `~/work/oh-my-bash/{stack,docs}`, branch `oh-my-bash`. Nothing was
installed, pushed or merged; no `ppm install`/`remove`. The live checkouts under
`~/.local/share/anfs/sources/` were only read (core's `anfs-shell.sh` and snippets, which the
tests link read-only, as plan 02's do). The real dotfiles and state were not touched. oh-my-bash
was cloned into the session's scratch directory for reading, for the pin, and for the by-hand runs
(copied into each temp HOME). Every test and by-hand run used a temp `HOME` with every `XDG_*`
inside it, `env -i` and `</dev/null`. Read for the decisions: `mise activate bash` and
`fnox activate bash` output (what they do to `PROMPT_COMMAND`), and Homebrew's bash-completion
2.18 loader (which directories it looks in).

## 1. What oh-my-bash sets that could fight ours, and what was done

Read in oh-my-bash at the pin: `oh-my-bash.sh`, every `lib/*`, `templates/bashrc.osh-template`, the
`font` theme, the chosen plugins and alias files. stack/bash itself sets no prompt, history,
options or keys; what it has that oh-my-bash can touch is bash-completion (loaded once, before the
snippets), the snippets' `PROMPT_COMMAND` entries, aliases, functions and completions.

| Area | What oh-my-bash does | What was done |
| --- | --- | --- |
| PS1 | the theme's prompt hook sets `PS1` at each prompt; `lib/bourne-shell.sh` sets a Debian PS1 first | the theme owns the prompt: stack/bash has none of its own. The Debian PS1 goes with the override below |
| `PROMPT_COMMAND` | `_omb_util_add_prompt_command` *appends* one hook (`_omb_util_prompt_command_hook`, an array entry on bash 5.1+) and runs `history -a` and the theme's hook from it. Only `tools/bash-preexec.sh` (the `bash-preexec` plugin, not loaded) assigns | chained already. The snippet also keeps the entries that were there before it sources oh-my-bash and puts back any a theme or plugin dropped by assigning. Checked with the real one: `_mise_hook_prompt_command` (00-env, mise prepends), `_omb_util_prompt_command_hook`, `_ssh_prompt` (20-tools, ssh appends); fnox's string prepend lands in element 0 and keeps the rest |
| bash-completion | `lib/bourne-shell.sh` (a copy of Debian's `~/.bashrc`, always loaded) sources `/usr/share/bash-completion/bash_completion` again, whose main script has no guard: a second load on Debian/Fedora (not on macOS, where the path is not there) | `OSH_CUSTOM=~/.config/oh-my-bash` with the package's own `lib/bourne-shell.sh`: oh-my-bash loads a lib from `OSH_CUSTOM` in place of its own of the same name. Ours keeps lesspipe, dircolors and the coloured `ls`; drops the bash-completion load, the Debian PS1, and the sourcing of `~/.bash_aliases` and `~/.bashrc.local` |
| its completions | `completions=(...)` sourced at load; a command already completed is overwritten | the list is `git ssh` (the template's, without composer), filtered: a command is left out when `complete -p` has it (brew's `etc/bash_completion.d` is loaded eagerly: git) or bash-completion would load one on first use (its user, home `completions{,-core,-fallback}`, `<prefix>/share/bash-completion/completions` per PATH bin, and `XDG_DATA_DIRS` directories: ssh). On this Mac both are left out, so oh-my-bash loads none of its own. Our tools' completions (`anfs_complete`, 20-tools) come after it and are not pre-empted: `anfs`, `ppm`, `chorus`, `mise` complete the same with and without it |
| history | `HISTFILE` only if empty (bash has set it to `~/.bash_history` before any rc, so unchanged); `HISTSIZE`/`HISTFILESIZE` 2147450879, `HISTCONTROL=erasedups:ignoreboth`, `HISTIGNORE`, `HISTTIMEFORMAT`, `histappend`, `cmdhist`, `lithist`, `histverify`, `history -a` each prompt; Up/Down bound to prefix search | kept: stack/bash sets no history, so nothing fights. The file stays `~/.bash_history` either way |
| options | `noclobber`, `checkwinsize`, `extglob`, `globstar`, `autocd`, `dirspell`, `cdspell`, `cdable_vars`, `CDPATH=.`, `interactive_comments`; readline `completion-ignore-case`, `show-all-if-ambiguous`, `mark-symlinked-directories`, `magic-space` | kept. stack/cli's `.inputrc` (vi mode, `show-mode-in-prompt`) still holds: oh-my-bash binds no editing mode. `noclobber`: open question 1 |
| aliases | its libs always: `cd` (its directory stack) and `-`, `1`..`9`, `..`..`.6`, `md`, `rd`, `d`, `po`, `l`, `la`, `ll`, `lsa`, `ls` (colour), `grep`/`egrep`/`fgrep` (colour, `--exclude-dir`), `_`/`please` (sudo), `afind`. `aliases=(general)` in the template *force*-aliases `cp -iv`, `mv -iv`, `mkdir -pv`, `nano -W`, and `less -FSRXc` | `aliases=(ls)` (listing aliases, new names only), not `general`: an alias defined before a function is expanded into it, so `general`'s `mv -iv`/`mkdir -pv` went into every 20-tools function (seen: fnox's config writer printed `mkdir`/`mv` lines at the prompt). `cd` and `2`..`9` are unaliased after loading (below) |
| `cd` | `alias cd=_omb_directories_cd`, which calls `builtin cd` | mise's `activate bash` defines a `cd` function (its hooks on cd); the alias went past it. A later snippet's `cd() {` would also be rewritten by the alias. The alias goes, with `2`..`9` (`cd -2`...), which only its function knows; `1` (`cd -`) and `-` stay |
| functions | `buf` (backup a file), the `_omb_*` and theme helpers, `omb` (its CLI, with `omb update`) | our `buf` alias (stack) wins at the command position. `omb update` would move the checkout off its pin: README says don't; `ppm install` puts it back |
| updater | `tools/check_for_upgrade.sh` unless `DISABLE_AUTO_UPDATE=true`; writes `~/.osh-update` | `DISABLE_AUTO_UPDATE=true`: no `~/.osh-update` was written |
| cache | `$OSH/cache`, else `$XDG_STATE_HOME/oh-my-bash/cache` | `OSH_CACHE_DIR=$XDG_CACHE_HOME/oh-my-bash`; `post_remove` removes it |
| custom | `$OSH/custom` (its `example.sh` is sourced) | `OSH_CUSTOM=~/.config/oh-my-bash`, the package's (above); the person's own customisations go there too |
| env | `LSCOLORS`, `PAGER`/`LESS` only when unset (stack/cli sets `PAGER=bat` first), `LC_CTYPE` from `LANG` when unset, `AWS_HOME` (aws plugin, not loaded) | kept |

## 2. Do our aliases still win?

Yes. With the real oh-my-bash and every package of core, stack, cnfs and rjayroach linked
(Homebrew's tools on PATH, a temp HOME), all 92 of our bash aliases have the same value as without
oh-my-bash. No name is defined by both today: oh-my-bash's 323 aliases (libs, git, ansible and
kubectl plugins, `ls`) and ours do not meet. One of our *functions* meets one of its aliases:
`gam` (its git plugin's `git am`), and stack/gam's `unalias gam` before `gam()` takes it back, as
it already did for oh-my-zsh. With mise present, no function of ours is shadowed by an alias of
oh-my-bash's (`cd` is mise's function again). The order holds because the rc is band-major:
`bash/10-lib/oh-my-bash.bash` loads before `sh/20-tools`. A test holds it with a stub that defines
`gmv`, `gpl` and `gam`.

## What was built

**stack/oh-my-bash 0.1.0** (new; `depends: [bash]`; no login-shell change):

- `pins`: `. https://github.com/ohmybash/oh-my-bash.git 94c2977eda06f230aafa9628fcd869123f01896b`
  (upstream master, 2026-10-28, the head on 2026-12-12 by `git ls-remote`).
- `install.sh`: `post_install` clones into `$XDG_DATA_HOME/omb` and checks the pin out detached,
  as stack/oh-my-zsh does (fetches only a missing commit; leaves a checkout at its pin alone; a
  non-git directory in the way is a `ppm_fail`, kept). `post_remove` removes the checkout and
  `$XDG_CACHE_HOME/oh-my-bash`.
- `~/.config/bash/10-lib/oh-my-bash.bash`: returns at once without the checkout; once per shell
  (a reload, `. ~/.bashrc`, does not load it again); `DISABLE_AUTO_UPDATE=true`, the cache and
  `OSH_CUSTOM`; `OSH_THEME=font`, `plugins=(git ansible kubectl)`, `aliases=(ls)`, the filtered
  completions; keeps `PROMPT_COMMAND`'s earlier entries; unaliases `cd` and `2`..`9`.
- `~/.config/oh-my-bash/lib/bourne-shell.sh`: the override (§1).
- README; `tests/oh-my-bash.bats` (15).

**stack/bash 0.2.1**: a test only ("plain bash: no framework, bash's own prompt, and
PROMPT_COMMAND only what snippets add"). Nothing in stack/bash needed to change.

stack's `docs/pde.md` has an Oh My Bash section.

Stack commit: `a9d2f8f` on `oh-my-bash`.

## Timings

`bash --rcfile ~/.bashrc -i -c :` (brew's bash 5.3), ms, ×10 after two warm-up starts, a temp HOME,
no terminal, `HOMEBREW_PREFIX` set (no `brew shellenv`), Homebrew's tools on PATH, a podman stub
reporting the machine running (as plan 02's). "With" is the real oh-my-bash at the pin.

| Setup | Without oh-my-bash | With oh-my-bash |
| --- | --- | --- |
| every package of the four sources, run 1 | 219–232, median 228 | 287–315, median 297.5 |
| the same, run 2 | 219–236, median 234 | 275–299, median 288.5 |
| stack/bash alone | 47–54, median 50.5 | 103–119, median 106.5 |

oh-my-bash costs about 55–70 ms a start (its ~20 libs, three plugins, the theme, `tput` for
colours and `scutil --get ComputerName`). In a pseudo-terminal (`script`) the themed prompt shows,
with the vi-mode marker from stack/cli's `.inputrc`, and nothing on stderr.

## Deviations from the plan, and why

1. **The aliases are `ls`, not the template's `general`.** `general` force-aliases `cp`, `mv`,
   `mkdir` and `nano` (`-iv`, `-pv`), and an alias defined before a function is expanded into its
   body, so every 20-tools function that moves or makes a file would turn interactive and verbose.
2. **A second shipped path, `~/.config/oh-my-bash/lib/bourne-shell.sh`**, and `OSH_CUSTOM` pointed
   at it. It is how oh-my-bash lets a lib be replaced, and the only way to keep it from loading
   bash-completion a second time without editing the checkout.
3. **The snippet unaliases oh-my-bash's `cd` and `2`..`9`.** Not in the plan; it is the one
   alias that fought ours (mise's `cd` function).
4. **"Chain, don't assign"** is oh-my-bash's own behaviour; the snippet adds a put-back of
   dropped entries so a theme that assigns cannot break it. Tested with a stub that assigns.
5. **"Must not load completions bash-completion already loaded"** reads, with bash-completion 2's
   lazy loading, as "nor would load": the filter looks in its directories rather than only at
   `complete -p`, which is empty for a command not completed yet.
6. **The tests use a stub `oh-my-bash.sh`** (the plan allowed one), which loads `lib/` by
   oh-my-bash's custom-first rule. The theme's prompt, the chain and the alias comparison were
   checked by hand with the real checkout (§1, §2).
7. **stack/bash's version moved (0.2.1) for a test only**, as stack/oh-my-zsh's did in plan 02.
8. **The suites were run one package at a time**, not `bats packages/bash/tests
   packages/oh-my-bash/tests` together (the job's rule).

## Tests

`cd ~/work/oh-my-bash/stack`, `timeout 300 bats packages/<p>/tests </dev/null`, each alone:
**53/53 ok**: bash 11 (35 s), oh-my-bash 15 (4 s), zsh 13 (6 s), oh-my-zsh 14 (8 s). The bash
suite's `portable.bats` now also links stack/oh-my-bash (it links every package of stack), with no
checkout: the plain shell, clean.

- **stack/bash** (new test): plain bash has bash's own `PS1`, only the snippets' `PROMPT_COMMAND`
  entries, no `OSH`, no aliases, no `_omb_` function.
- **stack/oh-my-bash**, against the stub:
  - sourced once, with `font`, `git ansible kubectl`, `ls`, the updater off, the cache and
    `OSH_CUSTOM`; the theme's prompt after the prompt hooks run;
  - a reload does not source it again or add its hook twice;
  - the package's `lib/bourne-shell.sh` is loaded and upstream's is not;
  - `PROMPT_COMMAND`: a 00-env string prepend and a 20-tools array append survive in order; with
    a stub theme that assigns, the 00-env entry is put back;
  - a tool's completion through core's `anfs_complete` after oh-my-bash: `complete -p` and
    `compgen` give its words;
  - its completions: `git ssh` with nothing else; neither when git is completed already and ssh is
    in bash-completion's user directory;
  - our `gmv`/`gpl` over its, its `gst` kept, stack/gam's `gam` a function;
  - a `cd` function from 00-env is called; its `cd` and `2` are gone, `1` stays;
  - removed (no checkout, snippet linked), and removed (unlinked too): the plain shell;
  - `install.sh` against a local bare repo: pin detached and idempotent, a moved pin, a non-git
    directory in the way, `post_remove` (checkout and cache only); the real `pins` line.

## Not run

- No `ppm install`/`remove`. The hooks were run by sourcing `install.sh` with `ppm_fail` and
  `debug` stubbed; the real `install.sh` was not run against GitHub (network).
- Linux: the double bash-completion load the override prevents is Debian's and Fedora's path, and
  was only tested with the stub. dircolors and lesspipe (in the override) are Linux paths too.
- A real terminal (Ghostty): the prompt was seen through `script` only; the key bindings as typed
  were not tried.
- No other package's suite, and not cim's.

## By hand, for the person (after the merge)

1. `ppm install stack/oh-my-bash`. It installs stack/bash 0.2.1 first (a test only), clones
   oh-my-bash into `~/.local/share/omb` at the pin, and links `~/.config/bash/10-lib/oh-my-bash.bash`
   and `~/.config/oh-my-bash/lib/bourne-shell.sh`. Your login shell is not changed.
2. `bash -l`:
   - the prompt is the `font` theme: clock, `user@host`, the directory, git state in a repo, `→`;
   - `declare -p PROMPT_COMMAND` shows `_mise_hook_prompt_command`, `_omb_util_prompt_command_hook`
     and `_ssh_prompt`;
   - `type -t cd` says `function` (mise's); `alias gmv gpl` are stack/git's; `gst` is oh-my-bash's;
   - `ppm <TAB>`, `anfs <TAB>`, `chorus <TAB>` complete; `git <TAB>` is git's own completion;
   - nothing printed at start; no `~/.osh-update` appears.
3. `ppm remove stack/oh-my-bash`, then `bash -l`: the plain prompt (macOS's `/etc/bashrc` one in a login shell, `host:dir user$`), the same
   aliases and completions; `~/.local/share/omb` and `~/.cache/oh-my-bash` are gone. Then
   `ppm install stack/oh-my-bash` again.
4. With oh-my-bash, `>` onto an existing file is refused (`noclobber`); use `>|`. History is
   still `~/.bash_history`, now unlimited and appended at each prompt.

## chorus friction

- No edit was blocked: every change was in the job's worktrees on `oh-my-bash`.
- As plan 01 found, most files were written through Bash (heredocs, small scripts), which the
  guard does not see.

## Open questions

1. **`noclobber`.** oh-my-bash turns it on. core's `anfs_complete` writes `>"$file.tmp"`: a
   `.tmp` left by an interrupted run makes the next generation fail once (it is removed, and the
   start after regenerates). core could write with `>|`; and is `noclobber` wanted in the person's
   bash at all, or should the snippet turn it off?
2. **oh-my-bash's libs' command aliases** (`grep` with `--exclude-dir`, `ls` in colour) are
   expanded into every function defined after them (20-tools). Harmless today; the same mechanism
   is why `general` was left out. A rule for packages (`command grep` in functions), or leave it?
3. **History for plain bash.** stack/bash sets none (500 lines in `~/.bash_history`); stack/zsh
   keeps its history in `$XDG_STATE_HOME/zsh/history`. Give plain bash the same, so oh-my-bash is
   not what makes bash history usable?
4. **Startup**: +55–70 ms. `OMB_TERM_USE_TPUT=no` and fewer libs could trim it; not tried.
5. **Plan 02's open question 1** (stack/zsh's `l`/`ll`/`lsa`/`grep` aliases for bash): with
   oh-my-bash, bash has its own `l`, `la`, `ll`, `lsa` and coloured `grep`, with different flags
   from zsh's; without it, none.

## After review (2026-12-12, with the person)

- Open question 1: `noclobber` is off. oh-my-bash 0.1.1 runs `set +o noclobber` after it loads, so
  `>` replaces a file in bash as in zsh, and core's `anfs_complete` needs no `>|`. A test covers it
  (oh-my-bash 16/16).
- Open questions 2–5 (`command grep` in functions, plain bash's history in XDG state, startup cost,
  `ll`/`lsa` flags differing from zsh's) go to BACKLOG.

