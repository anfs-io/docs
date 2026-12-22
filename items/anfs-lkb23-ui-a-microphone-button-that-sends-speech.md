---
type: item
id: anfs-lkb23
title: "UI: a microphone button that sends speech to a transcription model (Mac and iPhone)"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T02:57:32+08:00"}
---

# UI: a microphone button that sends speech to a transcription model (Mac and iPhone)

The person's idea (2026-12-23): a microphone button in the ui, on the Mac and the iPhone, for long
free-form answers (the onboarding wizard's "what is this organisation about", chat with an
agent). Not the phone's own dictation: the audio goes to a transcription model, ideally one run
locally (recent models are fast and accurate enough to run on this machine). The research on which
model is a separate item (attached below once done).
Open: where the model runs (this Mac, a pcm container, a node on the tailnet); the browser's
microphone needs a secure context (the tailnet's https serves it); audio kept or discarded after
transcription (discarded by default).
Related: anfs-5993 (the wizard), anfs-aa3l4.
The model research: anfs-cpklj (Parakeet v3 on Sapphire beside oMLX, in a pcm container, a hosted fallback).
