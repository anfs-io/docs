---
plan: shell-frameworks/02-portable
job: portable
date: 2026-12-12
summary: (written at the end)
---

# Log: shell-frameworks/02-portable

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
| stack/nvim | `zsh/20-tools/nvim.zsh` | 80 | splits | `EDITOR`, `nconf`, `vi`, `vid`, `vif` → `sh/20-tools/nvim.sh`. `viall` stays: `emulate -L zsh`, `./**/${~pat}(D.N)`, `${files:#…}` |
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
