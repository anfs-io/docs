---
type: item
id: anfs-bdu07
title: "Rename: resource becomes resource definition across anfs (wombat Q10)"
kind: task
state: draft
unit_id: uotja1xh2r
blocked_by_ids: [anfs-imyze]
name: mango
created_at: "2026-12-30T09:57:53+08:00"
generated: {by: claude, at: "2026-12-30T09:57:54+08:00"}
---

# Rename: resource becomes resource definition across anfs (wombat Q10)

wombat (anfs-imyze) Q10 (the person, 2026-12-30): "resource" changes meaning. Today it is a definition in a source (the consumers' glossary: one thing in the catalog, a folder in a source); it becomes *resource definition*, and *resource* is what an organisation keeps a record of in a space's resources/. A sweep through the domain-modeling skill: the glossaries (both), docs, help texts, skills (pcm-containers, pmm-images and others say 'resources'), code identifiers (anfs_meta_resource and others; about 886 mentions in 104 kernel files, plus extensions, sdk, docs), with no aliases (no backward compatibility). After wombat's layout lands.
