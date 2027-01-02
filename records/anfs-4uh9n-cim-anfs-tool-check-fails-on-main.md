---
type: item
id: anfs-4uh9n
title: "cim: anfs tool check fails on main (undocumented settings, help too long and wide)"
kind: bug
state: done
unit_id: mgjj62c0y0
created_at: "2026-12-19T16:56:20+08:00"
closed_at: "2026-12-22T06:00:30+08:00"
generated: {by: claude-code, at: "2026-12-19T16:55:22+08:00"}
---

# cim: anfs tool check fails on main (undocumented settings, help too long and wide)

Found while building anfs-jc8v3 (2026-12-19). `pcm run cim -- packages/cloud-infrastructure-manager/tests/linux/run check`
in cim's Linux bench, on stack main at 0c54337 (before cim 0.14.0), fails three checks:

- `cim settings`: undocumented `CIM_ROUTER_CLOUDINIT_WAIT`, `CIM_SSH_OPTS` (add them to
  `home/.config/cim/cim.env`'s list)
- `cim command-help`: `site new --help` 63/60 lines, `device define --help` 63/60
- `cim help-width`: `site new --help` 96 columns, wider than 80

None is from anfs-jc8v3 (it added `CIM_MASK`, documented in cim.env).

## Log

### 2026-12-22

- state: ready → done (claude-code): stack 48bbe28 (cim 0.14.4): Linux bench run check all ok; 19 related bats pass
