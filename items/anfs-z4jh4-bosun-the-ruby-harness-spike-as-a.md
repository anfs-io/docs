---
type: item
id: anfs-z4jh4
title: "bosun: the Ruby harness spike as a harness package, tested e2e as a space's coordinator"
kind: plan
state: draft
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T17:08:34+08:00"}
---

# bosun: the Ruby harness spike as a harness package, tested e2e as a space's coordinator

The person (2026-12-25): package the Ruby harness spike (`~/.local/share/anfs/spaces/cnfs/partitia/spikes/harness/diy`, its own repo, no remote, about 1,300 lines on the official `anthropic` gem: the loop, tools, guardrails, compaction, phases, skills, sessions; written 2026-12-11) and test it as a space's coordinator, overriding the host's coordinator harness. Ruby is on every host for the ui, so it is a candidate for the default coordinator harness if it can be built out. The API key is the person's, later; mocks until then.

**Decided:** (the person, 2026-12-25) yes to all: (1) the package is `anfs/bosun`, the command `bosun`; (2) it lives in extensions as a harness package (`meta.harness`, as claude, opencode and pi), the code copied from the spike without its credentials, history, `tmp/` and `.ruby-lsp/`, the spike left as it is; (3) its tests are Minitest, replacing the RSpec specs; (4) a fake Anthropic API (a local HTTP server with scripted replies, reached by `ANTHROPIC_BASE_URL`) for the e2e tests and as a regression suite; (5) e2e in temp-HOME spaces now; a real space (marketing) takes it as coordinator once the person has set the key, on the person's go; (6) whether it becomes the default coordinator harness waits for the e2e and a period on a real space, then an eval against Claude Code.
