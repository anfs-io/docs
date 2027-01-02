---
type: item
id: anfs-cs1r
title: "pcm: an allowed mount a dependency makes fails validate before the dependency is installed"
kind: bug
state: done
closed_at: "2026-12-16T22:13:33+08:00"
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T22:13:33+08:00"
generated: {by: claude-code, at: "2026-12-16T22:10:54+08:00"}
---

# pcm: an allowed mount a dependency makes fails validate before the dependency is installed

## Spec

Found by anfs-khyn's lifecycle run 4 (upgrade from 2026-11-29's core): `pcm: core/ui:
services.ui.volumes /run/secrets/anfs-bus-reader: allowed mount
${HOME}/.local/state/nats/users/reader does not exist`, validated before core/nats (which makes
the reader password) was installed. A mount whose source a package of the container's `depends:`
makes must not fail validate before that package is installed.

## Log

### 2026-12-16

- Fixed in core@7c70278 (pcm 0.16.2). `up`/`run` already install depends: before validating
  (ensure_packages); a validate without them (`pcm validate`, an upgrade's) now takes a missing
  allowed mount of a service whose depends: are not all installed as a warning naming them ("does
  not exist yet: it depends on nats, not installed (pcm up ui installs them first)"); with them all
  installed it is still an error ("ppm install -r nats"); with no depends: an error as before.
  Which step of run 4 ran the validate was not in the report (no log here); if it was old core's
  own pcm (before depends:, 45d2316), the lifecycle should class it as old core's. Tests:
  packages.bats 11/11 (the case failed before), validate.bats and up.bats pass.
- state: ready → done
