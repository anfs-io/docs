---
type: item
id: anfs-twrei
title: "Evaluate: how fleet runs work on remote nodes: Ansible, a thin ssh exec of our own, or a split"
kind: plan
state: draft
unit_id: remote-agents
needs: person
tags: [eval, fleet, kiv]
refs: [anfs-3x0ts, anfs-nxnc8, anfs-gu7u9]
name: sketch
created_at: "2026-12-28T16:14:02+08:00"
generated: {by: claude-code, at: "2026-12-28T16:10:17+08:00"}
---

# Evaluate: how fleet runs work on remote nodes: Ansible, a thin ssh exec of our own, or a split

**Verdict: (c), made concrete as (d). Ansible does configuration (state, roles, as already
decided), and a two-verb ssh exec of our own does bootstrap and recovery.** Both are runners of
one contract that pmm already has for its VMs (exec and push, with `sh`, `anfs` and a `yml`
Ansible runner), lifted for fleet nodes. The strongest reason is layering: fleet is layer `fleet`
and Ansible is `fleet-extensions`, so Ansible can plug into fleet but can never be its only path.
Bootstrap also has to run before anything is on the node, which only a POSIX-sh step can do:
Ansible's `raw`, or our exec. With the person's correction (no host-to-host calls over ssh), the
ssh surface is small: rare, minutes-long bootstrap and recovery, plus configuration. That makes
speed irrelevant, and it is why our own part can stay two verbs. Butter's `.zshenv` is not
needed under any option.

Kind: an evaluation (wim has no `eval` kind: a plan, tagged `eval`). The evidence, section by
section: [the research](anfs-twrei-evaluate-how-fleet-runs-work-on-remote.research.md).

## Spec

The person (2026-12-28): "what if we were to just drop in and use Ansible? ... Ansible is a
dependency, and then we got to write YAML, but then with our thing, we're rolling our own, which
also feels a little reinventing the wheel ... we're using Ansible on one of our other tools ... I
really want this eval between the two approaches."

The problem: fleet logs in as the person's own user (zsh or bash, Mac or Debian), and `ssh node
cmd` gets sshd's bare PATH, so `#!/usr/bin/env bash` finds `/bin/bash` 3.2 on a Mac (tempo,
anfs-v8s0y). Butter (anfs-3x0ts) proposed a `$ZDOTDIR/.zshenv`. The coordinator proposed a
fixed bash 5 path made by the floor, the work sent on stdin or as a copied file, PATH set by the
script, and nothing taken from the login shell or sshd.

The correction (the person, 2026-12-28): agm never uses ssh to another host. Work on another node
goes over the bus to that node's anfs (mayfly anfs-nxnc8, proposal 2). Between hosts it is NATS.

## Plan

### Fleet's remote calls, by channel (research 1)

| Channel | The calls (items) |
| --- | --- |
| **bus** | upgrades and the breaking-release stand-down (hilltop anfs-ewjz8); asking another node's agent, messages (mayfly 2, lava anfs-basy); sync (field anfs-dd5r); status in the fleet ui (`anfs.bus.status`) |
| **ssh: bootstrap, recovery** | first install, then `fleet join` on the node; the bootstrap credential (k61py's fleet design); implode and reinstall from outside, detached (shrike anfs-g3v89); clean installs (ocean anfs-3q9b4, sundial anfs-d95zx) |
| **ssh: configuration** | cim's plays and roles; `roles/` (Docker Engine, sudo rules, units outside ppm: anfs-vkaq, anfs-xau0); later sailor's narrow account (anfs-qopfp) |
| **by hand** | the person's ssh; sailor's keys for now (decided 2026-12-26) |
| **conflict** | anfs-n9lr's `ssh host anfs connect` (decided 2026-12-14), a host-to-host read over ssh: Q10 |

### The options

| | Bootstrap and recovery | Configuration | Layering | Verdict |
| --- | --- | --- | --- | --- |
| a) Ansible for all | `raw` with no Python, then plays; recovery's detached run as a `raw` or `shell` task | its home ground | fleet would depend on a fleet-extension: refused by `ppm validate` | no |
| b) ours for all | exec and push fit | idempotence, become, facts, fan-out, recap: a worse Ansible (research 9) | fine | no |
| c) split | ours | Ansible | fine if Ansible plugs in | yes |
| d) c on pmm's contract | `sh`/`anfs` runners, piped to the fixed bash | the `yml` runner (Ansible) | a plug (own-wrap-plug's five tests pass: research 7) | **yes** |

Where Ansible meets our targets (research 2): Python on a Mac is the CLT's `/usr/bin/python3`.
Homebrew's installer puts it there; it is 3.9.6, the bottom of ansible-core 2.22's 3.9–3.15
range, so a later core needs Homebrew's python (*unsure* when). Use an explicit
`ansible_python_interpreter`, never discovery. `ansible_shell_executable` (default `/bin/sh`)
matters only for `shell:` and `raw`. become on a Mac is sudo with a password, the same problem
for both paths (sailor's NOPASSWD account answers both). Pipelining and ControlPersist: cim has
both on. Output (research 4): through `-m command`, our JSON becomes a string in Ansible's
result. ansible-runner's per-event JSON suits a program driving plays, not one tool call.
Mitogen (v0.3.55, 2026-11-17, ansible-core 2.22): watch; it needs Python and cannot do `raw`.

Found on the side: two Ansibles already, the `ansible` package's community 12.3.0 (core 2.19,
EOL Nov 2026) and cim's own venv with `ansible-core==2.22.0` (Q7).

**Needs the person:**

1. **The rule:** fleet's remote work has four channels. The bus handles anything a running
   node's anfs can do. ssh handles bootstrap and recovery, and configuration through Ansible.
   The rest is by hand. A new remote call names its channel; one that could be the bus is the
   bus. Rec: yes.
2. **The split, as (d):** Ansible for configuration (state, roles, as decided 2026-12-17), and our
   own runner for bootstrap and recovery. Both are runners of one contract (`exec`: a script on
   stdin; `push`: a file or tree), pmm's VM contract lifted to fleet nodes. Not (a): fleet may
   not depend on an extension. Not (b): it would grow into Ansible. Rec: yes.
3. **Our runner's limit:** exec and push, our own tools only (their idempotence is theirs), one
   node at a time, facts from the node's entry. The first need for become, a file no anfs tool
   owns, a fan-out with a recap or retries is a play for the Ansible runner, never a new verb.
   Rec: yes.
4. **Where the contract lives:** written once, in core's library (the move anfs-ygzm 4a
   foresaw), with pmm and fleet as its consumers. The Ansible runner ships in a fleet-extensions
   package that fleet discovers and never names. Or (b): fleet's own copy first, merged later.
   Rec: a.
5. **The remote end:** never a PATH lookup, a login shell's rc or sshd's settings. The script
   names one absolute bash 5 path, the same on every node, made by the floor (its place from the
   paths register), and sets PATH itself. The bootstrap's first step, before the floor exists, is
   POSIX sh and only installs the floor (Ansible's `raw` does the same). Rec: yes.
6. **Butter (anfs-3x0ts):** not needed under (a), (b), (c) or (d). Ansible sets its interpreter
   and `environment:`, and our runner names absolute paths. It would cover zsh only, while
   Debian's bash reads `.bashrc` under sshd (*unsure*). Drop it (state `dropped`, this item
   named); a hand-typed `ssh node cmd` uses `anfs`'s absolute path. Rec: drop.
7. **One Ansible:** one pinned ansible-core in one package, used by both cim and the Ansible
   runner. That replaces the `ansible` package's EOL community 12.3.0 and cim's private venv.
   Rec: yes (a follow-up, below).
8. **Python on Ansible's targets:** an explicit interpreter per node from its entry: the CLT's
   on a Mac until core drops 3.9, then Homebrew's python as a dependency of the Ansible runner on
   Macs; the system's on Debian. Never discovery. Rec: yes.
9. **Inventory:** generated from `.fleet` (the runner reads `fleet node list --json` and prints
   Ansible's inventory JSON), never the reverse. cim's site inventory reads the same later,
   since its site refers to fleet nodes (badger, decided 2026-12-23). Rec: yes.
10. **anfs-n9lr's `ssh host anfs connect`:** the one decided host-to-host call over ssh. It
    reverses n9lr's decision 2 (2026-12-14): the unified ui's reads go over the bus, as the fleet
    ui's tiles already do. Reopen it there. Rec: yes.
11. **Secrets:** no ansible-vault. Ansible's runs get theirs from vsm, as cim gets its secrets
    through fnox's wrap today. become passwords, the bootstrap credential and per-host secrets
    are sardine's (anfs-ftkl4) to design, not this item's. Rec: yes.
12. **Testing:** the ssh runner is tested on macOS with a fake ssh that runs the script the way
    sshd does (`env -i`, bare PATH, `/bin/zsh -c` and `/bin/bash -c`, a temp HOME). The Ansible
    runner gets syntax checks and the generated inventory everywhere. Plays against a sshd
    container go in a Linux bench only, and real nodes only from Linux (node2). Rec: yes.

### Follow-ups proposed (not filed)

- task, remote-agents: the node contract (exec, push) and the `sh`/`anfs` runners for fleet (Q2-5).
- task, remote-agents: the Ansible runner and the generated inventory (Q2, Q8, Q9).
- task, deploy: one ansible-core for cim and the runner (Q7).
- (n9lr, its own item) the ui's reads over the bus (Q10).

### Follow

- mitogen: active, ansible-core 2.22 supported; worth a look only if configuration runs get slow.

### Sources

Primary links and our files in [the research](anfs-twrei-evaluate-how-fleet-runs-work-on-remote.research.md),
"Sources" (read 2026-12-28).
