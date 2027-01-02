---
type: item
id: anfs-8ypbp
title: "Units and env -i tests run with no locale: bash 5.3 segfaults unwinding local LC_ALL=C"
kind: bug
state: draft
unit_id: 88snwjneq8
name: custard
created_at: "2026-12-29T11:49:48+08:00"
generated: {by: claude, at: "2026-12-29T11:49:39+08:00"}
---

# Units and env -i tests run with no locale: bash 5.3 segfaults unwinding local LC_ALL=C

Homebrew's bash 5.3 on macOS segfaults, now and then, in a subshell whose function unwinds a
`local LC_ALL=C` when neither `LANG` nor `LC_ALL` is set: `anfs_version_cmp` in `$(...)` gives an
empty answer. Every launchd agent's and systemd unit's environment has no locale (service.sh's
`_anfs_svc_env` writes PATH, HOME, the XDG homes and ANFS_LIB only; the updater's own units PATH
only), and so has every `env -i` test. upgrade.sh worked round it with its own `export LANG=C`
(`_anfs_up_locale`), a stopgap.

The fix (anfs-x3638 Q3, decided 2026-12-29): service.sh writes `LANG` (the host's, else
`en_US.UTF-8` on macOS, `C.UTF-8` on Linux) into every unit's environment (launchd
EnvironmentVariables, systemd Environment=), the updater's units too; the bats helpers that run
`env -i` set it; upgrade.sh's `export LANG=C` is deleted. anfs-flywa's fail-closed version compare
stays.
