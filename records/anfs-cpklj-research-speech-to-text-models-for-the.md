---
type: item
id: anfs-cpklj
title: "Research: speech-to-text models for the ui's microphone (Sapphire, a pcm container, hosted)"
kind: idea
state: draft
name: nutshell
created_at: "2026-12-23T03:03:45+08:00"
generated: {by: claude-code, at: "2026-12-23T03:02:08+08:00"}
---

# Research: speech-to-text models for the ui's microphone (Sapphire, a pcm container, hosted)

For anfs-lkb23 (a microphone button in the ui): which speech-to-text model turns several minutes
of rambling, technical speech (anfs, pcm, NATS, Tailscale, GlitchTip) into text for an agent, run
locally if possible. Researched on the web 2026-12-23; nothing was installed or benchmarked here,
so every speed below is someone else's measurement on someone else's machine.

## Verdict

Parakeet TDT 0.6B v3 for all local cases: the fastest accurate model by a wide margin, small (about
0.5-0.6 GB of memory), punctuated and cased, CC BY 4.0, long-form capable, and it has an MLX port
for Sapphire and an int8 ONNX export for a CPU-only container. Its weakness is the one that matters
here: no prompt or custom vocabulary, so anfs, pcm and GlitchTip come out misspelled. Fix that in
a second pass (a glossary, then optionally the oMLX LLM already on Sapphire), or switch to a model
that takes context (Qwen3-ASR 1.7B, VibeVoice-ASR, Nemotron 3.5 Transcribe) if the pass is not
enough. Every option below speaks OpenAI's `POST /v1/audio/transcriptions`, so the ui calls one
URL and the host (Sapphire, a container, a hosted fallback) is a setting.

## The models

WER is the Hugging Face Open ASR Leaderboard's English short-form average unless marked; RTFx is
audio seconds per compute second (higher is faster); RTF is its inverse.

| Model | Licence | Size | Languages | WER | Long-form | Speed | Vocabulary | Local runtimes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| NVIDIA Parakeet TDT 0.6B v3 (2025) | CC BY 4.0 | 0.6B, ~0.5 GB RAM | 25 European | 6.32 | 24 min full attention, 3 h local attention; 9.21 on a 25-min test, 15.57 Rev16 | 127x real time on an M5 Air (1 h in 28 s); RTF 0.010 on M1, 0.036 on x86 CPU, 1 thread, int8 | none in MLX/ONNX | parakeet-mlx, FluidAudio (Core ML), sherpa-onnx / onnx-asr (CPU), NeMo |
| Cohere Transcribe 2 / Nano (Dec 2026) | Apache 2.0 | 2B / 450M | 14 (incl. zh, ja, ko, ar) | 4.39 / 5.22 | long-form English 7.77 / 8.20 (6 sets); Nano 14.76 Rev16 | Nano 36x real time on M5 Air | none (no keywords, no prompt) | mlx-audio, Core ML, GGUF (Nano); vLLM |
| Qwen3-ASR 1.7B / 0.6B (Jan 2026) | Apache 2.0 | 1.7B / 0.6B | 30 + 22 Chinese dialects | 5.40-6.14 (snapshot-dependent) | 20 min per input | not measured on a Mac | context in the system prompt (order-sensitive) | mlx-qwen3-asr (OpenAI server), mlx-audio, vLLM (`qwen-asr-serve`), vllm-metal |
| NVIDIA Nemotron 3.5 Transcribe (Oct 2026) | OpenMDW-1.1 | 30B MoE, ~4B active | 40 | 4.71 | 1 h, speaker-attributed; no long-form WER | GPU numbers only | entity list (6x fewer entity errors on ContextASR) | vLLM, NeMo, GGUF; served by oMLX (no public MLX conversion found) |
| Microsoft VibeVoice-ASR (2026) | MIT | 7B | 50+ | not on the board | 60 min single pass, speakers and timestamps | not measured | hotwords | mlx-audio (`mlx-community/VibeVoice-ASR-4bit`), Transformers; served by oMLX |
| Whisper large-v3-turbo (2024) | MIT | 0.8B, ~0.7 GB | 99 | ~7.4 (large-v3) | best open model on the long-form track (large-v3, 6.43) | 1 h in 3 min 28 s on M5 Air (RTF 0.058) | `initial_prompt` (224 tokens) | whisper.cpp (Metal), mlx-whisper, faster-whisper (CPU), WhisperKit |
| NVIDIA Nemotron 3.5 ASR streaming 0.6B (Jun 2026) | NVIDIA Open Model | 0.6B | 40 locales | FLEURS only | streaming | 112x claimed (MLX port) | none | nemotron-asr-mlx, GGUF |
| Kyutai STT 2.6B / 1B (2025) | CC BY 4.0 | 2.6B / 1B | en / en+fr | 6.4 (2.6B, streaming) | streaming | real time | none | moshi_mlx, Rust server |
| Moonshine v2 streaming (Feb 2026) | MIT (English) | tiny to 245M | en (others non-commercial) | below the leaders | streaming, short utterances | built for edge | none | ONNX |
| Mistral Voxtral Realtime (Feb 2026) | Apache 2.0 | 4B, 8.9 GB | 13 | 7.68 | streaming, 480 ms delay | needs a GPU to be comfortable | context biasing (API) | vLLM, mlx-audio |
| Apple SpeechAnalyzer (macOS 26+) | OS API | built in | ~30 | 2.12 LibriSpeech clean (vendor test) | yes | ~3x Whisper Small | custom vocabulary (Speech framework) | Swift only, on the Mac |

Speed of the leaders on Apple Silicon, the one like-for-like test found (an M5 MacBook Air,
December 2026, five minutes of English): Parakeet v3 1.3 s, Cohere Nano 6.7 s, Whisper turbo
18.8 s. For the person's five-minute ramble every local option is seconds, not minutes; speed only
decides how much of Sapphire's memory and GPU it takes from oMLX's LLMs.

Accuracy differences among the top models (4.4-6.3 WER) are smaller than the error from the
vocabulary: a general model will not spell "pcm", "anfs" or "GlitchTip" right without help.
Measure on the person's own recordings (Q8) before choosing on leaderboard decimals.

## oMLX on Sapphire

oMLX (jundot/omlx, Homebrew; our package extensions/packages/omlx) has `POST
/v1/audio/transcriptions`, but only for models that give timed speaker labels: its README names
VibeVoice-ASR and Nemotron 3.5 Transcribe; a model without speaker timing gets HTTP 400. It does
not serve Whisper or Parakeet, it does not stream, and `chunking_strategy` must be `auto` (the
whole file goes to the model). Both models it does serve take a vocabulary (hotwords, an entity
list), which is exactly the weakness of Parakeet, but they are 7B and 30B-A4B models: at 4 bit
roughly 5 GB and 17 GB of memory (estimates from their sizes), shared with oMLX's LLMs, and far
slower than Parakeet. For one speaker, speaker labels are wasted work.

What runs beside it: a second, small server on the same Mac, on its own port, as a launchd
service: parakeet-mlx behind `open-asr-server` (default model `mlx-community/parakeet-tdt-0.6b-v3`,
implements `/v1/audio/transcriptions`) or `mlx-audio`'s server (Whisper, Parakeet, Qwen3-ASR,
VibeVoice), or `mlx-qwen3-asr` for Qwen3-ASR with context. It needs ffmpeg to read Safari's
mp4/AAC and Chrome's webm/Opus.

How oMLX's models are configured, for automation:

- Models are directories under `--model-dir` (the service's default `~/.omlx/models`, port
  8000), MLX format, one subdirectory per model (`org/name/` also accepted); the type is
  detected. Adding a model is a download into that directory and `POST /admin/api/reload`.
- Settings live in `~/.omlx/settings.json` (CLI flags win); global settings through `GET`/`POST
  /admin/api/global-settings`, per-model ones through `PUT /admin/api/models/{id}/settings`.
- Load and unload: `POST /admin/api/models/{id}/load` and `/unload` (also `/v1/models/{id}/load`);
  `GET /admin/api/models` lists models with their load state. Pinning (always loaded) and an idle
  TTL per model exist in the admin ui; the admin API page does not document them, and nothing
  says pinned models load at start. So "loaded at start" is a `load` call after `omlx start`.
- Downloads: `POST /admin/api/hf/download {"repo_id": ...}`, progress at `GET /admin/api/hf/tasks`.
- Auth: the main API key as a Bearer token (no credentials when auth is off and bound to loopback).
- The schemas are in the server's own `/openapi.json`: read it on Sapphire before scripting.

The package could gain a `models:` list (repo ids to download and load at start) applied through
that API; the speech server is a separate package (Q7).

## Recommendations

(a) On Sapphire: Parakeet TDT 0.6B v3 through parakeet-mlx behind an OpenAI-compatible server
(open-asr-server or mlx-audio), beside oMLX on its own port, a launchd service; reached through
the tailnet's https. About 0.5 GB of memory and about a second for five minutes of speech, so it
can stay loaded beside oMLX's LLMs. Then a glossary pass (a word list: "p c m" -> pcm, "glitch
tip" -> GlitchTip) and, if wanted, one call to an oMLX LLM with the glossary to fix the rest. If
that is not enough, try Qwen3-ASR 1.7B with the glossary as context (mlx-qwen3-asr), then
VibeVoice-ASR through oMLX itself (hotwords, no second server, but ~5 GB and much slower).

(b) A pcm container (Linux arm64 in the podman machine, no Metal, CPU only), or the same image on
a Debian node: Parakeet TDT 0.6B v3 int8 ONNX (sherpa-onnx or onnx-asr) behind a small
OpenAI-compatible server. Measured RTF 0.01-0.04 on one CPU thread, so five minutes takes about
3-12 s and ~1 GB of memory. No published arm64 image was verified: build our own in the pcm
container's compose (the groxaxo FastAPI wrapper has a CPU Dockerfile to start from). Second
choice: `hwdsl2/whisper-server` (faster-whisper, published linux/arm64, OpenAI endpoint) with
large-v3-turbo int8 and the glossary in `prompt`: slower (Whisper on CPU is several times slower
than Parakeet) but takes a vocabulary.

(c) A hosted fallback: OpenAI GPT-Transcribe ($0.0045/min; the same `/v1/audio/transcriptions`
shape, so it is a base URL and key; takes a prompt; transcription audio is not retained for abuse
monitoring and not used for training unless opted in, zero data retention by approval). Cheaper
alternatives: Mistral Voxtral Mini Transcribe V2 ($0.003/min, 100-term context biasing, 3 h per
request; its data terms not checked here) and Groq whisper-large-v3-turbo ($0.04/h, ZDR self-serve
in Data Controls, but whether the audio endpoints are ZDR-eligible was not confirmed). Deepgram
and AssemblyAI use audio for model improvement by default (opt-out). Off by default; the person
chooses per recording or per setting (Q4).

## The browser side

- `getUserMedia` needs a secure context: the tailnet's https serves it (localhost too); plain http
  over the tailnet gets no microphone.
- Formats: pick at runtime with `MediaRecorder.isTypeSupported`, in the order
  `audio/webm;codecs=opus`, `audio/mp4;codecs=mp4a.40.2`, `audio/mp4`. Chrome records webm/Opus;
  Safari records mp4/AAC (14.1-18.3 only mp4; 18.4+ reportedly also webm/Opus). The server
  converts whatever arrives to 16 kHz mono with ffmpeg, so the ui never cares.
- Record with a timeslice (e.g. 1 s) and keep the chunks, upload one file at stop: Opus at ~32
  kbit/s makes five minutes about 1.2 MB, well under every server's limit (OpenAI 25 MB).
- Batch, not streaming: the text goes to an agent, so partial text while speaking buys nothing,
  and batch is what Parakeet and oMLX do best. A level meter and a timer are enough feedback.
- To check on the iPhone: whether Safari keeps recording when the screen locks or the tab goes to
  the background (assume not; keep the screen on while recording), and the permission prompt's
  repetition per visit.
- Audio is discarded after transcription unless the person asks otherwise (anfs-lkb23).

## Questions for the person

1. Sapphire: which chip and how much memory, and which oMLX models stay loaded? That decides
   whether VibeVoice-ASR or Nemotron 3.5 Transcribe in oMLX is even an option.
2. English only, or other languages too (Parakeet covers 25 European ones; Mandarin, Japanese or
   Arabic need Qwen3-ASR or Cohere Transcribe 2)?
3. The vocabulary fix: a glossary file only, or the glossary plus a pass through an oMLX LLM
   (a few seconds more, better on misheard phrases)? Where does the glossary live (per space)?
4. A hosted fallback at all? If yes, OpenAI GPT-Transcribe, and used only when the local server is
   down, or only when you choose it per recording?
5. Audio discarded after transcription (the default in anfs-lkb23), or kept a while to re-run?
6. Batch at stop (recommended) or live text while speaking (needs a streaming model: Nemotron 3.5
   ASR streaming, Kyutai, Voxtral Realtime)?
7. Packaging: a new anfs package for the speech server on the Mac (like extensions/packages/omlx,
   a launchd service), a pcm container for (b), or both; and should the omlx package gain a model
   list applied through its admin API?
8. Before choosing, record three or four real rambles (with the technical words) to compare
   Parakeet, Qwen3-ASR and Whisper turbo on them?

## Sources

- [Open ASR Leaderboard paper](https://arxiv.org/html/2510.06961v1) and [long-form track blog](https://huggingface.co/blog/open-asr-leaderboard)
- [Parakeet TDT 0.6B v3 model card](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v3), [parakeet-mlx](https://pypi.org/project/parakeet-mlx/), [sherpa-onnx NeMo models](https://csukuangfj.github.io/sherpa/onnx/pretrained_models/offline-transducer/nemo-transducer-models.html), [CPU RTF measurements (arXiv 2611.03605)](https://arxiv.org/pdf/2611.03605)
- [Cohere Transcribe 2 docs](https://docs.cohere.com/docs/transcribe), [Cohere Transcribe release](https://huggingface.co/blog/CohereLabs/cohere-transcribe-03-2026-release)
- [Nano vs Parakeet vs Whisper on an M5 Air](https://whispernotes.app/blog/cohere-transcribe-2-nano-vs-parakeet-whisper)
- [Qwen3-ASR technical report](https://arxiv.org/html/2601.21337), [mlx-qwen3-asr](https://github.com/moona3k/mlx-qwen3-asr/), [context biasing vs speech LLMs](https://arxiv.org/pdf/2608.05759)
- [Nemotron 3.5 Transcribe](https://research.nvidia.com/labs/nemotron/NVIDIA-Nemotron-3.5-Transcribe/), [Nemotron 3.5 ASR streaming](https://huggingface.co/nvidia/nemotron-3.5-asr-streaming-0.6b)
- [VibeVoice-ASR](https://github.com/microsoft/VibeVoice), [VibeVoice-ASR 4-bit MLX](https://huggingface.co/mlx-community/VibeVoice-ASR-4bit)
- [Whisper large-v3-turbo](https://huggingface.co/openai/whisper-large-v3-turbo)
- [Kyutai STT](https://github.com/kyutai-labs/delayed-streams-modeling), [Moonshine](https://github.com/moonshine-ai/moonshine), [Voxtral Transcribe 2](https://mistral.ai/news/voxtral-transcribe-2)
- [Apple SpeechAnalyzer benchmark](https://www.gigazine.net/gsc_news/en/20260714-apple-speech-analyzer-benchmark/)
- [oMLX](https://github.com/jundot/omlx), [oMLX admin API](https://github.com/jundot/omlx/blob/main/docs/admin-api.md)
- [open-asr-server](https://pypi.org/project/open-asr-server/), [mlx-audio](https://github.com/Blaizzy/mlx-audio), [Parakeet FastAPI OpenAI wrapper](https://github.com/groxaxo/parakeet-tdt-0.6b-v3-fastapi-openai), [hwdsl2 whisper-server](https://hub.docker.com/r/hwdsl2/whisper-server), [speaches](https://speaches.ai/)
- [MediaRecorder.isTypeSupported (MDN)](https://developer.mozilla.org/en-US/docs/Web/API/MediaRecorder/isTypeSupported_static), [MediaRecorder support](https://www.testmuai.com/web-technologies/mediarecorder/)
- [OpenAI GPT-Transcribe](https://gigazine.net/gsc_news/en/20260729-gpt-live-transcribe), [STT data retention compared](https://www.aipolicydesk.com/blog/speech-to-text-api-data-retention-zdr-comparison-2026), [Groq data controls](https://console.groq.com/docs/your-data), [ElevenLabs Scribe v2](https://elevenlabs.io/blog/introducing-scribe-v2)
- The Better Stack video the person saw was not found by search; the recent coverage points at Parakeet v3 and Cohere Transcribe 2 (released 2026-12-07) as the fast local models.

Related: anfs-lkb23 (the microphone idea), anfs-5993 (the wizard that uses it).
