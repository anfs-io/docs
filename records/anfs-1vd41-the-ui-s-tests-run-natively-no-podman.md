---
type: item
id: anfs-1vd41
title: "The ui's tests run natively: no podman image for a ui that runs natively"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: angle
created_at: "2026-12-27T05:33:35+08:00"
generated: {by: claude-code, at: "2026-12-27T05:33:27+08:00"}
---

# The ui's tests run natively: no podman image for a ui that runs natively

The ui runs natively (io.anfs.ui, `anfs ui`), the container way on hold (anfs-jkutx), yet its
tests and the ui-kit's still run only in the `anfs-ui:dev` podman image: the native bundle has no
test gems. That image carries an old SDK, which is where the ui-kit's known 4 failures and 1 error
come from (milestone's landing and anfs-jkutx both saw them; they pass nowhere).

To do: a native test path for `containers/ui`, its plugins and the ui-kit (the test group in the
native bundle, or a `anfs ui test` command), documented in kernel AGENTS.md's Testing in place of
the image; then the image's role decided (kept for the container way, or retired with it).
