---
plan: shell-frameworks/02-portable
job: portable
created_at: "2026-12-12T13:35:19+08:00"
summary: one sh/ file per package in core, stack, cnfs and rjayroach; ANFS_SHELL and core/anfs anfs_complete, os, load_conf; band-major rcs (stack/zsh 0.3.0, stack/bash 0.2.0); bash gets every package's aliases, functions and completions, and starts ~95 ms faster once its completions are cached
---

# Log: records/anfs-jg01-portable.md

Worked in the job's worktrees `~/work/portable/{core,stack,cnfs,rjayroach,docs}`, branch
`portable`. Nothing was installed, pushed or merged; no `ppm install`/`remove`. The live checkouts
under `~/.local/share/anfs/sources/` were only read (anfs-dev's pre-commit hook) and archived
(`git archive main`, into a temp directory, for the "before" timings and to check failures
against main). Every test and timing run used a temp `HOME` with every `XDG_*` and `ZDOTDIR`
inside it and `</dev/null`. Two real things were copied into temp HOMEs for the oh-my-zsh timings,
read only: `~/.local/share/omz` and `~/.cache/gitstatus`.

## 1. Inventory (before any change)

Every file under `home/.config/zsh/` and `home/.config/bash/` in core, stack, cnfs and rjayroach on
`portable` as cut from main, 2026-12-12: 63 files, 60 of them snippets (the rest are
stack/zsh's `.zshrc`, and stack/oh-my-zsh's `p10k.zsh` and `instant-prompt.zsh`). Lines are `wc -l`.

Verdicts: **moves** (to `sh/<band>/`, whole), **merges** (into the package's existing `sh/` file),
**splits** (the portable part moves, the rest stays), **stays** (with the construct that won't parse
in bash). "Twin" marks a zsh and a bash file of one package that do the same thing.

| Package | File | Lines | Verdict | Why, and where to |
| --- | --- | --- | --- | --- |
| core/anfs | `zsh/20-tools/anfs.zsh` | 21 | splits | `zcomp anfs; zcomp iso` → new `sh/20-tools/anfs.sh` (`anfs_complete`; not `sh/10-lib/anfs.sh`, which may not call a 10-lib function as it loads). `_anfs_noglob` stays: glob qualifier `(N.)`, `${${f:t}#_}`, `$(<f)`, `add-zsh-hook`, `noglob` |
| core/node | `zsh/20-tools/node.zsh` | 4 | moves | one alias |
| core/pcm | `zsh/20-tools/pcm.zsh` | 49 | merges | into `sh/20-tools/pcm.sh`: exports, completion, `cconf`. The `podman`/`podman-compose` `--pcm` wrappers use `${argv[(Ie)--pcm]}` and `${(@)argv:#--pcm}`: rewritten as a loop over the positional parameters, no arrays, same behaviour |
| core/pmm | `zsh/20-tools/pmm.zsh` | 4 | merges | completion into `pmm.sh` |
| core/podman | `zsh/20-tools/podman.zsh` | 27 | moves | guarded on `command -v podman` first (plan 01's question 2) |
| core/ppm | `zsh/00-env/mise.zsh` | 7 | moves | twin of `mise.bash`: one `sh/00-env/mise.sh`, `mise activate $ANFS_SHELL` |
| core/ppm | `bash/00-env/mise.bash` | 7 | moves | twin of `mise.zsh` (above) |
| core/ppm | `zsh/20-tools/mise.zsh` | 13 | merges | completion and `mconf` into `sh/20-tools/mise.sh` |
| core/ppm | `zsh/20-tools/ppm.zsh` | 13 | merges | twin of `ppm.bash` (both define `_ppm_shell_reload`): into `sh/20-tools/ppm.sh`, the reload a two-line `case` on `$ANFS_SHELL`; the bare `compinit` goes (plan 01's question 1) |
| core/ppm | `bash/20-tools/ppm.bash` | 10 | merges | twin of `ppm.zsh`. Its "completion bash is still a stub" is stale: `ppm completion bash` works |
| core/psm | `zsh/20-tools/psm.zsh` | 11 | merges | export, completion, `sconf` into `psm.sh` |
| core/varlock | `zsh/20-tools/varlock.zsh` | 4 | moves | twin of `varlock.bash`: new `sh/20-tools/varlock.sh` (the export stays in `sh/00-env/varlock.sh`; completion needs 10-lib) |
| core/varlock | `bash/20-tools/varlock.bash` | 9 | moves | twin. Its `_get_comp_words_by_ref` check stays, as a bash branch; the readonly-on-reload guard is `anfs_complete`'s own `complete -p` check |
| core/wsm | `zsh/20-tools/wsm.zsh` | 7 | merges | completion into `wsm.sh` |
| cnfs/rails | `zsh/20-tools/cnfs.zsh` | 5 | merges | twin of `cnfs.bash`: completion into `cnfs.sh` |
| cnfs/rails | `bash/20-tools/cnfs.bash` | 4 | merges | twin (`eval "$(cnfs completion bash)"`, uncached) |
| rjayroach/ethereum | `zsh/00-env/ethereum.zsh` | 8 | moves | exports |
| rjayroach/pjm | `zsh/20-tools/pjm.zsh` | 6 | moves | completion |
| stack/ansible | `zsh/20-tools/ansible.zsh` | 52 | moves | comments only |
| stack/chorus | `zsh/20-tools/chorus.zsh` | 6 | moves | completion |
| stack/claude | `zsh/20-tools/claude.zsh` | 22 | moves | the `cc*` aliases, their trailing `$@` dropped |
| stack/cli | `zsh/30-ui/cli.zsh` | 4 | moves | twin of `cli.bash` (`fzf --zsh` / `fzf --bash`): new `sh/30-ui/cli.sh`, with `xt` from stack/zsh. `$+commands[fzf]` → `command -v` |
| stack/cli | `bash/30-ui/cli.bash` | 4 | moves | twin |
| stack/cloud-infrastructure-manager | `zsh/20-tools/cim.zsh` | 4 | moves | completion |
| stack/elixir | `zsh/20-tools/elixir.zsh` | 13 | moves | aliases |
| stack/fnox | `zsh/20-tools/fnox.zsh` | 13 | merges | twin of `fnox.bash`: activation (`fnox activate $ANFS_SHELL`), completion and `fconf` into `fnox.sh`. bash gets fnox's completion for the first time |
| stack/fnox | `bash/20-tools/fnox.bash` | 7 | merges | twin |
| stack/gam | `zsh/20-tools/gam7.zsh` | 53 | moves | `${(q)tmpdir}` in the trap → `$(printf %q "$tmpdir")` (both shells' printf has `%q`) |
| stack/git | `zsh/20-tools/git.zsh` | 83 | moves | new `sh/20-tools/git.sh`: `vared` → a branch (`read -r -e -p` in bash), `print -u2` → `printf … >&2` |
| stack/herdr | `zsh/20-tools/herdr.zsh` | 7 | moves | aliases |
| stack/mosh | `zsh/20-tools/mosh.zsh` | 6 | moves | a function |
| stack/network-tools | `zsh/20-tools/network-tools.zsh` | 72 | moves | functions, portable as they are |
| stack/nfs | `zsh/20-tools/nfs.zsh` | 24 | moves | functions, portable as they are |
| stack/nvim | `zsh/20-tools/nvim.zsh` | 80 | splits | `EDITOR`, `nconf`, `vi`, `vid`, `vif` → `sh/20-tools/nvim.sh`. `viall` stays: `emulate -L zsh`, `anfs-jg01-portable.md**/${~pat}(D.N)`, `${files:#…}` |
| stack/obsidian | `zsh/20-tools/obsidian.zsh` | 25 | moves | `os`, an alias, `cdi`, `oconf` |
| stack/obsidian | `zsh/20-tools/ovm.zsh` | 6 | merges | completion into `ovm.sh` |
| stack/oh-my-zsh | `zsh/10-lib/oh-my-zsh.zsh` | 31 | stays | loads oh-my-zsh, a zsh framework |
| stack/oh-my-zsh | `zsh/30-ui/p10k.zsh` | 1751 | stays | powerlevel10k's config |
| stack/oh-my-zsh | `zsh/instant-prompt.zsh` | 8 | stays | p10k's instant prompt (`.zshrc`'s early hook) |
| stack/omlx | `zsh/20-tools/omlx.zsh` | 7 | moves | comments only |
| stack/op | `zsh/20-tools/op.zsh` | 17 | moves | completion, `SSH_AUTH_SOCK` |
| stack/phoenix | `zsh/20-tools/phoenix.zsh` | 28 | moves | aliases |
| stack/pikvm | `zsh/20-tools/pikvm.zsh` | 4 | moves | completion |
| stack/python | `zsh/20-tools/python.zsh` | 19 | moves | `pstack`'s `echo '…\n…'` relies on zsh's echo turning `\n` into a newline: `printf` |
| stack/rails | `zsh/20-tools/rails.zsh` | 5 | merges | `${aliases[rp]}` is zsh's alias table: `unalias rp 2>/dev/null` does the same in both, into `rails.sh`. Band-major keeps it after oh-my-zsh's rails plugin |
| stack/remotefs | `zsh/20-tools/remotefs.zsh` | 4 | merges | twin of `remotefs.bash`: completion into `remotefs.sh` |
| stack/remotefs | `bash/20-tools/remotefs.bash` | 4 | merges | twin |
| stack/ruby | `zsh/20-tools/ruby.zsh` | 4 | merges | twin of `ruby.bash` (gem-local's completion): into `ruby.sh` |
| stack/ruby | `bash/20-tools/ruby.bash` | 4 | merges | twin |
| stack/rust | `zsh/20-tools/rust.zsh` | 2 | moves | aliases |
| stack/solana | `zsh/20-tools/solana.zsh` | 30 | moves | `$+commands[surfpool]` → `command -v`; the surfpool block (it writes `_surfpool` into `$PPM_FPATH`) runs in zsh only, by a branch |
| stack/ssh | `zsh/20-tools/ssh-key.zsh` | 2 | merges | completion into `ssh.sh` |
| stack/tailscale | `zsh/20-tools/tailscale.zsh` | 21 | moves | `$+commands`, and `f() { cmd "$@" }` without `;` (zsh only): rewritten portably |
| stack/tmux | `zsh/20-tools/tmux.zsh` | 44 | moves | functions and aliases |
| stack/ventoy | `zsh/20-tools/ventoy.zsh` | 9 | moves | completion; `alias ventoy='noglob ventoy'` set in zsh only, by a one-line branch (`noglob` is a zsh precommand; the alias's text parses in both) |
| stack/zsh | `zsh/.zshrc` | 95 | stays | zsh's rc: `ANFS_SHELL`, band-major |
| stack/zsh | `zsh/00-env/zsh.zsh` | 16 | stays | `fpath`, `${fpath[(Ie)…]}`, `$+commands` |
| stack/zsh | `zsh/10-lib/aliases.zsh` | 120 | splits | `zcomp` goes (replaced by core's `anfs_complete`), `os` and `load_conf` → core/anfs `sh/10-lib/`, `xt` → stack/cli `sh/30-ui/`; `zsrc` stays (zsh's reload: `reply`, compinit) |
| stack/zsh | `zsh/10-lib/completion.zsh` | 50 | stays | `zstyle`, `zmodload`, compinit |
| stack/zsh | `zsh/10-lib/history.zsh` | 29 | stays | `setopt`, zsh's history |
| stack/zsh | `zsh/10-lib/options.zsh` | 20 | stays | `setopt`, zle widgets |
| stack/zsh | `zsh/30-ui/prompt.zsh` | 29 | stays | `vcs_info`, `precmd`, prompt escapes |
| stack/zsh | `zsh/30-ui/zsh.zsh` | 81 | stays | `bindkey`, `zle`, `alias -g`, `[[ $OSTYPE == (darwin\|freebsd)* ]]`. Its portable parts (`l`, `la`, `ll`, `lsa`, `lsar`, `grep`, `md`, `rd`, `ag`, `lcd`) stay too: a `sh/` file of stack/zsh would reach bash only when stack/zsh is installed beside it, so bash does not have their dependency (open question 1) |

Counts: 32 move, 18 merge, 3 split, 10 stay. bash has had none of the git, claude, rust, node,
podman, tmux, nvim, op or obsidian aliases and functions, and no completion for 20 tools.

Also read, for the tier-major assumption (decision 5): stack/zsh `.zshrc`, `_zsh_snippets` and
`zsrc` (assume it: one list of the whole `sh/` tier, then `zsh/`); stack/bash `.bashrc` (tier loop
outside the band loop); oh-my-zsh's tests (none assume it); core AGENTS.md "Shell Integration"
("Order is `sh/` then `<shell>/`", "The rc loads tier-major", "a `<shell>/` tier's activation comes
after the whole `sh/` tier"); stack/fnox's `fnox.sh` and AGENTS.md ("mise, which the shell tiers
activate after this tier"); anfs-dev/dev's pre-commit band check (checks paths only, no order:
nothing to change).

Startup before the change is in "Timings", below.

## 2. core/anfs: `anfs_complete`, `os`, `load_conf`

New `sh/10-lib/anfs-shell.sh`, portable:

- `anfs_complete <cmd> [args...]` runs `<cmd> <args...> $ANFS_SHELL` (no args: `completion`).
  - Staleness is `zcomp`'s: the cache is missing, or older than the command, its
    `~/.local/lib/<cmd>/completion.sh`, or, for a command in `~/.local/bin`, `lib/anfs/cli.sh`.
  - zsh: `$PPM_FPATH/_<cmd>` (nothing without `PPM_FPATH`). bash:
    `$XDG_CACHE_HOME/bash/completions/<cmd>`, sourced; nothing at all when `complete -p <cmd>`
    already has one.
  - The command is looked for on PATH as a file, by walking `$PATH` in the function: no fork, and
    a function of the same name (ppm's, pcm's wrapper) is not taken for the tool. `hash` was
    tried for bash and does not work: with a function of that name defined, it succeeds and
    hashes nothing.
  - Absent tool, empty or failing generator, no `ANFS_SHELL`: nothing, silently, no file left.
- `os` and `load_conf` as they were in stack/zsh, with the quoting bash needs (`"$dir"`,
  `"$file"`, `${file:+"$file"}` so no empty argument reaches the editor).
- `sh/20-tools/anfs.sh` (new) completes `anfs` and `iso`: `sh/10-lib/anfs.sh` may not call a
  10-lib function as it loads. `zsh/20-tools/anfs.zsh` keeps only the noglob aliases.
- `tests/shell-lib.bats` (9 tests, each under bash 5.2+ and `zsh -f`).

## 3. The rcs

- stack/zsh `.zshrc`: `ANFS_SHELL=zsh; typeset +x ANFS_SHELL` in the base block;
  `_zsh_snippets` builds the list band by band (`sh/<band>/*.sh(N)` then
  `zsh/<band>/*.zsh(N)`); `zsrc` uses the same list, and `zsrc -c` calls `anfs_complete`.
  `10-lib/aliases.zsh` keeps only `zsrc` (`zcomp`, `os`, `load_conf`, `xt` gone).
- stack/bash `.bashrc`: `ANFS_SHELL=bash; export -n ANFS_SHELL`; the band loop outside the tier
  loop.
- Grepped for the tier-major assumption: the two rcs and `zsrc` (changed); oh-my-zsh's tests (none
  assumed it; a test now holds the order); stack/fnox's `fnox.sh` and AGENTS.md ("mise, which the
  shell tiers activate after this tier": rewritten); core AGENTS.md (rewritten); anfs-dev/dev's
  pre-commit band check (paths only, no order: unchanged).

## 4. Per repo, with commits

- **core** (`6379a52`, `04eb2ac`, `161c10b`): anfs 0.3.0; ppm 0.2.11 (one `sh/00-env/mise.sh`,
  `mise activate "$ANFS_SHELL"`; `sh/20-tools/mise.sh` has the completion and `mconf`;
  `_ppm_shell_reload` is one `sh/` function, `zsrc` in zsh with no bare `compinit` after it,
  `.bashrc` in bash); pcm 0.4.3 (exports, completion, `cconf`, the `--pcm` wrappers in `pcm.sh`);
  pmm 0.1.8, psm 0.1.9 (`sconf`), wsm 0.14.1, varlock 0.1.4 (new `sh/20-tools/varlock.sh`),
  node 0.1.2, podman 0.1.3 (below). Tests that source a `sh/20-tools/` file alone
  (`anfs/tests/cd.bats`, `wsm/tests/coordinator.bats`) source `anfs-shell.sh` first, as the rc's
  10-lib does. AGENTS.md "Shell Integration" and README line 72 in `04eb2ac`. `161c10b`: mise's
  activation does nothing without an rc's `ANFS_SHELL`.
- **stack** (`abc8fd9`): zsh 0.3.0, bash 0.2.0, oh-my-zsh 0.1.1 (a test), and a patch bump of the
  30 other packages touched (ansible, chorus, claude, cli, cloud-infrastructure-manager, elixir,
  fnox, gam, git, herdr, mosh, network-tools, nfs, nvim, obsidian, omlx, op, phoenix, pikvm,
  python, rails, remotefs, ruby, rust, solana, ssh, tailscale, tmux, ventoy). READMEs, AGENTS.md
  files, `docs/pde.md` and comments that named the old files or `zcomp` updated.
- **cnfs** (`dc565d2`): rails 0.1.6, completion in `cnfs.sh`.
- **rjayroach** (`ff4d8ef`): ethereum 0.1.2 (`sh/00-env/`), pjm 0.1.3 (`sh/20-tools/`).
- **docs**: the inventory first (`ddbe7ce`); the ADR addendum, this log and the plan's status in the
  last commit.

After: 13 files under `zsh/` and none under `bash/` in the four sources (were 63): stack/zsh's
rc and its own completion, history, options, keys and prompt; stack/oh-my-zsh's three;
core/anfs's noglob; stack/nvim's `viall`.

The specific items:

- **core/podman**: returns first without podman. `command -v podman` is not the guard: core/pcm
  defines a `podman()` wrapper, and `command -v` finds that function, so the test with no tools
  printed `command not found: podman`. The guard is `whence -p` in zsh and `type -P` in bash, a
  two-line branch. On macOS it still asks `podman machine inspect` on every interactive start
  (one fork of podman, plus `os`'s `uname`), and starts the machine when it is not running.
- **stack/git**: `gacp` reads with `vared` in zsh and `read -r -e -p` in bash; `printf ... >&2`
  for `print -u2`. A test runs it in both.
- **stack/claude**: the `cc*` aliases without their trailing `$@`. That `$@` was empty when the rc
  ran, so it left a trailing space in each alias, which made the shell alias-expand the word after
  `cc`: now it does not. Harmless, and the only behaviour change.
- **stack/zsh `30-ui/zsh.zsh`**: stays whole (inventory; open question 1).
- **cnfs/rails, rjayroach**: moved, as `zcomp` is gone.

## Deviations from the plan, and why

1. **A second file in a few packages, in another band.** core/anfs (`sh/20-tools/anfs.sh` beside
   `sh/10-lib/anfs.sh`), core/varlock (`20-tools` beside `00-env`), core/ppm (`sh/00-env/mise.sh`
   beside `sh/20-tools/mise.sh`), stack/cli (`sh/30-ui/cli.sh` beside `sh/20-tools/cli.sh`). A
   completion call needs `anfs_complete`, a 10-lib function, so it can't be in a 00-env or 10-lib
   file; activation must be in 00-env and fzf's keys in 30-ui. One file per package and band.
2. **stack/zsh's portable `30-ui` aliases (`l`, `ll`, `lsa`, `lsar`, `grep`, `md`, `rd`, `ag`,
   `lcd`) stay in `zsh.zsh`.** Read "move only if bash has their dependencies" as: their dependency
   is stack/zsh itself. A `sh/` file of stack/zsh reaches bash only when stack/zsh is installed
   beside stack/bash. Open question 1.
3. **`ventoy`'s noglob alias and solana's surfpool block moved to `sh/` behind a one-line
   `ANFS_SHELL` branch**, not left in zsh files: both parse in bash. So did the varlock bash check
   (`declare -F _get_comp_words_by_ref`).
4. **pcm's `--pcm` wrappers were rewritten, not left in zsh**: the arguments without `--pcm` are
   rebuilt in `"$@"` (shift and re-append), no arrays. Checked by hand in both shells, same
   output. bash now has `podman compose --pcm`. pcm's suites are off (AGENTS.md), so no bats test
   covers it; open question 4.
5. **mise, fzf and fnox activation do nothing without `ANFS_SHELL`.** A suite that sources
   `fnox.sh` alone found the person's real fnox on PATH and ran `fnox activate ""`.
6. **The "every snippet loads" test links `~/.local/bin` from core**, so the anfs tools are
   present in the "tools absent" run (as in plan 01's test). mise, fzf, podman and the others are
   absent; the second run stubs mise, fzf, podman and ppm.
7. **Test helpers find the other sources beside the checkout under test** (`$STACK/../core`, and
   cnfs, rjayroach), the installed ones only when there is none. stack's suites that source a
   `sh/` file alone (ssh, fnox, ghostty, op, obsidian, remotefs) source core's `anfs-shell.sh`
   first, from beside its `anfs-events.sh`.
8. **`bash -i` without a terminal prints two lines of its own** ("cannot set terminal process
   group", "no job control"). The bash tests drop exactly those two lines from stderr; every other
   line fails the test.

## Tests

stack, each package alone, `timeout 300 bats packages/<p>/tests </dev/null`, temp HOME,
`ANFS_TEST_LIB` at the job's core: **375/375 ok**. bash 10 (new), zsh 13, oh-my-zsh 14, fnox 8,
git 29, claude 31, ssh 21, op 35, ghostty 3, obsidian 101, remotefs 19, ruby 10, chorus 81.

- `bash/tests/portable.bats` (new, 6): every `sh/` file of the four sources passes `bash -n` and
  `zsh -n` (56 files); every snippet of the four sources loads in `zsh -i` and `bash -i` with
  nothing on stderr, tools absent, then with mise, fzf, podman and ppm stubbed; `os`,
  `load_conf`, `mconf`, `sconf`, `gacp`, `git-status`, `anfs_complete` and the `cc` alias in
  both; completions cached in both and not regenerated on the next start; `gacp` in both.
- `bash/tests/bash.bats` (new, 4): clean start; `ANFS_SHELL` set and not exported (an inherited
  exported one is not passed on); band-major order; the reload.
- `zsh.bats`: `anfs_complete` writes `_mycmd` and it completes in the same shell; `ANFS_SHELL`;
  band-major order, and `zsrc` in the same order. The "every shipped snippet" test moved to
  `portable.bats`.
- `oh-my-zsh.bats`: with the stub defining `gmv`, `gpl`, `rp`, `rs`: ours are in effect, and
  rails's `unalias` holds.

core: `bats packages/*/tests </dev/null` (temp HOME), before the coordinator narrowed the runs:
**1227 of 1230 ok** (253 of them skipped: pmm's and pcm's suites are off). `shell-lib.bats` 9/9.
After the last change (mise's `ANFS_SHELL` guard), `ppm` again alone: 103/103. The 3 failures
predate this job:

- `anfs/tests/iso.bats` "iso ls: an older release is outdated..." and
  `anfs/tests/pcm-local-env.bats` "a directory with only local.env is no definition": both fail
  the same way on main (`git archive main`, same temp HOME).
- `anfs/tests/runner.bats` "no test line starts with a bare !": flags `pins.bats` and
  `ppm/tests/login-shell.bats`, which this job did not touch.

cnfs: `bats packages/rails/tests </dev/null`: **61/61 ok**.

The first full stack run (stopped by the coordinator: cim's suite leaks ssh-agents that keep
bats' output open) also showed failures in cim (`ip is required (iproute2)`, 81), ventoy (2, JSON
fields of `ventoy ls`), and claude's `hook.bats` "listen..." (a lease timing; it passed alone).
None reads a shell file; they were not run again (the coordinator's scope).

## Timings

`zsh -i -c exit` and `bash --rcfile ~/.bashrc -i -c :`, ms, in a temp HOME with every package of
the four sources linked, Homebrew's tools on PATH (`HOMEBREW_PREFIX` set, so no `brew shellenv`),
a podman stub reporting the machine running, no terminal. Before: `git archive main` of the four.
×10 after two warm-ups; "first" is the first start in a fresh HOME.

| Setup | Before, first | Before, ×10 | After, first | After, ×10 |
| --- | --- | --- | --- | --- |
| zsh, plain | 7312 | 199–240, median 206 | 1412 | 196–212, median 202 |
| zsh + oh-my-zsh, p10k | 3549 | 244–260, median 252 | 3356 | 244–260, median 249 |
| bash | 338 | 315–338, median 327 | 1122 | 222–243, median 229 |

- zsh is the same. Its first start was faster after because the "before" first run generated every
  `_cmd` serially with the real tools, and in this sample the slow one did not repeat; take the
  firsts as noise.
- bash is ~95 ms faster from the second start: `cnfs`, `remotefs` and `gem-local` used to run
  their generator on every start, and now 21 completions come from cache files
  (`$XDG_CACHE_HOME/bash/completions`), most of which bash never had. The first start pays for
  generating them (~1.1 s), once per tool update.
- The oh-my-zsh first start downloaded Homebrew's API data into the temp HOME (as plan 01 saw).

## Not run

- No real terminal: Ghostty, the prompt, fzf's keys as typed (`fzf --zsh` without a terminal
  says "can't change option: zle", as before).
- Linux. bash with bash-completion present (only in the timings, by hand: varlock's completion
  loaded, and `complete -p` from brew's `bash_completion.d` made `anfs_complete` skip podman's and
  mise's, as intended).
- `ppm install`, the reload after it, and the move of the links from `zsh/`/`bash/` to `sh/`.

## By hand, for the person (after the merge)

1. `ppm install anfs` first (core/anfs 0.3.0: `anfs_complete`, `os`, `load_conf`). Every other
   snippet calls them; with an older anfs, a new shell says `command not found: anfs_complete`.
2. Then the rest: `ppm install ppm pcm pmm psm wsm varlock podman node`, then
   `ppm install zsh bash` (the rcs), then the stack packages that had shell files: `ppm install
   ansible chorus claude cli cloud-infrastructure-manager elixir fnox gam git herdr mosh
   network-tools nfs nvim obsidian oh-my-zsh omlx op phoenix pikvm python rails remotefs ruby rust
   solana ssh tailscale tmux ventoy` (those you have), `ppm install cnfs/rails`, and rjayroach's
   `ethereum pjm`. `ppm src update` may do all of it.
   - Until stack/zsh 0.3.0 is in, an old `zsrc -c` calls `zcomp`, which is gone.
   - Each install should drop the stale links to the removed `zsh/`/`bash/` files.
3. A new Ghostty tab: looks and completes as before. Its first start regenerates nothing new.
4. `bash -l`: the git and claude aliases and helpers (`gmv`, `gacp`, `cc`), `mconf`; `ppm <TAB>`, `anfs <TAB>`, `chorus <TAB>`.
   The first bash start writes `~/.cache/bash/completions/` (about a second), later ones read it.
5. Leftover you may delete: nothing new. Stale `~/.config/zsh/20-tools/*.zsh` links, if any
   survived the installs, point at nothing: `find ~/.config/zsh ~/.config/bash -xtype l`.

## Open questions

1. **stack/zsh's `30-ui` aliases for bash** (`l`, `la`, `ll`, `lsa`, `lsar`, `grep`, `md`, `rd`,
   `ag`, `lcd`): portable, but stack/zsh's. Move them to stack/cli's `sh/30-ui/` (both shells
   depend on cli), or give stack/bash its own in plan 03?
2. **Aliases that interpolate `$@` or `$1` at definition** (podman's `pc*`, herdr's `hri*`,
   tmux's `trs`/`trw`): empty when the rc runs, so harmless, except under `zsrc -c <cmd>`, which
   sources with `$1` set: `trs` becomes `tmux rename-session <cmd>`. Moved as they were; drop them
   as claude's were?
3. **cim's suite leaks ssh-agents** (tests 145–225 start agents and don't stop them), which keep
   bats' output open and hang a whole-repo run. Predates this job; not fixed here.
4. **pcm's `--pcm` wrapper has no bats test** in either shell (pcm's suites are off).
5. **podman's start check** costs a `podman machine inspect` on every interactive macOS start.
   Keep it, or move it behind a once-per-boot marker?
6. With oh-my-zsh, a completion `anfs_complete` writes in 20-tools is registered from the next
   shell only (plan 01's question 4, unchanged).
7. core/anfs is not a declared dependency of ppm, pcm, pmm, psm, wsm, varlock, podman or node,
   whose snippets now call `anfs_complete`/`load_conf`. Today core installs as a whole; if a
   package of core can ever be installed without core/anfs, those calls need a guard.

## After review (2026-12-12, with the person)

- Open question 1 (stack/zsh's `30-ui` aliases for bash) is deferred to BACKLOG.
- Open question 2: the aliases' definition-time `$1`/`$@` is gone (tmux `trs`/`trw`, herdr `hri*`,
  podman `pc*`). Expanded when the alias is defined, it was empty at shell start (no change in use)
  and held whatever `zsrc -c <cmd>` passed (the bug). No other alias in the four sources has one.
- Open question 7: ppm, pcm, pmm, podman, psm, varlock and wsm declare `depends: [anfs]`. ppm's
  `extensions.bats` copies core/ppm into a test source, so an empty `anfs` stands in there. ppm
  103/103, anfs `stacks.bats` 26/26 and `system.bats` 8/8 pass.

