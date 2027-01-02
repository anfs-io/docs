---
type: item
id: anfs-d7ro
title: "ppm: a layer's link ownership from what is installed, not only this run's source lists"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T16:48:40+08:00"
closed_at: "2026-12-16T17:44:26+08:00"
generated: {by: claude-code, at: "2026-12-16T16:48:38+08:00"}
---

# ppm: a layer's link ownership from what is installed, not only this run's source lists

From anfs-5s1n (idea 1). `_pkg_layer_link` decides a link's owner from `find_package_dirs`, the
source lists read in this run. During the YAML conversion (anfs-xe2c) rjayroach was briefly no
listed source, so `ppm install -f core/anfs` saw rjayroach/anfs's anfs.env link as another
package's and replaced it (inferred from installer.sh, not reproduced). Decide ownership from the
trackers (what is installed) as well, so `-f` can never delete a higher layer's link. Same class as
anfs-41kw, anfs-t6ra, anfs-2jhg, anfs-6p3i: check them together.

**Log:** 2026-12-16, bp1 (anfs-jw4h): the same class in install.sh. A second `install.sh
--repo <rws>` after a successful one aborts: it links core/anfs (as a stow-like layer) before the
repo step, and ~/.config/anfs/anfs.env already links to rws/anfs ("existing target is stowed to a
different package ... All operations aborted"). install.sh must recognise a higher layer's link of
an installed package as legitimate, as `ppm install` should (this item), so a rerun of the
installer is idempotent. Workaround: move the anfs.env link aside and rerun.

## Log

### 2026-12-16

- state: ready → done (claude-code)
Fixed in core@87e6145 (ppm 0.12.3; anfs 0.37.1 with core@acde068). Root cause: `_pkg_layer_link`
ordered layers only by `find_package_dirs` (the lists read this run) and needed
`PPM_CURRENT_PACKAGE`, which install.sh's `stow_base` never set; a layer the lists did not place
was "another package", so `-f` deleted its link and the bootstrap aborted on it. Now, when the
lists do not place the owning layer, its tracker decides: a layer whose tracker holds the path
owns the link and keeps it, `-f` or not (`ppm install -n` says `skip ... installed (its source is
not listed now)`); `stow_base` installs as `core/<pkg>`. A link whose layer has no tracker is
still another package's (`-f` removes it).

Same run's install.sh warnings (bp1): a rerun of `--repo` with the repo already listed under its
own alias (rws's user.yml, linked) got `user` from `gitsrc_add_own`, which matched the URL only
exactly and then found no clone at sources/user: hence "lists no source for the repo itself" and,
from `install_repo`, "user.yml stays a plain file". `gitsrc_add_own` now finds the repo in the
list in any URL form (`gitsrc_url_norm`) and uses that alias; the no-anfs-package warning (install.sh
and `anfs onboard`) says whether user.yml is a link.

Related: anfs-t6ra is this rule's first half (layers across runs, ordered by the lists): its gap,
not a separate cause; anfs-2jhg's `gitsrc_add_own` is where the wrong warnings came from (its
rerun case). anfs-41kw (bare dependency resolution) and anfs-6p3i (pmm writing user.list) are other
causes. All four were done already; none reopened.

Tests (temp HOME): ppm layered-deps.bats (20, two new: a higher layer installed and unlisted
keeps its link under -f; no tracker, -f removes it), anfs install-sources.bats (10: `install.sh
--script-only` rerun over an installed rws/anfs anfs.env exits 0, link unchanged; install_repo's
warning), sources.bats (37: own repo rerun, URL forms), plan.bats, onboard.bats (one failure that
predates this, anfs-2su7).
