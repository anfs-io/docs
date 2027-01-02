---
type: item
id: anfs-atrus
title: "anfs_mask: one way for every tool to keep a secret out of what it prints"
kind: plan
state: done
unit_id: 88snwjneq8
created_at: "2026-12-19T14:39:15+08:00"
closed_at: "2026-12-19T14:55:45+08:00"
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

## Done (2026-12-19)

1. core/anfs 0.45.0 (core 5ba5c7e): `lib/anfs/mask.sh`, sourced by cli.sh, so every tool has it.
   `anfs_mask [--base64] VAR...` (filter) and `anfs_run_masked [--base64] [--stderr-copy FILE]
   VAR... -- cmd` (each stream masked, the command's exit status, stdin and descriptors kept; a
   bad name or usage is 2 and nothing runs). Pure bash; literal; values under 8 characters not
   masked; URL-encoded (either case, space as %20 or +); base64 at any offset (standard and
   URL-safe) with --base64; a multi-line value a line at a time; the longest first. Also
   `anfs_run <label> -- anfs_run_masked ...`: anfs_run's own record of the command line (the run's
   log, anfs.log, the tail's awk argv) is masked.
2. `packages/anfs/tests/mask.bats`, 16 tests: stdout and stderr, multi-line output and secrets,
   regex/glob/& characters, short values, longest first, URL and base64 forms, exit status
   (with and without pipefail/errexit), fd 3 handoff, --stderr-copy, usage errors, no secret in
   any stub's argv (sed grep awk tr base64 cat tee perl head tail cut), anfs_run's logs.
3. Adopted:
   - stack/tailscale 0.5.2 (stack 177963c): `ts_relay` is `anfs_run_masked --stderr-copy`;
     `mask_key` gone. tsm.bats 47/47.
   - stack/cloud-infrastructure-manager 0.13.1 (stack 3200891): `cim_tofu_run` masks
     PROXMOX_VE_API_TOKEN and its secret part in tofu's output and the run's log; a test in
     cim.bats (Linux bench: the token, apply, plan, destroy tests pass, 41).
     `mounts.sh`'s "masked" is systemd's (rpcbind masked): nothing to adopt there.
   - core/pcm 0.17.2 (core a99299a): the secrets are varlock's (the schema's @sensitive), which
     pcm's bash never holds, so anfs_mask cannot mask them: hook_run now leaves varlock's
     stdout redaction off only for the hooks pcm reads (bind, labels, upgrade_check), not unbind
     and upgrade. bind.bats has the assertion; not run (the pcm suites are off).
   - core onboard.sh: nothing to adopt. Its masking is input (anfs_prompt's secret, gum
     --password); a `secret: true` answer never reaches a step or a command (never in the
     facts). What it does leak is the start line of anfs.log: anfs-djhbn.
   - Both stack packages declare `meta.anfs.min: 0.45.0` (as bitwarden's `meta.fnox.min`), and
     say "needs core/anfs 0.45.0 or newer" (next: anfs src update core) before running the
     command on an older core.
4. The rule: skills/anfs-tool (Lists and output) and core AGENTS.md (Messages, Debugging and the
   Log) say a tool that passes a secret to a command relays its output through anfs_run_masked.
   **No `anfs tool check` rule**: a secret's variable cannot be told from its name (a grep over
   core and stack finds TOKEN_VAULT, OQ_SECRET, opm's _opm_token arrays, messages; tsm's secret is
   a local `key`), and whether a command's output is printed depends on redirections across
   functions. A rule would be mostly noise and miss the real cases: it stays review's.

### Left: candidates for anfs_run_masked found on the way (not changed here)

- core/pcm `compose_run`: ANFS_RPC_TOKEN is in compose's environment; podman compose's own output
  (a provider that echoes its podman commands with `-e`) is relayed unmasked. Not wrapped: `pcm
  run` goes through compose_run attached to the terminal, which a pipe would break.
- core/pcm `edges/cloudflare-tunnel`: `curl -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN"`,
  the token in curl's argv (`-K -` on stdin, as cim's cluster.sh does, fixes that) and curl's
  errors unmasked.
- stack/bitwarden `bitwarden`: `BW_CLIENTSECRET=... bw login --apikey` with stdout to /dev/null,
  its stderr relayed as is.

## Log

### 2026-12-19

- state: ready → done (claude-code)
