---
type: item
id: anfs-1z1y
title: "ppm: `remove` does nothing when the package's directory is gone from its source"
kind: bug
state: draft
unit_id: 6uto690puj
name: charcoal
created_at: "2026-12-12T14:00:00+08:00"
---

# ppm: `remove` does nothing when the package's directory is gone from its source

**ppm: `remove` does nothing when the package's directory is gone from its source** (2026-12-12,
to file with `anfs report --package core/ppm`). secrets/03 deleted rjayroach's nvim and pi layers;
`ppm remove -y rjayroach/nvim rjayroach/pi` printed "About to remove: …", exited 0, and left the
trackers and the links (`~/.config/fnox/nvim.toml`, `pi.toml`, dangling). Workaround used: put the
directories back from git, `ppm remove`, delete them again. Expected: remove works from the
tracker's `files:` alone (it lists every link), or says why it can't and exits non-zero.
