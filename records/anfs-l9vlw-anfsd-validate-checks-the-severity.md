---
type: item
id: anfs-l9vlw
title: "anfsd validate checks the severity extension (event spec 1.4.0); anfsd's emitters set it"
kind: task
state: draft
unit_id: 4oxn1ouk65
created_at: "2026-12-18T14:44:56+08:00"
repo_names: [runtime, kernel]
name: brownie
blocked_by_ids: [anfs-krb5q]
generated: {by: claude-code, at: "2026-12-18T14:44:09+08:00"}
---

# anfsd validate checks the severity extension (event spec 1.4.0); anfsd's emitters set it

## Spec

Found with anfs-krb5q. The event spec 1.4.0 (anfs-io/events b162c70, not tagged) adds the
`severity` extension (`debug`, `info`, `warn`, `error`; rule `severity.value`; absent: derived from
the verb, `failed`/`refused`/`denied` give `error`). core's `anfs_publish` writes it (anfs 0.44.0),
and `anfs events validate` runs `anfsd validate` (v0.6.1), which takes `severity` as an unknown
extension: a value outside the four passes. The conformance example `invalid/severity-bad` is
vendored in core but not in runtime.

- runtime `internal/cloudevent`: rule `severity.value` (as `commitment.value`), the field on
  `Event`; vendor the spec at 1.4.0 into `testdata/spec` (its conformance test then takes
  `severity-bad`); release anfsd, and core/anfsd's `pins.yml` to it.
- anfsd's own emitters set it where they know more than the verb: `container.died` with a non-zero
  `exit` (warn), `container.health` unhealthy (warn), `podman.disconnected` (warn); `run.failed`,
  `approval.failed` are error by the verb already.
- stack's cim: `site.blocked` as warn (`--severity warn`, which needs anfs 0.44.0's anfs_publish: an
  older one refuses the option, so after core is everywhere).

Acceptance: `anfs events validate` on a line with `"severity":"critical"` names `severity.value`;
the Activity summary shows died containers as warnings.

**Needs the person:** tag anfs-io/events v1.4.0 after reading b162c70.
- 2026-12-18: anfs-io/events tagged v1.4.0 (b162c70) by the person's go; no longer waits on the person.
