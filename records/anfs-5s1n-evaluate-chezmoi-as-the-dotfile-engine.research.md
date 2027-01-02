---
type: document
kind: research
created_at: "2026-12-16T16:42:18+08:00"
---

# anfs-5s1n research: chezmoi as the dotfile engine ppm wraps (2026-12-16)

The evaluation behind [anfs-5s1n](anfs-5s1n-evaluate-chezmoi-as-the-dotfile-engine.md). Research
and reading only: nothing installed. Sources:

- **chezmoi**: its repo, `github.com/twpayne/chezmoi` at a3c0356 (2026-12-15; latest tag v2.75.0),
  cloned read-only into a scratch directory. Docs are the repo's `assets/chezmoi.io/docs/` (the
  same text as chezmoi.io); code `internal/chezmoi/sourcestate.go`. Paths below are relative to
  the repo. packages.debian.org (2026-12-16) for Debian.
- **ppm**: core's AGENTS.md ("Package Structure", "Linking", "Source Precedence", "Claiming and
  Protecting Files", "Shell Integration"), `packages/ppm/home/.local/lib/ppm/installer.sh`
  (`stow_package`, `_pkg_layer_link`), core 0dd745a (anfs-xe2c) and e15ad74; stack's packages
  (bash, fnox), rjayroach's; records/6uto690puj-ppm.md, records/1pu9rakntj-audit.md lens 3; anfs-6p3i, anfs-41kw, anfs-t6ra,
  anfs-2jhg, anfs-j9p7.
- rcm, yadm, home-manager, dotbot: their docs from memory and rcm's man pages; **[unverified]**
  marks what no primary source confirmed this session.

## 1. What ppm does today, concretely

**ppm no longer uses GNU Stow.** Since `lib/anfs/link.sh` (AGENTS.md, "Linking") ppm, wsm and
install.sh place files with the toolkit's own linker, which writes exactly what `stow
--no-folding` wrote (per-file, relative links), so `stow -D` still undoes one. "Keep stow" below
therefore means "keep link.sh".

- **A package** is `packages/<name>/` with `package.yml` (version, depends, brew/cask/system,
  platforms, links/files, meta, onboard), optional `install.sh` hooks (pre/post install and
  remove, `install_<os>`, upgrade), optional `home/`. Everything under `home/` is linked into
  `$HOME` file by file, relative; `links:` makes a directory one link (every tool's
  `~/.local/lib/<tool>/`, each `~/.local/lib/<tool>.d/<package>/`), restricts a path to
  platforms, or links out of the tree (`{src, dest}`); `files:` copies once and never again
  (yours after that). 19 package.yml files in core, stack and rjayroach use `links:`.
- **One plan, then changes**: every path is classified (`link`, `keep`, `replace`, `skip`,
  `other`: another package's link, `conflict`: a real file) before anything is touched;
  `-f` deletes a link into the sources and moves anything else to
  `~/.local/state/ppm/backup/files/`, restored on remove and implode. `ppm install -n` prints the
  plan and changes nothing; `ppm show` lists each placed path's state (`anfs_link_check`: `ok`,
  `missing`, `wrong`, `in the way`).
- **Sources and priority**: `user.yml` then `system.yml` (core last), one global order
  (anfs-xe2c, core 0dd745a). **An inactive source** (`active: false`) is cloned and updated but a
  bare name passes over it: `ppm install anfs` installs no `lgat/anfs` layer; `lgat/anfs` does.
- **Layering**: a package in several sources is several layers. `ppm install git` installs every
  active layer, highest first, sharing a skip list, so a higher layer's file wins whole (no merge).
  `ppm install stack/git` alone follows the same rule against links already there
  (`_pkg_layer_link`: a lower layer's link is replaced, a higher one's left; anfs-t6ra). A bare
  `depends:` means every layer (anfs-41kw). Example: `rjayroach/anfs` ships `anfs.env` and
  `user.yml` over `core/anfs`'s; `rjayroach/fnox` ships the values file `secrets.toml`.
- **Ownership of a file**: `ppm file claim/add` copy a file into your repo and link it from there;
  `ppm file protect` turns a link into a plain local copy that ppm never touches again (under
  `-f` too); `unprotect` lets the next `-f` relink it.
- **Shell bands**: stack/bash's `.bashrc` and stack/zsh's `.zshrc` source
  `~/.config/{sh,bash,zsh}/<band>/*` band-major (`00-env`, `10-lib`, `20-tools`, `30-ui`,
  `80-user`, `90-local`; ADR anfs-001). Every package contributes a file per band; composition is
  by **directory of many files**, never by editing one shared file. This is what makes per-file
  layering enough: there is almost no file two packages both need to write.
- **Secrets**: by reference, never rendered into files. stack/fnox's `secrets.toml` holds
  `op://`-style references; `fnox_wrap` resolves them for the one command that needs them
  (`meta.fnox.wrap`); "Nothing here exports a secret into an interactive shell" (fnox AGENTS.md).
- **No templating anywhere in ppm**: per-machine difference is `platforms:` (per file or package),
  `<tool>.local.env`, the `90-local` band, and per-organization difference is a source (anfs-j9p7:
  an org VM gets core, stack and that org's source; git identity lives in the org's source).

### The layering bugs, and what they have in common

| Item | What happened | Cause |
| --- | --- | --- |
| anfs-41kw | `ppm install pcm` reinstalled core/anfs alone (a bare dependency), met `anfs.env` linked to rjayroach/anfs, aborted everything | a dependency meant the lowest layer, not every layer |
| anfs-t6ra | rjayroach/anfs installed after core/anfs stopped on core's link ("stowed to a different package") | layers in separate runs had no rule; now `_pkg_layer_link` |
| anfs-2jhg | the own repo dropped off the list once its `user.list` (naming itself `rjayroach`) was linked; `anfs install system` stopped on `anfs.env` | the source's alias changed under the links |
| anfs-6p3i | a VM build wrote `user.list` as a file, then rws/anfs's layer met it as a conflict; step exit 69 | two sources' anfs layers both active, a file written beside links |
| this week | `ppm install -f core/anfs` during the YAML conversion linked `anfs.env` to core's, away from rjayroach's layer (`~/.config/anfs/`'s links show system.yml 16:20, user.yml 16:21, anfs.env 16:22: put back by `ppm install -f rjayroach/anfs`) | `_pkg_layer_link` decides "a higher layer" from `find_package_dirs`, i.e. from the source lists **as read in this run**; while the own list was being swapped rjayroach was not a listed source, so its link was `other`, and `-f` deletes `other` (installer.sh, `stow_package`). Inferred from the code, not reproduced |

Common thread: **which layer owns a path is decided from the lists at run time, not from what
is installed.** When the lists and the links disagree (an alias change, a list mid-conversion, an
inactive source), a link is misclassified. That is ppm's resolution model, not its file placement:
any engine fed the same resolution inherits it.

## 2. chezmoi's model

- **Source state → target state → destination.** One source directory (default
  `~/.local/share/chezmoi`, `-S/--source`), one destination (`$HOME`, `--destination`). Metadata
  lives in file names: `dot_`, `private_`, `executable_`, `readonly_`, `empty_`, `create_`,
  `modify_`, `remove_`, `exact_`, `symlink_`, `run_[once_|onchange_][before_|after_]`, `.tmpl`
  (`reference/source-state-attributes.md`). **"chezmoi ignores all files and directories in the
  source directory that begin with a `.`"** (same page), except `.chezmoi*`.
- **Copies by default.** "chezmoi generates the dotfile as a regular file in its final location"
  (`faq/design.md`, "Why doesn't chezmoi use symlinks like GNU Stow?"). Live edits need `chezmoi
  edit --watch` or `chezmoi re-add`.
- **Symlink mode** (`mode = "symlink"`, `--mode symlink`): "chezmoi replaces targets with symlinks
  to the source directory if the target is a regular file and is not encrypted, executable,
  private, or a template"; "Symlinks cannot be used for entire directories" (`faq/design.md`,
  "limitations of chezmoi's symlink mode"). The link is absolute, to `sourceDir/<source rel
  path>` (`sourcestate.go:2032-2040`). Symlinks *in* the source directory are followed when read
  (`sourcestate.go:1094`, "Follow symlinks in the source directory").
- **Templates**: Go `text/template` + sprig, data from `.chezmoidata.*`, the config's `[data]`,
  and `.chezmoi.os/.arch/.hostname`; `.chezmoiignore` (itself a template) drops whole files per
  machine; `.chezmoitemplates/` for shared fragments.
- **Scripts**: `run_` files run on apply (`once_`, `onchange_` keyed by content hash, kept in its
  state); `modify_` scripts rewrite an existing file from stdin (for a file another program also
  writes).
- **Externals** (`.chezmoiexternal.<fmt>`): `file`, `archive`, `archive-file`, `git-repo` entries
  pulled into the **target** ("`git clone $URL $TARGET_NAME`"), not into the source state; an
  archive's contents become source entries with attributes from the entry, never another repo's
  own attributes or templates.
- **Secrets**: age/gpg `encrypted_` files; 16 password managers (and a custom command) as template functions, 1Password
  via `op` (`onepasswordRead "op://..."`, `onepassword`, `onepasswordDocument`; modes for account,
  service account, Connect). The secret is **rendered into the target file** at apply.
- **Inspection**: `diff`, `status` (git-status columns, text only), `verify` (exit 0/1 only),
  `managed --format json`, `dump --format json` (the computed target state), `data --format json`,
  `state dump`. `apply` prompts when a target "has changed since chezmoi last wrote it"
  (`internal/cmd/config.go:1202`) unless `--force`; `--no-tty` reads prompts from stdin.
- **Leaving**: `forget`/`unmanage` stop managing and leave the target; `purge` removes chezmoi's
  config, state and source "but leave[s] the target state intact"; `destroy` deletes target and
  source. Removing a target needs `remove_`, `.chezmoiremove` or an `exact_` directory.
- **State**: one boltdb, `persistentState`, default `~/.config/chezmoi/chezmoistate.boltdb`
  (a CONFIG directory: ppm would pass `--persistent-state` and `--config` into STATE).
- **Distribution**: one Go binary. Homebrew (macOS and Linux), mise (`mise use chezmoi@`),
  release `.deb`s for amd64 and arm64. **Debian**: only forky (2.74.1) and sid (2.75.0), not
  trixie (packages.debian.org, 2026-12-16), so Debian 13 hosts and images take it from brew, mise
  or a pinned `.deb`.

## 3. The layering question: can chezmoi compose core < stack < org < user, per package?

**Not natively, by design.** `faq/design.md`, "Can chezmoi support multiple sources or multiple
source states?": "chezmoi instead makes the opinionated choice to use a single source of truth,
i.e. a single branch in a single git repo." It offers three workarounds; each, against ppm:

| Option | What it is | Against ppm's layering |
| --- | --- | --- |
| `--source`/`--config` per invocation | one chezmoi per source, applied in turn to the same `$HOME` | **Fails.** No priority: the later apply wins, and the earlier instance then sees its file "changed since chezmoi last wrote it" (prompt, or `--force` flips it back): a ping-pong, and each instance's `verify`/`diff` reports the other's files as drift. Also a package's `home/` is invisible as a source (every entry starts with `.`) |
| externals | pull archives or git repos into the target | **Fails.** They land in the target, not as a layer of the source; no per-file override of a lower source |
| a generated merged source (the FAQ's `cp -r` loop) | ppm resolves the layers (as it does now) and writes one source dir, then `chezmoi apply --source <it>` | **Works, but ppm does the layering.** ppm already computes exactly this (the shared skip list). The generator also has to translate names (`.config` → `dot_config`, `executable_` for +x, `literal_` for names that look like attributes) |

So in every working shape **the layering stays ppm's**, and chezmoi becomes the writer of a
directory ppm computed. Within the merged-source shape, two sub-shapes:

- **Copies (chezmoi's default)**: live editing is gone. Today an edit in
  `~/.config/sh/20-tools/x.sh` is an edit in the source checkout (`git diff` shows it); with copies
  it is drift until `chezmoi re-add` (and re-add writes into the *merged* dir, which ppm would have
  to map back to the right layer's `home/`: that is `ppm file claim`'s job, reinvented).
- **Symlink mode over a symlink farm** (`merged/dot_config/sh/... -> <source>/packages/<p>/home/.config/sh/...`):
  chezmoi follows source symlinks when reading and links the target to the merged path, so an edit
  still reaches the checkout through two links (absolute, into a generated cache directory, where
  ppm's are relative into the source). But **executables (39 files in core, stack and rjayroach:
  every `~/.local/bin/<tool>`) and every directory link (`~/.local/lib/<tool>/`, the `.d/`
  extensions) cannot be symlinks**; the generator would have to emit them as `symlink_` entries
  whose content is the target path. At that point chezmoi is managing symlinks ppm computed, which
  is what `anfs_link_apply` already does, minus ppm's plan classes (`other`, the backup of what is
  in the way, protected paths).

## 4. What ppm would delegate, and what stays ppm's

| Concern | Delegable to chezmoi? | Notes |
| --- | --- | --- |
| File placement | yes, in the merged-source shape | after ppm has resolved layers, platforms, protected paths and claims |
| diff / verify | partly | `verify` is exit 0/1 only, `status` is text; no JSON for either. ppm already has a per-path state (`anfs_link_check`, `ppm show`'s Placed) in `--json` |
| Per-host templating | yes, chezmoi's real strength | ppm has none and has not needed it (section 1). New capability, not a replacement |
| Editing a file another program owns | yes (`modify_`) | today's XDG exceptions: stack/ssh's `Include` line in `~/.ssh/config`, firstmate's trust entry in `~/.claude.json` |
| Secrets | **no** | chezmoi renders a secret into a file on disk; anfs's model (fnox, ADR anfs-001 §4) is never to. Using its 1Password functions would be a step backwards |
| Packages, `depends:`, brew/cask/system/mise installs, install hooks, upgrade, callbacks, categories, onboard | stays ppm's | chezmoi's `run_` scripts are not a package manager: no dependency order, no remove |
| Layering, sources, inactive sources | stays ppm's | section 3 |
| `ppm file claim/add/protect/reset` | stays ppm's | chezmoi's `add` writes into one source; `protect` has no equivalent (closest: `.chezmoiignore`) |
| Remove, implode | stays ppm's | chezmoi never deletes a target it stops managing; ppm's trackers and backups would still decide what goes |

## 5. Fit with anfs's goals

- **macOS + Debian, arm64**: binary fine everywhere (brew, mise, `.deb` for arm64); not in Debian
  stable. One more pinned tool in `install.sh`'s irreducible set (beside yq, mise), in every
  `pmm` image's `anfs` step, and on the Raspberry Pis.
- **Agents driving it**: workable (`--force`, `--no-tty`, `--keep-going`, `managed/dump --format
  json`), but the questions an agent asks ("what would change", "what is wrong") are `status` and
  `verify`, which have no JSON. ppm's `-n` plan and `--json` lists are already the agent surface
  (AGENTS.md, "Lists and --json"); chezmoi output would have to be translated into them.
- **Org VMs (anfs-j9p7)**: a guest gets core, stack and one org source; that is a resolution
  decision ppm/anfs make. chezmoi adds nothing there, and its per-machine templates are not needed
  when the org's identity is the org's source.
- **Inactive sources**: a resolution rule; chezmoi has no notion of it. Fine in the merged shape
  (ppm leaves inactive layers out), irrelevant otherwise.
- **implode/uninstall**: worse. chezmoi's `purge` leaves every target; ppm would keep its trackers
  and remove targets itself, then purge chezmoi's state. Two records of one fact.
- **The XDG rule**: chezmoi's config and boltdb default to `~/.config/chezmoi/`; a wrapper must
  pass `--config` and `--persistent-state` to keep state in STATE.

## 6. Costs

- **Migration**: every `home/` tree (457 files in core, stack and rjayroach alone, plus anfs-dev,
  lgat, cnfs, rws...) either renamed into chezmoi's attribute names (`dot_`, `executable_`;
  breaks `ppm file claim`, `anfs_link_owner`, every doc and test that names a `home/` path), or
  left as is behind a generator that translates (cheaper, but then nobody can run `chezmoi`
  against a source directly, and chezmoi's own `add`/`re-add`/`edit` write into the generated dir).
- **Links today vs copies**: with copies, the edit-in-place loop the whole project runs on (edit
  under `~/.config`, see it in `git status` of the source, commit) is gone; with symlink mode,
  executables and directories still need the `symlink_` workaround.
- **What breaks**: `stow -D` compatibility; the link classes ppm's plan relies on (`other` vs
  `conflict`, the backup and its restore); `anfs_link_owner` (implode's sweep) for links into a
  generated directory; ppm's `-n` would need chezmoi's `diff`/`status` folded into its plan.
- **Two mental models**: a package author would need both ppm's (package.yml, `home/`, layers)
  and chezmoi's (attributes, templates, its state and prompts), and a bug would live in either.
  records/1pu9rakntj-audit.md lens 3 asks "which tools should be a thin layer over something else": for ppm's
  file placement the thin thing is chezmoi's *applier*, and the thick part (resolution) does not
  move.

## 7. Alternatives, a line each

- **Keep link.sh (the status quo; not stow since link.sh)**: already stow-compatible, has the plan,
  the backups, directory links, JSON states. Fix its edge: decide a link's layer from the trackers
  (what is installed), not only from the lists read in this run, so `-f` never deletes another
  layer's link because a list changed (section 1's last row).
- **yadm**: `$HOME` is the git work tree; alternates by `##os,host` suffix, templates, encryption.
  One repo by design; no layering, no packages. No.
- **home-manager**: the only one that composes several sources (Nix module merging, priorities
  `mkDefault`/`mkForce`) and rolls back. Costs Nix on every host, links into the read-only
  `/nix/store` (no live edits back to the repo), a third language. No.
- **dotbot**: a YAML `link:` list per repo, run per repo; several configs just run in turn, no
  priority. Python. Smaller than link.sh and does less. No.
- **rcm** (thoughtbot): the closest model: several dotfiles directories (`rcup -d` repeatable,
  `DOTFILES_DIRS`), `tag-*` and `host-*` directories, symlinks by default, shell scripts, in
  Debian and brew. Its precedence between directories is not stated in `rcup(1)` or `lsrc(1)`
  **[unverified]**, and it has no packages or dependencies. Worth knowing; no reason to switch.

## 8. Verdict

**Don't adopt chezmoi as ppm's engine.** Its central design choice (one source of truth) is the
opposite of anfs's (sources layered by priority), it says so itself, and every working way around
it leaves the layering in ppm and makes chezmoi a writer of what ppm computed, at the price of
copies (or symlinks with exceptions for every executable and directory link), a second state
database, a name translation, a binary not in Debian stable, and a secrets model anfs rejected.
What chezmoi does that ppm cannot (per-host templates, `modify_` edits of a shared file) has no
current demand, and when it has, is small enough to add to ppm as a declared key.

**Take the ideas, not the tool**: a whole-host `ppm check` (chezmoi's `verify`, from
`anfs_link_check`, exit code and `--json`); a layer's ownership from the trackers; and, when a
first per-host file appears, a `templates:` key rendered to copies (with `chezmoi
execute-template` as one candidate renderer then, as a tool and not an engine).
