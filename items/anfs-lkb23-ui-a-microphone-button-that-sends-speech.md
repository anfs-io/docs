---
type: item
id: anfs-lkb23
title: "UI: a microphone button that sends speech to a transcription model (Mac and iPhone)"
kind: idea
state: draft
tags: [christmas-2026]
name: threshold
created_at: "2026-12-23T02:57:32+08:00"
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

## Build

The speech server on the Mac (2026-12-23, the person's go-ahead): a new package and tool,
`anfs/speech` (extensions, branch `speech`, worktree `~/work/speech`, commit 2f5bf5e; not merged,
not pushed). Proven on this MacBook (M1 Pro, 32 GB).

What it is:

- `speech models|show|install|remove|up|down|status` (`anfs tool new --records`): each model's
  server in its own uv environment (`uv tool install`, pinned, `UV_PYTHON_PREFERENCE=only-managed`,
  under `~/.local/share/speech/models/<model>/` with its weights), who asked recorded (`--by`).
  The catalog is shipped (`lib/speech/models.yml`); which models run is `SPEECH_MODELS` (default
  `parakeet phonon-2`), as anfs-vkjrc asks: declared, never handwritten.
- `speech up`: a launchd agent (core's `lib/anfs/service.sh`, `io.anfs.speech`) running a
  standard-library router on uv's own Python, `127.0.0.1:SPEECH_PORT` (8790). It starts and
  restarts each model's server on the ports after it, and routes `POST /v1/audio/transcriptions`
  by the form's `model` (the first when none). Tailnet exposure stays `tsm serve`'s.
- The package's install (`post_install`) installs the declared models for `anfs/speech`;
  `pre_remove` runs `speech down` and lets go of only anfs/speech's claims. Depends on
  `anfs/python` (uv by mise); `platforms: [macos]`, Apple silicon checked.

The models:

- **Parakeet TDT 0.6B v3** (`mlx-community/parakeet-tdt-0.6b-v3`) through parakeet-mlx 0.8.2,
  behind the package's own one-thread server (`parakeet_server.py`): open-asr-server 0.3.0 (the
  research's pick) runs the model on a worker thread and MLX refuses it ("There is no Stream(cpu,
  1) in current thread", MLX 0.32.5 and 0.33.0). parakeet-mlx reads audio through ffmpeg, which
  this Mac lacks: the environment's own `imageio-ffmpeg` 0.8.2 binary is linked as its
  `bin/ffmpeg`, so WAV, AIFF and Safari's MP4/AAC all work, with no brew.
- **Phonon-2** (Fermion Research, `FermionResearch/Phonon-2`, found on the web): Parakeet TDT
  0.6B v3 retrained to five-value encoder weights, 164 MB, English only, CC BY 4.0; their numbers:
  5.21% average WER on the Open ASR Leaderboard's English sets (Parakeet v3: 4.96%), 174x real time
  on an M5 Air. Packaged as `fermion-research` on PyPI (0.2.22, `[mlx]` extra on Apple silicon;
  Docker images for CPU and CUDA, a Core ML build, a GGUF and a LiteRT conversion by others). Its
  MLX runtime is the package's own over mlx-audio; there is no separate MLX repo. Its server is
  OpenAI-compatible (`fermion serve phonon-2 --port`), checks the request's model name (so the
  router takes the field out), takes hotwords (up to 25) on the CLI. It needs mlx-audio 0.4.6:
  with 0.6.12 or 0.6.13 the decode fails ("[stack] All arrays must have the same shape"). It
  pulls torch (1 GB environment) though it decodes on MLX. It reads WAV, FLAC, OGG, AIFF, not
  MP4/AAC or WebM (400 with an ffmpeg hint).

The proof (`say -o` then `afconvert` to 16 kHz mono WAV, 19.4 s of speech with anfs's words),
through the endpoint, three runs each (the first loads the graph):

| Model | First | Then | Transcript |
| --- | --- | --- | --- |
| parakeet | 2.3 s | 0.42 s, 0.77 s | "...for the ANFS toolkit. The person runs PCM containers and PMM machines, and ATS bus carries the events, and Tailscale joins Sapphire to this MacBook. Glitch Tip collects the errors, and Grafana shows the metrics..." |
| phonon-2 | 4.4 s | 0.19 s, 0.19 s | "...for the ANFS toolkit. The person runs PCM containers and PMM machines. A Nat's bus carries the events, and tailscale joins Sapphire to this MacBook. Glitch tip collects the errors, and Grafana shows the metrics..." |

Both are otherwise word-perfect, punctuated and cased; both miss "NATS" and "GlitchTip" (the
vocabulary weakness anfs-cpklj predicted; Phonon-2's hotwords are the cheap fix to try).
Phonon-2 is about 2-4x faster here (about 100x real time) and a tenth of the disk. MP4/AAC
through parakeet: 1.5 s. Memory while loaded: parakeet 1.5 GB RSS, phonon-2 1.1 GB. `speech up`
to both ready: 15 s. Install of both: 5 min 20 s (mostly the 2.3 GB Parakeet download).

Disk: parakeet 2.7 GB (weights 2.3 GB, environment 357 MB), phonon-2 1.4 GB (environment 1.0 GB,
mostly torch; weights 325 MB: the 158 MB archive and its unpacked profile). uv's cache grew from
973 MB to 2.4 GB over the session's tries and the install (shared, uv's own: `uv cache prune`
is the person's); uv's Pythons 213 MB (3.11, 3.12, 3.13; 3.11 came from a try). Free space went
39 GB to 35 GB with both installed, back to 37 GB after `speech remove`. `speech down` stopped the
router and both servers; `speech remove -y parakeet phonon-2` deleted both directories; nothing
of speech is left on the machine.

Tests: `timeout 300 bats packages/speech/tests </dev/null` 34 passing (models, service, router
run for real against fake servers, hooks; temp HOME, `PCM_*`/`ANFS_*`/`PPM_*` unset,
`ANFS_TEST_UNSET=CLAUDE`); `anfs tool check speech` no fail (`claims` skips: a false skip in
core's check, below).

Open:

- **Not installed through ppm.** No documented path installs a package from a branch into the
  live machine: `ANFS_WORK=<job>` runs a job's code but ppm still resolves packages from the
  live sources (on main), and `anfs source add` would write `~/.config/anfs`. So the proof ran the
  branch's `speech` by path on the real HOME (uv through `mise x uv@0.14.0`, since anfs/python is
  not installed here: its old `~/.config/mise/conf.d/python.toml` link dangles). After the merge:
  `ppm install anfs/speech`.
- The parakeet server and the router now start with `python -B` (so no `__pycache__` is written
  into the source checkout the installed library links to): added after the proof run, tested by
  bats, not yet run against the real models.
- `MODEL` is not a word of core's `columns.yml`, so `speech models`' first column is `SERVICE`;
  adding MODEL is a change in core.
- Core's `anfs tool validate` reports `claims: skip` for speech: its `grep | grep -q` under
  `pipefail` takes SIGPIPE as no match when the tool's code is over the pipe's buffer.
- Phonon-2 cannot read the browser's MP4/AAC or WebM: the router could convert with the
  parakeet environment's ffmpeg, or the ui sends WAV.
- Hotwords for Phonon-2 (a glossary per space) through the endpoint: its CLI takes them; whether
  its server does was not checked.

## Log

### 2026-12-27

- Its unmerged branch (2f5bf5e) moved from work/ to ~/.local/share/anfs/jobs/lkb23/extensions (navy's cleanup, 2026-12-27): kept for this item, not merged.
