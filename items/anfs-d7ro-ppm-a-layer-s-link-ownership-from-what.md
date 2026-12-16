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
