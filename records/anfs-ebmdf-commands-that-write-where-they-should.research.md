---
type: document
kind: research
created_at: "2026-12-24T08:53:04+08:00"
description: "One command writes its product to a file (dsm's bench/profile); the real faults are reads that write (cim plan records applies, cim list re-renders run dirs unlocked), writes into another tool's place, a few fixed paths, and eight commands that print messages on stdout beside their data"
generated: {by: claude-code, at: "2026-12-24T08:52:00+08:00"}
---

# Research: Commands that write where they should print

For [anfs-ebmdf](anfs-ebmdf-commands-that-write-where-they-should.md), the person's question of
2026-12-25: which anfs commands write files as a side effect where a Unix-style command would
print and let the caller redirect. The model case is `anfs tool bench`. It used to append to
perf.tsv itself. Now it prints TSV or JSON on stdout, and only the release (`vrm freeze`) appends.

Read on 2026-12-24 from the sources' clones (kernel `99e8c4ec`, core 0.51.0; extensions
`df90104`). Changed nothing and ran no tool that writes. Four read-only passes split the work:
core (bin/anfs, ppm, stm, distro/lib, anfsd, anfs-ui, nats); the records tools (dsm, rsm, cxm,
vrm, agm); the machine tools (wsm, psm, pmm, pcm, tsm, dvm, fleet, hrm, iso); and extensions
(every tool in `home/.local/bin` and its lib, the claude package's hooks, shell-start
snippets). Each flag below was checked against its code path. The top ones were checked a second
time by hand.

## Classes

- record: the command's job is a change to its own kind's records. Fine.
- state: its own cache, state or log under its XDG dirs. Fine; a cache a read fills is noted.
- product: a read, report, bench or export that writes its product to a file. Flagged.
- read-writes: a read, list, show, plan or check that changes records or state beyond a cache.
  Flagged.
- other: writes into another tool's place, not shown and not its job. Flagged.
- fixed: a product or leftover at a path the caller cannot choose. Flagged.
- mixed: stdout carries messages beside data a program reads. Flagged.

Where the helpers print (log.sh, table.sh): `anfs_info`, `anfs_item`, `anfs_summary`, `anfs_next`,
`anfs_row`, `anfs_table` and `anfs_result` print on stdout. `anfs_note`, `anfs_warn`, `anfs_die`,
`anfs_fail`, `anfs_debug`, `--time` and table.sh's empty-list note print on stderr. Every mixed
case below comes from `anfs_info` or `anfs_summary` (or a bare `echo`) in a read command, where
`anfs_note` belongs.

## Count

About 140 commands write (core 33, records 35, machines 28, extensions 45). 20 are flagged:
product 1, read-writes 6, other 2, fixed 3, mixed 8. Four package installs or shell-start
snippets also write undeclared, listed apart because they are not commands.

## Flagged

Paths are from `~/.local/share/anfs/sources/anfs`. k = `kernel/packages`, x = `extensions/packages`,
d = `kernel/distro/lib/anfs`.

| # | command | writes (what → where) | class | Unix shape | where |
|---|---|---|---|---|---|
| 1 | `cim plan`, `cim host plan`, `cim cluster plan` | `applied` records and a host log line for each host whose check run found nothing to change (unblocks the layers above); discovery again (sudo nmap, discovered.yml, ssh config). Help says "Changes nothing" | read-writes | plan reports "would record as applied"; apply (or `plan --record`) writes it | x/cloud-infrastructure-manager/home/.local/lib/cim/sh/cmd/layered.sh:80-121; bin/cim:104-110 |
| 2 | `cim network\|service list/show`, `cim status` | re-render each entry's run dir (main.tf, backend.hcl, *.auto.tfvars.json, entry.json, site.json, entries.json `rm -f` then rewritten) in `$SITE_STATE/{tofu,runs}` without the site lock; an apply holding the lock reads the same files | read-writes | fingerprint in memory or a mktemp dir; render the run dir only under the lock (plan, apply, verify, destroy) | x/…/cim/sh/layers.sh:257-273; tofu.sh:58-135; play.sh:33-39 |
| 3 | `anfs bug new` | text mode prints `<id>: created in <file>` or `<id>: <url>`, and on GitHub the "possible duplicates" block, on stdout; help says "print its id". Agents and the anfs-bug-report skill script it | mixed | the id (and url) alone on stdout, the rest on stderr; `--json` is already clean | d/report.sh:574-603 |
| 4 | `firstmate up` | sets `projects[FM_ROOT].hasTrustDialogAccepted` in Claude Code's `~/.claude.json` (jq to a temp file, mv over it); not shown, not undone on remove, and the mv can drop a running Claude's own write | other | in install.sh with a post_remove undo, shown in the plan; or say it as an item line | x/firstmate/home/.local/bin/firstmate:57-62 |
| 5 | `dsm lint` | the "clean (N units…)" line and the "N errors, M warnings" summary go to stdout with the rows; `dsm lint \| wc -l` counts them | mixed | both on stderr, as table.sh's empty note is | k/dsm/home/.local/lib/dsm/format/format.sh:2270-2273 |
| 6 | `anfs source list`, `anfs organization list` | with none, "No sources configured" / "No organisations" on stdout, piped and in TSV too | mixed | table.sh's empty path (stderr note, empty stdout) | d/sources.sh:604-607, 1118-1120 |
| 7 | `pmm image push`, `pmm image pull` | a compressed full-disk export left at the fixed `$PMM_DATA_HOME/exports/` (pull: on the far host); never pruned by `image prune` or `image remove` | fixed | export to the cache or a temp dir and remove it after a good transfer; or prune and remove take exports too | k/pmm/home/.local/lib/pmm/image-transfer.sh:196-206, 274-284; image-export.sh:48 |
| 8 | `agm run logs [<space>/<role>]` | with no out.log, "no output yet (state)" goes to stdout where the log goes; under `--json` as `{"info":…}` | mixed | the note on stderr, stdout empty | k/agm/home/.local/lib/agm/runs.sh:328; bin/agm:1209 |
| 9 | `pcm logs` | regenerates the service's override in `$PCM_CACHE_HOME` (rewritten in place, racing an `up`) and may run `podman network create dev-net` | read-writes | reuse the override `up` wrote; never create a network | k/pcm/home/.local/lib/pcm/logs.sh:52; runtime.sh:106-192 |
| 10 | `vsm account/vault/item/secret list`, `vsm status` | rewrite fnox's `$XDG_STATE_HOME/fnox/imports.d/vsm.toml` when stale (said on stderr, `-n` honoured) | read-writes | `status` reports it stale with a NEXT; only init and config set write it | x/vsm/home/.local/lib/vsm/backend.sh:228-251 |
| 11 | `cim host list/show`, `cim status` | start the site's ssh-agent and load the key for 8 hours; `accept-new` adds host keys to cim's known_hosts | read-writes | probe without an agent, or leave the agent to `cim site agent` | x/…/cim/sh/hoststate.sh:138-162; sshconfig.sh:11-17; agent.sh:61-86 |
| 12 | `cxm gather -n --json` | stdout gets an `{"item":…,"status":"would write"}` line, then the facts object | mixed | the facts object alone, or the item a member of it | k/cxm/home/.local/bin/cxm:328-329 |
| 13 | `dsm feature <unit>` | text mode: "has no feature catalog" on stdout before the table | mixed | `anfs_note` | k/dsm/home/.local/lib/dsm/format/format.sh:2045 |
| 14 | `dsm question` | text mode: "no questions…" on stdout where rows go | mixed | `anfs_note` | k/dsm/home/.local/lib/dsm/format/qa.sh:371 |
| 15 | `iso catalog update` | "is a fixed release…" / "No product in the catalog…" on stdout before the rows | mixed | `anfs_note` | d/iso.sh:1316, 1323 |
| 16 | `wsm install` | lines in the enclosing repo's `.git/info/exclude`; removed by `wsm remove`, but not said in `-n` or `-v` | other | an item line and a `-n` step | k/wsm/home/.local/bin/wsm:2934, 3131 |
| 17 | `dsm` `bench/profile` (dev script, not installed) | appends one TSV row per run to `$XDG_STATE_HOME/dsm/profile.tsv` by default (`-o`, `DSM_PROFILE_RESULTS` choose); stdout gets only the medians | product | rows on stdout, append only with an explicit `-o`, as `bench/run` and `anfs tool bench` do | k/dsm/bench/profile:144, 241, 302 |
| 18 | `firstmate doctor` | `seed_home`: makes FM_HOME's dirs, `config/backend`, touches fleet-ledger and projects.md | read-writes | doctor reports them missing; up seeds | x/firstmate/home/.local/bin/firstmate:64-68, 177 |
| 19 | `pmm image validate`, `pmm validate` (and `pmm up`, which runs it) | scratch at fixed `$PMM_STATE_HOME/.validate.pub`, `.render.err`, `.chain.err`; two runs collide | fixed | mktemp | k/pmm/home/.local/lib/pmm/image-validate.sh:121-124, 201-219 |
| 20 | `wsm.d/claude/settings install/remove` (wsm's adapter) | fixed `$HOME/.claude/settings.json`; its siblings home and mcp honour `CLAUDE_CONFIG_DIR` | fixed | `${CLAUDE_CONFIG_DIR:-$HOME/.claude}` | x/claude/home/.local/lib/wsm.d/claude/settings:156, 193, 211 |

## Not commands: undeclared install-time writes

The question does not cover these, but they break "every change shown in the plan, undone by
remove and implode".

| package | writes | where |
|---|---|---|
| pmm-network install.sh | `/etc/qemu/bridge.conf` include, `pmm-bridge.conf`, setuid bridge helper (dpkg-statoverride), `usermod -aG libvirt,kvm`, `sed -i /etc/nsswitch.conf` (backup kept), libvirtd.socket enabled; none declared, left on remove | k/pmm-network/install.sh:24-63 |
| tsm install.sh (Linux) | vendor `curl \| sh`: apt repo, keyring, package, unit; not declared, not undone | k/tsm/install.sh:31 |
| podman install.sh (Linux) | `usermod --add-subuids/--add-subgids`; told, not declared, not undone | k/podman/install.sh:84 |
| surfpool's `20-tools/surfpool.sh` (shell start) | `_surfpool` into `$PPM_FPATH` once, outside `anfs_complete`: never regenerated, not removed | x/surfpool/home/.config/sh/20-tools/surfpool.sh:4-6 |

## Fine, and why (the shape to copy)

- Every report, list, show and bench prints its product on stdout. `rsm facts`, `vrm perf`,
  `vrm status`, `agm status` and every dsm read write only scratch they remove. `anfs tool bench`
  prints rows on stdout and writes nothing. `vrm freeze` is the only perf.tsv writer, and `-n`
  lists that step.
- Generators already take the caller's path: `dsm format github --out`, `pmm image export -o`,
  `anfs setup --collect -o`, `anfs event list --cursor FILE`. `pcm bind` prints only `KEY=VALUE`
  on stdout. `cxm render -n` prints CONTEXT.md.
- Writes into another tool's place that are the command's stated job: `agm sync` (harness
  instruction links), `agm up/down/run stop/pause` (anfsd's control files), `fleet join`
  (machine.yml link, shown in `-n`), `hrm seat` (space.yml `people:`), `wsm home move`, `cxm new`
  (space.yml `context:`), `anfs setup` (`~/.ssh/known_hosts`, in help, undone by implode).
- The claude package's hooks and adapters write to what agm's and Claude Code's contracts name
  (`$AGM_AGENT_DIR`, `$CLAUDE_ENV_FILE`).
- Caches that reads fill, under the tool's own dirs: dsm's index and stores.tsv, table.sh's
  completion lists, iso's releases, pmm ps's pruning of dead run records, bitwarden's keychain
  file.

## Notes, not flagged

- `anfs source list` and `anfs organization list` are read-grant commands, also reachable over
  RPC. Each run writes `sources.view` and can log source and organization events.
- Three derived caches sit in `$XDG_STATE_HOME/anfs` where they belong in `$XDG_CACHE_HOME`:
  `kinds/declared`, `sections/declared`, `rpc/declared` (d/kinds.sh:48, sections.sh:87,
  bin/anfs:1294).
- `anfs setup` adds GitHub's host keys to `~/.ssh/known_hosts` without an item line.
- `wsm repo move` edits agm's `.job.yml` origin itself with yq. `wsm home move` asks
  `agm __home_move`.
- `wsm.d/claude/mcp sync` prints `.mcp.json` even when it wrote nothing (its header says "when
  it wrote it").
- Outside the question: dsm's `_gr_derive` (next, graph, list, lint) writes a guessable
  `${TMPDIR:-/tmp}/dsm-graph.$$` where `_dsm_tmp` exists (k/dsm/…/format/graph.sh:212, 219).
  The python package's `pstack` overwrites `./.mise.toml` without checking for one.

## Not checked

The ui plugins (`ui/` of dsm, agm, fleet), Ruby code, and tests. `iso.sh` was read only for
`catalog update` and `path` in the machines pass, and whole in the core pass.
