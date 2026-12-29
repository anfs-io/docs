---
type: item
id: anfs-lm04
title: "ui plugins in a shipped image: versions, styles, remote hosts"
kind: task
state: draft
unit_id: toolkit-api
name: frost
created_at: "2026-12-16T04:28:25+08:00"
generated: {by: claude-code, at: "2026-12-16T04:28:25+08:00"}
---

# ui plugins in a shipped image: versions, styles, remote hosts

## Spec

The person asked (2026-12-16) whether plugins-in-packages, mounted from the host, will trip us when
the ui ships as an image. Mostly not: pcm mounts each installed plugin at run time
(`/plugins/<source>/<package>`, read-only), whichever image runs; plugins bring no gems, and their
assets are served from the mount. What to settle before release:

1. **Styles:** Tailwind generates only the classes it scans; a CSS built at image build misses
   plugins mounted later. The release target runs the Tailwind build at container start over /app
   and /plugins (the standalone binary stays in the image). (Sent to the agent adopting Tailwind.)
2. **Versions:** a plugin from a newer package on an older ui image (or the reverse) can call API
   the image lacks. A plugin declares the plugin API it needs (`meta.ui: {plugin: ui, api: 1}`);
   the ui refuses an unsupported one with a clear line on the Overview (as a failed load is today),
   and its version is bumped only on breaking changes.
3. **Ruby dependencies:** keep "plugins bring no gems"; a plugin that needs one asks for it in the
   ui's Gemfile (a core change), so the image has it.
4. **A ui on another host** (RWS, a hub showing every host's ui) has no host packages to mount:
   later, a derived image with plugins baked in (`pcm build` with plugins copied), or the ui fetching
   plugins from a source. Not needed while the ui runs where its packages are installed.
