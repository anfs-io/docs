---
type: item
id: anfs-922ps
title: "agm __mirror fails every minute on a host without the bus, and looks only in ~/.local/lib"
kind: bug
state: done
unit_id: docs-cleanup
name: gingham
created_at: "2027-01-01T14:58:00+08:00"
closed_at: "2027-01-01T15:47:58+08:00"
generated: {by: claude, at: "2027-01-01T14:58:01+08:00"}
---

# agm __mirror fails every minute on a host without the bus, and looks only in ~/.local/lib

Seen on Cherry (clean macOS, new user, `install.sh --dev`, 2027-01-01): anfs.log has `agm __mirror` failing about once a minute, exit 69: "error: no ~/.local/lib/anfs.d/nats/kv.sh: the bus (anfs/nats) is not installed here". anfs/nats is not installed on Cherry (kv.sh exists only in the kernel's source). So:
- a host with no bus gets an error in its log every minute from agm's watch (io.anfs.agm-watch): with no bus, __mirror should have nothing to do and say so once, or the watch should not start it;
- the lookup names ~/.local/lib only: under a package root (ANFS_PACKAGE_ROOT) it would miss an installed anfs/nats as anfs-20z3d's hooks did.

## Log

### 2027-01-01

- state: draft → done (claude): fixed, gingham-fix merged
- fixed: job gingham-fix, kernel (agm's watch waits for the bus, says it once; by hand still 69); the kv.sh lookup already finds the package root's (32c83e3c); agm.bats anfs-922ps and __watch 3/3, the fix suite 0 new names
