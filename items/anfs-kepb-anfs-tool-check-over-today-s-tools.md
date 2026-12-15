---
type: item
id: anfs-kepb
title: "anfs tool check over today's tools"
kind: idea
state: draft
unit: cli
tags: [toolkit]
created: 2026-12-14
---

# anfs tool check over today's tools

**anfs tool check over today's tools** (2026-12-14, cli/07 step 5 and 4b; `anfs tool check` on
every package with a bin in core, stack and anfs-dev; fixed there: the `-h` global-flags line,
`config list`'s flexible column, core/anfs's description, core's settings via the Internal
heading). What is left, by rule:
- *description not quoted* (now a SHOULD, a `warn`): core anfsd, pcm, pmm, wsm; stack
  cloud-infrastructure-manager (done) (done, cim 0.5.0), firstmate, obsidian, pikvm, remotefs, rpi-imager, ruby,
  tailscale, ventoy. Quote each when next touched. (*calls*, ppm, git, ssh, vsm: done in
  setup/06, 2026-12-14.)
- *settings*: anfs-agents (`ANFS_AGENTS_GRACE`, no .env), anfs-work (`ANFS_WORK_TMP`, no .env);
  stack chorus (`CHORUS_AGENT`, `CHORUS_NOW`, no chorus.env), cim (17 internal `CIM_*`) (done) (done, cim 0.5.0), tsm
  (`TSM_CACHE`, `TSM_CONFIG`), ventoy (`VENTOY_REL`), remotefs (`REMOTEFS_CONFIG`), rpi-imager.
  Each one: a setting line, or a `# NAME: why` line under its `.env`'s `# --- Internal ---`
  heading.
- *E1*: core `lib/anfs/sources.sh` has five `echo "Error: ..."` (done) (done, core b82721e: and
  resolve.sh's two; `_gitsrc_fail`/`_gitsrc_err`, anfs_fail when log.sh is loaded).
- *help width (H2)*: `--help` of opm 89 (done) (done, stack 2f0d62b, 1password 0.7.3), pikvm 94, remotefs 106, gem-local 95: their epilogue or
  settings paragraph, not wrapped at 80.
- *command help (H1)*: `pmm run -h` 27 lines (25); `cim device define --help` 62 (60) (done) (done, cim 0.5.0).
- *not cli.sh tools*: stack firstmate, rpi-imager (also no tests), ruby's bip39. Port them, or
  name them in `package.yml`'s `meta.scripts: [name]` (the check then skips them).
