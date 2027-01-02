---
type: item
id: anfs-vkjrc
title: "oMLX models declared, not handwritten: the package applies a model list; the ui shows them"
kind: idea
state: draft
tags: [christmas-2026]
name: elbow
created_at: "2026-12-23T03:00:39+08:00"
generated: {by: claude-code, at: "2026-12-23T03:00:39+08:00"}
---

# oMLX models declared, not handwritten: the package applies a model list; the ui shows them

The person's idea (2026-12-23), as Claude summarised it back:

oMLX (extensions/packages/omlx) runs on the Mac itself, and must: MLX needs the Mac's GPU through
Metal, which no VM or container on macOS reaches. Sapphire (the person's other Apple Silicon Mac
on the tailnet) would run it, serving models (among them the transcription model: anfs-lkb23)
to the ui and agents over the tailnet.

Like psm with `npx skills`: oMLX's own model search stays the way to find a model suited to the
machine (not reinvented). What is automated is the configuration: which models oMLX runs is
declared (a list the package applies, as space.yml declares skills and `wsm skill install`
installs them), not handwritten in oMLX's config.

In the ui, the System section (this host, /admin): oMLX's state, the models it runs, its endpoint;
and a federated host's (Sapphire's) the same, once federation is in (anfs-tbur1).

Open: where the list is declared (machine.yml, the package's settings, a file per host); whether
oMLX's config file or its API is what the package writes (the research item will say); models
pulled at install or on first use; CLI first (e.g. `omlx models` / an anfs tool), then the ui.
Related: anfs-lkb23 (the microphone), anfs-bk802 (psm search, the same pattern), anfs-0qri9.
