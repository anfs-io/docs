---
type: item
id: anfs-5s1n
title: "Evaluate chezmoi as the dotfile engine ppm wraps"
kind: plan
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T16:37:11+08:00"
closed_at: "2026-12-16T16:48:39+08:00"
generated: {by: claude-code, at: "2026-12-16T16:37:10+08:00"}
---

# Evaluate chezmoi as the dotfile engine ppm wraps

## Spec

The person, 2026-12-16: evaluate chezmoi as a tool ppm could wrap, now, while core is being
refactored (sources as YAML, inactive sources, organization VMs: anfs-xe2c, anfs-j9p7). Raised
before in records/1pu9rakntj-audit.md's review 3 ("why not what exists": chezmoi among the established tools;
which anfs tools should be a thin layer over something else). An evaluation, then the person's
decision; no change yet.

## Plan

Findings with sources: [anfs-5s1n-evaluate-chezmoi-as-the-dotfile-engine.research.md](anfs-5s1n-evaluate-chezmoi-as-the-dotfile-engine.research.md)
(chezmoi at a3c0356, v2.75.0, read from its repo; nothing installed).

**Recommendation: don't adopt chezmoi as ppm's engine; take three of its ideas.** chezmoi is one
source of truth by design (its FAQ, "Can chezmoi support multiple sources"); anfs is sources
layered by priority. Of its three workarounds, one chezmoi per source fights itself (no priority;
each instance sees the other's files as drift) and externals land in the target, not as layers.
Only a source ppm generates from the resolved layers works, so **the layering stays ppm's** and
chezmoi becomes a writer of what ppm computed. Its default is copies (the edit-in-place loop goes);
its symlink mode cannot link executables (every `~/.local/bin/<tool>`) or directories (every
`~/.local/lib/<tool>/`). It ignores source entries starting with `.`, so a `home/` tree needs a
name translation. It has no uninstall (`purge` leaves the targets), no JSON for `status` or
`verify`, keeps a second state database, and is not in Debian stable. Its 1Password support renders
secrets into files, which fnox's model rules out. What it does that ppm cannot, per-host templates
and `modify_` edits of a shared file, has no demand today. Note: ppm has not used GNU Stow since
`lib/anfs/link.sh`; "the status quo" is link.sh.

**If adopted anyway, the wrap** (for the record): ppm resolves layers, platforms, protected and
claimed paths as now; writes a merged source under `$XDG_CACHE_HOME/ppm/chezmoi/` as a symlink farm
into each winning layer's `home/` (`.x` → `dot_x`; executables and directory links as `symlink_`
entries holding the target); runs `chezmoi apply --mode symlink --source <it> --config <generated>
--persistent-state $XDG_STATE_HOME/ppm/chezmoi.boltdb --force --no-tty` on the package's targets;
folds `chezmoi diff` into `ppm install -n`; keeps trackers, backups, remove and implode itself
(chezmoi never deletes a target); adds `templates:` as `.tmpl` entries. chezmoi from mise, pinned.

**The ideas to take instead**, each a small item if the person agrees:

1. A layer's ownership from the trackers, not only from the lists read in this run. The anfs.env
   relink during the YAML conversion: `_pkg_layer_link` asks `find_package_dirs`, so while the own
   list was swapped rjayroach was no listed source, its link was `other`, and `-f` deleted it
   (inferred from installer.sh, not reproduced). The same class as anfs-41kw, t6ra, 2jhg, 6p3i.
2. `ppm check [pkg...] [--json]`: chezmoi's `verify` for the whole host from `anfs_link_check`,
   exit 1 when anything is `missing`, `wrong` or `in the way`.
3. When the first per-host file appears: a `templates:` key rendered to copies (a renderer such as
   `chezmoi execute-template` is a candidate then, as a tool, not an engine).

**Spike to falsify the riskiest assumption** (that a generated source in symlink mode reproduces
today's links): in a temp `HOME` on a VM, `mise exec chezmoi@2.75.0 --`, a merged symlink-farm
source for core/anfs + rjayroach/anfs (a layer), core/ppm (executables, a directory link) and
stack/bash (bands). Pass: after apply, `anfs_link_check` says `ok` for every path ppm would link,
an edit through `~/.config/anfs/anfs.env` lands in rjayroach's checkout, `chezmoi verify` exits 0,
and removing a layer then re-applying leaves no stale link. Expected to fail on executables and
`~/.local/lib/anfs/` unless emitted as `symlink_`, which is the finding that chezmoi then adds
nothing over link.sh. About an hour; nothing on the host.

Questions (answered below):

1. The verdict: don't adopt chezmoi as the engine, keep link.sh? Recommendation: yes, and close
   this item (`state: done`), with lens 3 of records/1pu9rakntj-audit.md answered for ppm's dotfiles.
2. Run the spike anyway? Recommendation: no; run it only if question 4's answer is yes and
   chezmoi is the renderer considered.
3. Open items for idea 1 (layer ownership from the trackers) and idea 2 (`ppm check`)?
   Recommendation: yes for 1 (a bug: `-f` can delete a higher layer's link), yes for 2 (cheap;
   agents and anfs-ui get a host-wide drift answer).
4. Is there a file today that must differ per host and that `platforms:`, `<tool>.local.env`, the
   `90-local` band or an org's source cannot express? Recommendation: no until one is named; then
   `templates:` in ppm, its renderer chosen then.

**Decided:** (the person, 2026-12-16) all four recommendations: chezmoi is not adopted as ppm's
engine, link.sh stays (lens 3 of records/1pu9rakntj-audit.md answered for ppm's dotfiles); no spike; ideas 1
and 2 opened as anfs-d7ro and anfs-f1sx; per-host templates only when a file needs one, its renderer chosen
then.

## Log

### 2026-12-16

- state: draft → done (claude-code)
