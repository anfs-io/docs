---
type: item
id: anfs-atrus
title: "anfs_mask: one way for every tool to keep a secret out of what it prints"
kind: plan
state: ready
unit: cli
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T14:39:14+08:00"}
---

# anfs_mask: one way for every tool to keep a secret out of what it prints

The person (2026-12-19), after r-20261219-1 (tsm relayed tailscale's hint with the OAuth secret
in it): the CLI library gets one masking helper, and every tool that relays a command's output
uses it.

Today masking is ad hoc in at least: tsm (0.5.1's `ts_relay`, the model: pure bash replacement),
tsm's common.sh, core onboard.sh (masked prompts), pcm deps.sh, cim mounts.sh.

1. In core's anfs lib (cli or a new `mask.sh`): `anfs_mask VAR...` (a filter: stdin to stdout,
   each named variable's value replaced by `<VAR>`), `anfs_run_masked VAR... -- cmd args`
   (stdout and stderr each masked, the exit status kept). Pure bash: the secret is never in
   another process's argv (no sed/grep/awk with it); literal match (no regex); empty or short
   values (< 8 chars) not masked (and said in the help), so `<VAR>` never replaces common text.
   Also the shapes a secret takes in output: URL-encoded, and base64 when asked.
2. bats for it: stdout and stderr, multi-line, regex characters in the secret, binary-safe enough
   for text output, exit status, no secret in `ps` (a stub that records its argv).
3. Adopt it in the places above (each package's version bumped, its own tests).
4. The rule written down: the anfs-tool skill ("a tool that passes a secret to a command relays
   its output through anfs_run_masked") and, where feasible, an `anfs tool check` rule that flags
   a secret variable passed to a command whose output is printed unmasked.
