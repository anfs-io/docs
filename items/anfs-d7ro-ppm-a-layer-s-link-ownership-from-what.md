---
type: item
id: anfs-d7ro
title: "ppm: a layer's link ownership from what is installed, not only this run's source lists"
kind: bug
state: ready
unit: ppm
created: 2026-12-16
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
