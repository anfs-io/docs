---
type: item
id: anfs-bt32
title: "pcm up after pcm build keeps the old container on the old image"
kind: bug
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T04:59:41+08:00"
closed_at: "2026-12-16T07:14:28+08:00"
generated: {by: claude-code, at: "2026-12-16T04:59:41+08:00"}
---

# pcm up after pcm build keeps the old container on the old image

## Spec

Seen 2026-12-16 on mbp2 (the ui after the Tailwind/ruby_ui Gemfile change). `anfs report` could not
file it (gh not logged in here: anfs-xgsl), so it is filed here.

- `pcm build ui` rebuilt `localhost/anfs-ui:dev` with the new gems; `pcm up ui` then started the
  existing `ui_ui_1` again (CreatedAt unchanged, on the old image id), which crash-looped on
  `Bundler::GemNotFound`. Only `pcm down ui`, `podman rm ui_ui_1`, `pcm up ui` used the new image.
- The documented `pcm down ui && podman rmi localhost/anfs-ui:dev && pcm up ui` fails at `rmi` while
  the stopped container holds the image, and the `&&` chain stops: the ui is left down.

Expected: `pcm up` after `pcm build` recreates a service whose container runs an image id other than
its tag's now (compose's `--force-recreate` for that service, or compare `podman inspect` image ids);
`pcm down` leaves nothing that pins the image (or a documented `pcm rebuild <svc>`: build, recreate).
Fix the ui README's rebuild line with it.

## Log

### 2026-12-16

- state: ready → done (claude-code): core f9a1a16: pcm up recreates a container whose image id is not its tag's (--force-recreate); pcm down removes what compose left; the ui README's line is pcm build ui && pcm up ui
