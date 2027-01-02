---
type: document
kind: research
created_at: "2026-12-24T11:02:18+08:00"
description: "34 tools, 806 methods: 172 renames make one grammar of nouns, five REST methods and registered actions, alike in four layers"
generated: {by: claude-code, at: "2026-12-24T10:52:36+08:00"}
---

# Research: One command grammar for every tool: REST methods, standard actions, alike in CLI, RPC, ui and bus

For [anfs-gptfs](anfs-gptfs-one-command-grammar-for-every-tool-rest.md).

Read against kernel `0500f684`, extensions `1f4112c`, sdk `b8e8cda`, events `7aaf914` (dsm
0.52.0-dev.1), 2026-12-24. Nothing changed but this item and this file.

## 1. How it was read

- Every tool on core's cli.sh, through its own declaration: `<tool> __schema` (the toolkit API's
  methods, read-only: methods.sh renders each `cli_cmd`), for the 34 tools with a `cli_dispatch`:
  kernel's `anfs`, `ppm`, `stm` (distro/bin), the packages' `agm`, `dsm`, `wsm`, `pcm`, `pmm`,
  `psm`, `rsm`, `tsm`, `cxm`, `dvm`, `fleet`, `hrm`, `iso`, `vrm`, `anfs-bus`, `anfs-inbox`,
  `anfs-callback`, `anfs-tool`, `anfs-ui`; extensions' `cim`, `opm`, `bitwarden`, `git-account`,
  `ovm`, `pikvm`, `pim`, `remotefs`, `gem-local`, `ssh-key`, `ventoy`, `vsm`. Not on cli.sh, so
  outside the grammar until they are: `firstmate` (its own usage: up, attach, status, prompt,
  note, project add, doctor, down), `rpi-imager` (a wrapper of the app), `bip39` (Ruby).
- Columns: Command (the CLI words), RPC (the method's name), Alias (`--alias`), Grant (`--grant`,
  else write), Args (positional; `[x]` optional), Flags (`-n`, `--commit` from
  `--writes-source`, `-- pass` from `--passthrough`; `--json`, `-y`, `-q`, `-v`, `-i` are
  every command's), Out (the result: table, detail, messages, text, records), Is (what it is in
  the standard: a method or an action, by its new name), Becomes (the rename and why; g2buy: as
  anfs-g2buy decided).
- The ui: kernel `containers/ui` (app.rb, organization_routes.rb, lib/anfs/kinds.rb, the kit's
  `kind_writes`) and the packages' `ui/plugin.rb` (agm, dsm, fleet, pcm, pmm). The bus: the
  events repo's REGISTRY.md and every `anfs_event_log` call in kernel and extensions.
- Per tool, rows leave out what every tool has from cli.sh: `config list|get|set|unset` (25
  tools), the git group (34 tools, 5 methods each: 170 of the 806), `completion`, `help`; and
  anfs's 18 doors (`anfs package` ... `anfs ui`, which hand the line to the tool).
- What actions print (section 7): read from the code and the tests by a read-only pass, no
  `-n` run.

## 2. Counts

| | |
| --- | --- |
| Tools on cli.sh | 34 (6 of them anfs's: `anfs`, `anfs bus`, `anfs callback`, `anfs inbox`, `anfs tool`, `anfs-ui`) |
| Methods (`__schema`) | 806; 636 without the git group, completion and help |
| Commands ending in a noun, not a verb | 51 (`dsm doc`, `agm rules`, `hrm seats`, `rsm facts`, `ppm deps`, ...); 4 more kept as named exceptions (`anfs rpc`, `dsm index`, `anfs bus nats`, `agm work env`) |
| A verb before its noun | 2 (`dsm new item`, `dsm new doc`) |
| Aliases other than `ls` and `rm` | 24 on 24 commands: anfs's 12 doors (`ppm` ... `wsm`), `qa`, `get`, `destroy`, `stop` (2), `ssh`, `add`, `status`, `up`, `down`, `cp`, `mv` (the last two become standard) |
| A list without `ls`, a remove without `rm` | `anfs catalog list`; `cim device remove` |
| A read declared a write (no `--grant read`) | 44: every list and show of cim, ovm, remotefs, vsm, ventoy, gem-local, git-account, ssh-key, pikvm; `dsm wait`, `wsm wait`, `anfs bug wait`; statuses of bitwarden, opm, pikvm, ventoy, vsm |
| A git group with no records to scope it to | 20 (the tools whose package declares no `meta.kinds`, `anfs bus`, `anfs callback`, `anfs inbox`, `anfs tool`, `anfs-ui` among them) |
| An argument declared with spaces | 1: wsm run's `[-- cmd...]`, the param `"__ cmd"` over the wire |
| One action under several names | 13 families (section 6) |
| Renames | 172 rows, 19 of them anfs-g2buy's (validate, test), 1 anfs-0iq1y's (`vrm bump` goes); plus 10 in core and 6 event types |

## 3. The inventory, by tool

### anfs

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `organization list` | `anfs.organization.list` | ls | read | [pattern] |  | table | method list |  |
| `organization show` | `anfs.organization.show` |  | read | [organization] |  | records | method show |  |
| `organization add` | `anfs.organization.add` |  | write | name [origin] |  | messages | method create | `organization create` (add is create) |
| `organization remove` | `anfs.organization.remove` | rm | write | organization |  | messages | method remove |  |
| `organization set` | `anfs.organization.set` |  | write | organization key value |  | messages | method update | `organization update` (set is update's alias) |
| `organization migrate` | `anfs.organization.migrate` |  | write |  |  | messages | action migrate |  |
| `catalog list` | `anfs.catalog.list` |  | read | [kind_arg] |  | table | method list |  |
| `catalog kinds` | `anfs.catalog.kinds` |  | read | [pattern] |  | table | method list | `kind list` (a command ends in a verb) |
| `source list` | `anfs.source.list` | ls | read | [pattern] |  | table | method list |  |
| `source show` | `anfs.source.show` |  | read | source |  | detail | method show |  |
| `source add` | `anfs.source.add` |  | write | source [origin] |  | messages | method create | `source create` (add is create) |
| `source remove` | `anfs.source.remove` | rm | write | source |  | messages | method remove |  |
| `source set` | `anfs.source.set` |  | write | source key value |  | messages | method update | `source update` (set is update's alias) |
| `source ssh` | `anfs.source.ssh` |  | write | [source] |  | messages | action ssh |  |
| `source update` | `anfs.source.update` |  | write | [source] |  | messages | action pull | `source pull` (update means change fields; pull pairs with source push) |
| `source push` | `anfs.source.push` |  | write | [source_arg] | -n | table | action push |  |
| `source install` | `anfs.source.install` |  | write | source |  | messages | action install |  |
| `implode` | `anfs.implode` |  | write |  |  | messages | action implode |  |
| `setup` | `anfs.setup` |  | write | [step_arg] | -n | table | action setup |  |
| `shell init` | `anfs.shell.init` |  | read | shell |  | text | action init |  |
| `log` | `anfs.log` |  | read | [tool] |  | text | action logs | `logs` (one read verb for a thing's output) |
| `rpc` | `anfs.rpc` |  | write |  |  | messages | action rpc |  |
| `bug new` | `anfs.bug.new` |  | write |  | -n | messages | action new |  |
| `bug diag` | `anfs.bug.diag` |  | read |  |  | text | action new | `bug new -n` (the diagnostics are new's preview) |
| `bug check` | `anfs.bug.check` |  | read | [pattern] |  | table | validate | `validate installed, validate config (bug.* rows)` (g2buy) |
| `bug status` | `anfs.bug.status` |  | read | id |  | records | method show | `bug show` (a report's status is a field of show) |
| `bug list` | `anfs.bug.list` | ls | read | [pattern] |  | table | method list |  |
| `bug show` | `anfs.bug.show` |  | read | id |  | records | method show |  |
| `bug close` | `anfs.bug.close` |  | write | id | --commit | messages | action close |  |
| `bug reopen` | `anfs.bug.reopen` |  | write | id |  | messages | action reopen |  |
| `bug note` | `anfs.bug.note` |  | write | id |  | messages | method create | `bug log create` (a line added to a record's log, as dsm's) |
| `bug wait` | `anfs.bug.wait` |  | write | id |  | messages | action wait |  |
| `notify` | `anfs.notify` |  | write | title message | -n | messages | action notify |  |
| `upgrade` | `anfs.upgrade` |  | write |  | -n | records | action upgrade |  |
| `event list` | `anfs.event.list` | ls | read | [spec] |  | table | method list |  |
| `event validate` | `anfs.event.validate` |  | read | [spec_or_file] |  | text | validate | `validate events` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### anfs bus

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `status` | `anfs.bus.status` |  | read | [pattern] |  | table | action status |  |
| `start` | `anfs.bus.start` |  | write | [service] |  | messages | action up | `up` (one pair for a running thing) |
| `stop` | `anfs.bus.stop` |  | write | [service] |  | messages | action down | `down` (one pair for a running thing) |
| `restart` | `anfs.bus.restart` |  | write | [service] |  | messages | action restart |  |
| `reload` | `anfs.bus.reload` |  | write | [service] |  | messages | action reload |  |
| `logs` | `anfs.bus.logs` |  | read | [service] |  | text | action logs |  |
| `test-notify` | `anfs.bus.test_notify` |  | write |  |  | messages | action test | `test` (g2buy's test; one word a verb) |
| `nats` | `anfs.bus.nats` |  | write | args | -- pass | messages | action nats |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### anfs callback

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `anfs.callback.list` | ls | read | [pattern] |  | table | method list |  |

Plus the git group, `completion`, `help`.

### anfs inbox

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `anfs.inbox.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `anfs.inbox.show` |  | read | id |  | detail | method show |  |
| `approve` | `anfs.inbox.approve` |  | write | id |  | messages | action approve |  |
| `refuse` | `anfs.inbox.refuse` |  | write | id |  | messages | action refuse |  |
| `ask` | `anfs.inbox.ask` |  | write | step |  | messages | action ask |  |
| `redispatch` | `anfs.inbox.redispatch` |  | write | id |  | messages | action dispatch | `dispatch` (the verb, once) |
| `dismiss` | `anfs.inbox.dismiss` |  | write | id |  | messages | action dismiss |  |
| `summary` | `anfs.inbox.summary` |  | read |  |  | records | action count | `count` (what waits, counted: one read verb with dsm's) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### anfs tool

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `new` | `anfs.tool.new` |  | write | name | --commit | messages | action new |  |
| `check` | `anfs.tool.check` |  | read | package_arg |  | table | validate | `validate` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### anfs-ui

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `status` | `anfs-ui.status` |  | read |  |  | detail | action status |  |
| `start` | `anfs-ui.start` |  | write |  |  | messages | action up | `up` (one pair for a running thing) |
| `stop` | `anfs-ui.stop` |  | write |  |  | messages | action down | `down` (one pair for a running thing) |
| `restart` | `anfs-ui.restart` |  | write |  |  | messages | action restart |  |
| `logs` | `anfs-ui.logs` |  | read |  |  | text | action logs |  |
| `plugins` | `anfs-ui.plugins` |  | read | [pattern] |  | table | method list | `plugin list` (a command ends in a verb) |
| `collections` | `anfs-ui.collections` |  | read | [pattern] |  | table | method list | `collection list` (a command ends in a verb) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### ppm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `ppm.list` | ls | read | [pattern] |  | table | method list |  |
| `software list` | `ppm.software.list` | ls | read | [pattern] |  | table | method list |  |
| `category list` | `ppm.category.list` | ls | read | [pattern] |  | table | method list |  |
| `install` | `ppm.install` |  | write | package_spec | -n | messages | action install |  |
| `upgrade` | `ppm.upgrade` |  | write | [installed] | -n | messages | action upgrade |  |
| `remove` | `ppm.remove` | rm | write | installed | -n | messages | method remove |  |
| `prune` | `ppm.prune` |  | write |  | -n | messages | action prune |  |
| `show` | `ppm.show` |  | read | package |  | table | method show |  |
| `check` | `ppm.check` |  | read | [pattern] |  | table | validate | `validate installed` (g2buy) |
| `validate` | `ppm.validate` |  | read | [package_arg] |  | table | validate | `validate package` (g2buy) |
| `deps` | `ppm.deps` |  | read | package |  | records | method list | `dependency list` (a command ends in a verb) |
| `path` | `ppm.path` |  | read | package |  | text | action path |  |
| `cd` | `ppm.cd` |  | write | [package] |  | messages | action cd |  |
| `file add` | `ppm.file.add` |  | write | target file | --commit | messages | action adopt | `file adopt` (takes an existing thing under management, as wsm's and cim's) |
| `file claim` | `ppm.file.claim` |  | write | file | --commit | messages | action claim |  |
| `file reset` | `ppm.file.reset` |  | write | file | --commit | messages | action release | `file release` (the inverse of claim) |
| `file protect` | `ppm.file.protect` |  | write | file |  | messages | action protect |  |
| `file unprotect` | `ppm.file.unprotect` |  | write | file |  | messages | action unprotect |  |
| `implode` | `ppm.implode` |  | write |  |  | messages | action implode |  |
| `move` | `ppm.move` |  | write | package source | -n | messages | action move |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### stm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `stm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `stm.show` |  | read | stack |  | table | method show |  |
| `install` | `stm.install` |  | write | stack |  | messages | action install |  |
| `remove` | `stm.remove` | rm | write | stack | -n | messages | method remove |  |
| `path` | `stm.path` |  | read | stack |  | text | action path |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### psm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `install` | `psm.install` | add | write | address |  | messages | action install | `install` (no per-tool alias) |
| `list` | `psm.list` | ls,status | read | [pattern] |  | table | method list | `list` (no per-tool alias) |
| `show` | `psm.show` |  | read | skill |  | detail | method show |  |
| `remove` | `psm.remove` | rm | write | skill |  | messages | method remove |  |
| `sync` | `psm.sync` |  | write |  |  | messages | action apply | `apply` (make what is here match what is declared) |
| `update` | `psm.update` |  | write |  |  | messages | action upgrade | `upgrade` (newer versions of what is installed) |
| `prune` | `psm.prune` |  | write |  | -n | messages | action prune |  |
| `agent list` | `psm.agent.list` | ls | read | [pattern] |  | table | method list |  |
| `agent remove` | `psm.agent.remove` | rm | write | agent |  | messages | method remove |  |
| `cd` | `psm.cd` |  | write |  |  | messages | action cd |  |
| `implode` | `psm.implode` |  | write |  |  | messages | action implode |  |
| `section` | `psm.section` |  | read | key |  | records | method show | `section show` (a command ends in a verb) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### pcm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `pcm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `pcm.show` |  | read | service |  | detail | method show |  |
| `path` | `pcm.path` |  | read | service |  | text | action path |  |
| `cd` | `pcm.cd` |  | write | [service] |  | messages | action cd |  |
| `install` | `pcm.install` |  | write | service_spec |  | messages | action install |  |
| `up` | `pcm.up` |  | write | [service] | -- pass | messages | action up |  |
| `build` | `pcm.build` |  | write | [service] | -- pass | messages | action build |  |
| `down` | `pcm.down` | stop | write | [service] | -- pass | messages | action down | `down` (no per-tool alias) |
| `remove` | `pcm.remove` | rm | write | service | -n | messages | method remove |  |
| `bind` | `pcm.bind` |  | write | service [setting] |  | messages | action bind |  |
| `unbind` | `pcm.unbind` |  | write | service [setting] |  | messages | action unbind |  |
| `ps` | `pcm.ps` |  | read | [pattern] |  | table | action ps |  |
| `exec` | `pcm.exec` |  | write | service_arg cmd | -- pass | messages | action exec |  |
| `logs` | `pcm.logs` |  | read | service_arg | -- pass | text | action logs |  |
| `run` | `pcm.run` |  | write | service_arg [cmd] | -- pass | messages | action run |  |
| `shell` | `pcm.shell` |  | write | service_arg [cmd] | -- pass | messages | action shell |  |
| `snapshot list` | `pcm.snapshot.list` | ls | read | service |  | table | method list |  |
| `snapshot create` | `pcm.snapshot.create` |  | write | service [snapshot] |  | messages | method create |  |
| `snapshot remove` | `pcm.snapshot.remove` | rm | write | service snapshot |  | messages | method remove |  |
| `reset` | `pcm.reset` |  | write | service [snapshot] |  | messages | action reset |  |
| `outdated` | `pcm.outdated` |  | read | [service_arg] |  | table | action upgrade | `upgrade -n` (the preview is upgrade's rows) |
| `upgrade` | `pcm.upgrade` |  | write | service | -n | messages | action upgrade |  |
| `validate` | `pcm.validate` |  | read | [service] |  | messages | validate | `validate container` (g2buy) |
| `init` | `pcm.init` |  | write | [image] |  | messages | action init |  |
| `machine resize` | `pcm.machine.resize` |  | write | [size] |  | messages | action resize |  |
| `machine supported` | `pcm.machine.supported` |  | read |  |  | text | method show | `machine show` (a command ends in a verb) |
| `implode` | `pcm.implode` |  | write |  |  | messages | action implode |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### pmm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `run` | `pmm.run` |  | write | [image] |  | messages | action run |  |
| `up` | `pmm.up` |  | write | [machine] |  | messages | action up |  |
| `down` | `pmm.down` | stop | write | [machine] |  | messages | action down | `down` (no per-tool alias) |
| `provision` | `pmm.provision` |  | write | [machine] |  | messages | action apply | `apply` (run its definition's steps again: make it match) |
| `shell` | `pmm.shell` | ssh | write | machine [cmd] | -- pass | messages | action shell | `shell` (no per-tool alias) |
| `exec` | `pmm.exec` |  | write | machine cmd | -- pass | messages | action exec |  |
| `logs` | `pmm.logs` |  | read | machine |  | text | action logs |  |
| `ps` | `pmm.ps` |  | read | [pattern] |  | table | action ps |  |
| `list` | `pmm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `pmm.show` |  | read | machine |  | detail | method show |  |
| `reset` | `pmm.reset` |  | write | [machine] [snapshot] |  | messages | action reset |  |
| `remove` | `pmm.remove` | rm | write | machine |  | messages | method remove |  |
| `path` | `pmm.path` |  | read | machine |  | text | action path |  |
| `cd` | `pmm.cd` |  | write | [machine] |  | messages | action cd |  |
| `validate` | `pmm.validate` |  | read | [machine] |  | messages | validate | `validate machine` (g2buy) |
| `init` | `pmm.init` |  | write | [image] |  | messages | action init |  |
| `snapshot list` | `pmm.snapshot.list` | ls | read | [machine] |  | table | method list |  |
| `snapshot create` | `pmm.snapshot.create` |  | write | [machine] [snapshot] |  | messages | method create |  |
| `snapshot remove` | `pmm.snapshot.remove` | rm | write | machine snapshot |  | messages | method remove |  |
| `image list` | `pmm.image.list` | ls | read | [pattern] |  | table | method list |  |
| `image show` | `pmm.image.show` |  | read | image |  | detail | method show |  |
| `image new` | `pmm.image.new` |  | write | name | --commit | messages | action new |  |
| `image build` | `pmm.image.build` |  | write | image |  | messages | action build |  |
| `image test` | `pmm.image.test` |  | write | image |  | messages | action test |  |
| `image export` | `pmm.image.export` |  | write | image |  | messages | action export |  |
| `image import` | `pmm.image.import` |  | write | [file] | -n | messages | action import |  |
| `image push` | `pmm.image.push` |  | write | image host | -n | messages | action push |  |
| `image pull` | `pmm.image.pull` |  | write | image host | -n | messages | action pull |  |
| `image remove` | `pmm.image.remove` | rm | write | image |  | messages | method remove |  |
| `image prune` | `pmm.image.prune` |  | write |  |  | messages | action prune |  |
| `image path` | `pmm.image.path` |  | read | image |  | text | action path |  |
| `image cd` | `pmm.image.cd` |  | write | [image] |  | messages | action cd |  |
| `image validate` | `pmm.image.validate` |  | read | [image] |  | messages | validate | `validate image` (g2buy) |
| `network list` | `pmm.network.list` | ls | read | [pattern] |  | table | method list |  |
| `network create` | `pmm.network.create` |  | write | network |  | messages | method create |  |
| `network show` | `pmm.network.show` |  | read | network |  | detail | method show |  |
| `network path` | `pmm.network.path` |  | read | network |  | text | action path |  |
| `network install` | `pmm.network.install` |  | write | network |  | messages | action install |  |
| `network remove` | `pmm.network.remove` | rm | write | network |  | messages | method remove |  |
| `install` | `pmm.install` |  | write | machine_spec |  | messages | action install |  |
| `implode` | `pmm.implode` |  | write |  |  | messages | action implode |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### wsm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `wsm.list` | ls | read | [spec] |  | table | method list |  |
| `show` | `wsm.show` |  | read | space |  | detail | method show |  |
| `install` | `wsm.install` |  | write | [spec] | -n | messages | action install |  |
| `remove` | `wsm.remove` | rm | write | space |  | messages | method remove |  |
| `new` | `wsm.new` |  | write | space | --commit | messages | method create | `create` (new is create's alias: typed the same) |
| `sections` | `wsm.sections` |  | read | space_arg |  | table | method list | `section list` (a command ends in a verb) |
| `add` | `wsm.add` |  | write | file | --commit | messages | action adopt | `file adopt` (moves files into the source and links them back, as ppm file adopt) |
| `cd` | `wsm.cd` |  | write | [query] |  | messages | action cd |  |
| `run` | `wsm.run` |  | write | [space] [__ cmd] | -n -- pass | messages | action exec | `exec` (run a given command in an existing thing) |
| `path` | `wsm.path` |  | read | [query] |  | text | action path |  |
| `implode` | `wsm.implode` |  | write |  |  | messages | action implode |  |
| `repo list` | `wsm.repo.list` | ls | read | [spec] |  | table | method list |  |
| `repo install` | `wsm.repo.install` |  | write | [spec_or_repository] | -n | messages | action install |  |
| `repo ssh` | `wsm.repo.ssh` |  | write | [spec] |  | messages | action ssh |  |
| `repo push` | `wsm.repo.push` |  | write | [spec_or_repository] | -n | table | action push |  |
| `repo move` | `wsm.repo.move` |  | write | repository space | -n --commit | messages | action move |  |
| `repo id` | `wsm.repo.id` |  | read | [spec_or_repository] |  | table | method show | `repo show` (a field of show) |
| `role list` | `wsm.role.list` | ls | read | [spec] |  | table | method list |  |
| `role show` | `wsm.role.show` |  | read | role [space] |  | detail | method show |  |
| `skill list` | `wsm.skill.list` | ls | read | [spec] |  | table | method list |  |
| `skill show` | `wsm.skill.show` |  | read | skill |  | detail | method show |  |
| `skill install` | `wsm.skill.install` |  | write | [spec] | -n | messages | action install |  |
| `mcp list` | `wsm.mcp.list` | ls | read | [spec] |  | table | method list |  |
| `mcp sync` | `wsm.mcp.sync` |  | write | [spec] | -n | messages | action apply | `mcp apply` (make what is here match what is declared) |
| `skill remove` | `wsm.skill.remove` | rm | write | spec |  | messages | method remove |  |
| `id` | `wsm.id` |  | read | [spec] | --commit | table | method show | `show (its id), id create (--new)` (a field of show; minting one is a create) |
| `migrate` | `wsm.migrate` |  | write | [spec] | -n --commit | messages | action migrate |  |
| `validate` | `wsm.validate` |  | read | [spec] |  | table | validate | `validate space` (g2buy) |
| `event list` | `wsm.event.list` | ls | read | [spec] |  | table | method list |  |
| `policy list` | `wsm.policy.list` | ls | read | [spec] |  | table | method list |  |
| `lease list` | `wsm.lease.list` | ls | read | [spec] |  | table | method list |  |
| `lease holder` | `wsm.lease.holder` |  | read | role |  | text | method show | `lease show` (a command ends in a verb) |
| `lease claim` | `wsm.lease.claim` |  | write | role |  | messages | action claim |  |
| `lease renew` | `wsm.lease.renew` |  | write | role |  | messages | action renew |  |
| `lease release` | `wsm.lease.release` |  | write | role |  | messages | action release |  |
| `wait` | `wsm.wait` |  | write | role |  | messages | action wait | `event wait` (the noun named) |
| `move` | `wsm.move` |  | write | spec source | -n | messages | action move |  |
| `section` | `wsm.section` |  | read | key |  | records | method show | `section show` (a command ends in a verb) |
| `home list` | `wsm.home.list` | ls | read | [pattern] |  | table | method list |  |
| `home path` | `wsm.home.path` |  | read | [home] |  | text | action path |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### dsm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `dsm.list` | ls | read | [dir] |  | table | method list |  |
| `show` | `dsm.show` |  | read | ref |  | detail | method show |  |
| `feature` | `dsm.feature` |  | read | [unit_arg] |  | table | method list | `feature list` (a command ends in a verb) |
| `doc` | `dsm.doc` |  | read | [dir] |  | table | method list | `doc list` (a command ends in a verb) |
| `decision` | `dsm.decision` |  | read | [dir] |  | table | method list | `decision list` (a command ends in a verb) |
| `next` | `dsm.next` |  | read | [dir] |  | table | method list | `list --unblocked` (a list with a fixed filter is the list's flag) |
| `graph` | `dsm.graph` |  | read | [id_arg] |  | table | method show | `graph show` (a command ends in a verb) |
| `search` | `dsm.search` |  | read | word |  | table | action search |  |
| `counts` | `dsm.counts` |  | read |  |  | records | action count | `count` (one read verb, with anfs inbox's) |
| `index` | `dsm.index` |  | write | [stats] [dir] |  | messages | action index |  |
| `unit list` | `dsm.unit.list` | ls | read | [dir] |  | table | method list |  |
| `unit sync` | `dsm.unit.sync` |  | write | [dir] | -n | messages | action render | `unit render` (writes generated text from records, as cxm render) |
| `new item` | `dsm.new.item` |  | write | title | --commit | messages | method create | `create (typed dsm new)` (a verb, then its noun: never verb-noun) |
| `new doc` | `dsm.new.doc` |  | write | [title] | -n --commit | messages | method create | `doc create (typed dsm doc new)` (a verb, then its noun) |
| `state` | `dsm.state` |  | write | id state | --commit | messages | action state=<state> | `update <id> state=<state>` (Q2: one field-changing method, as the ui's PATCH) |
| `log` | `dsm.log` |  | write | id text | --commit | messages | method create | `log create` (a line added to the item's log: the sub-resource's create) |
| `promote` | `dsm.promote` |  | write | id | --commit | messages | action promote |  |
| `verify` | `dsm.verify` |  | write | id | --commit | messages | action verify |  |
| `set` | `dsm.set` |  | write | id field value | --commit | messages | method update | `update <id> <field>=<value>` (Q2) |
| `ask` | `dsm.ask` |  | write | id | --commit | messages | action ask |  |
| `answer` | `dsm.answer` |  | write | id question [value] | --commit | messages | action answer |  |
| `wait` | `dsm.wait` |  | write | id |  | messages | action wait |  |
| `question` | `dsm.question` | qa | read | [id] |  | records | method list | `question list, question show` (a command ends in a verb; no per-tool alias) |
| `notice post` | `dsm.notice.post` |  | write | title | --commit | messages | action post |  |
| `notice list` | `dsm.notice.list` | ls | read | [pattern] |  | table | method list |  |
| `notice show` | `dsm.notice.show` |  | read | id |  | detail | method show |  |
| `notice respond` | `dsm.notice.respond` |  | write | id | --commit | messages | action respond |  |
| `notice final` | `dsm.notice.final` |  | write | id | --commit | messages | action finalize | `notice finalize` (a verb; its event notice.finalized) |
| `notice withdraw` | `dsm.notice.withdraw` |  | write | id | --commit | messages | action withdraw |  |
| `lint` | `dsm.lint` |  | read | [dir] |  | table | validate | `validate` (g2buy) |
| `format github` | `dsm.format.github` |  | write | [dir] |  | messages | action github | `format render github` (writes generated text) |
| `migrate` | `dsm.migrate` |  | write | [dir] | -n --commit | messages | action migrate |  |
| `store list` | `dsm.store.list` | ls | read | [pattern] |  | table | method list |  |
| `store show` | `dsm.store.show` |  | read | [store] |  | detail | method show |  |
| `store spaces` | `dsm.store.spaces` |  | read | [pattern] |  | table | method list | `store list (a SPACE column)` (the same rows' other view) |
| `section` | `dsm.section` |  | read | key |  | records | method show | `section show` (a command ends in a verb) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### agm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `agm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `agm.show` |  | read | agent |  | detail | method show |  |
| `harness list` | `agm.harness.list` | ls | read | [pattern] |  | table | method list |  |
| `harness show` | `agm.harness.show` |  | read | harness |  | detail | method show |  |
| `host list` | `agm.host.list` | ls | read | [pattern] |  | table | method list |  |
| `session list` | `agm.session.list` | ls | read | [pattern] |  | table | method list |  |
| `session new` | `agm.session.new` |  | write | [harness] |  | messages | action new |  |
| `session stop` | `agm.session.stop` |  | write | session |  | messages | method remove | `session remove` (a session is a resource: it ends and goes) |
| `session read` | `agm.session.read` |  | read | session |  | records | action logs | `session logs` (a thing's output) |
| `session wait` | `agm.session.wait` |  | read | session |  | records | action wait |  |
| `session watch` | `agm.session.watch` |  | write |  |  | messages | action watch |  |
| `send` | `agm.send` |  | write | to text |  | messages | action send | `message send` (the noun named; events message.sent, message.delivered) |
| `sync` | `agm.sync` |  | write |  | -n | messages | action apply | `apply` (make what is here match what is declared) |
| `check` | `agm.check` |  | read | [pattern] |  | table | validate | `validate installed` (g2buy) |
| `guard list` | `agm.guard.list` | ls | read | [pattern] |  | table | method list |  |
| `guard show` | `agm.guard.show` |  | read | [space] |  | detail | method show |  |
| `guard check` | `agm.guard.check` |  | read | path |  | records | action check |  |
| `skip new` | `agm.skip.new` |  | terminal | reason |  | messages | method create | `skip create` (new is create's alias: typed the same) |
| `skip list` | `agm.skip.list` | ls | read | [pattern] |  | table | method list |  |
| `skip end` | `agm.skip.end` |  | terminal |  |  | messages | method remove | `skip remove` (ending a skip removes it) |
| `hook list` | `agm.hook.list` | ls | read | [pattern] |  | table | method list |  |
| `hook show` | `agm.hook.show` |  | read | [space] |  | records | method show |  |
| `hook run` | `agm.hook.run` |  | read | event [path] |  | records | action run |  |
| `section` | `agm.section` |  | read | key |  | records | method show | `section show` (a command ends in a verb) |
| `up` | `agm.up` |  | write | [space] |  | messages | action up |  |
| `down` | `agm.down` |  | write | [space] |  | messages | action down |  |
| `status` | `agm.status` |  | read | [space_arg] |  | table | action status |  |
| `attach` | `agm.attach` |  | terminal | agent |  | messages | action attach |  |
| `run list` | `agm.run.list` | ls | read | [pattern] |  | table | method list |  |
| `unhandled` | `agm.unhandled` |  | read | [pattern] |  | table | method list | `run list --status=rejected` (its event is run.rejected) |
| `run show` | `agm.run.show` |  | read | run |  | detail | method show |  |
| `run logs` | `agm.run.logs` |  | read | run |  | records | action logs |  |
| `run stop` | `agm.run.stop` |  | write | [run] |  | messages | action cancel | `run cancel` (its event is run.canceled) |
| `rules` | `agm.rules` |  | read | [pattern] |  | table | method list | `rule list` (a command ends in a verb) |
| `redispatch` | `agm.redispatch` |  | write | event [rule] |  | messages | action dispatch | `event dispatch` (the verb on its noun) |
| `pause` | `agm.pause` |  | write |  |  | messages | action pause | `dispatch pause` (the noun named) |
| `resume` | `agm.resume` |  | write |  |  | messages | action resume | `dispatch resume` (the noun named) |
| `paused` | `agm.paused` |  | read |  |  | detail | action status | `dispatch status` (a running thing now) |
| `match` | `agm.match` |  | read | [args] | -- pass | records | action dispatch | `event dispatch -n` (the preview is dispatch's) |
| `work new` | `agm.work.new` |  | write | job [repo] |  | messages | method create | `work create` (new is create's alias: typed the same) |
| `work add` | `agm.work.add` |  | write | job repo |  | messages | method create | `work create <job> <repo>` (create adds the repo to the job, made if missing) |
| `work list` | `agm.work.list` | ls | read | [pattern] |  | table | method list |  |
| `work show` | `agm.work.show` |  | read | job |  | detail | method show |  |
| `work path` | `agm.work.path` |  | read | job [repo] |  | text | action path |  |
| `work cd` | `agm.work.cd` |  | write | job [repo] |  | messages | action cd |  |
| `work env` | `agm.work.env` |  | write | job |  | messages | action env |  |
| `work run` | `agm.work.run` |  | write | job cmd | -- pass | messages | action exec | `work exec` (run a given command in an existing thing) |
| `work merge` | `agm.work.merge` |  | write | job |  | table | action merge |  |
| `work remove` | `agm.work.remove` | rm | write | job |  | messages | method remove |  |
| `interaction new` | `agm.interaction.new` |  | write |  |  | messages | method create | `interaction create` (new is create's alias: typed the same) |
| `interaction list` | `agm.interaction.list` | ls | read | [pattern] |  | table | method list |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### cxm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `cxm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `cxm.show` |  | read | [space] |  | detail | method show |  |
| `path` | `cxm.path` |  | read | [space] |  | text | action path |  |
| `validate` | `cxm.validate` |  | read | [space_arg] |  | table | validate | `validate context` (g2buy) |
| `new` | `cxm.new` |  | write | [space] | --commit | messages | method create | `create` (new is create's alias: typed the same) |
| `gather` | `cxm.gather` |  | write | [space] | -n --commit | messages | action gather |  |
| `render` | `cxm.render` |  | write | [space] | -n --commit | messages | action render |  |
| `summary show` | `cxm.summary.show` |  | read | [space] |  | detail | method show |  |
| `summary set` | `cxm.summary.set` |  | write | file [space] | --commit | messages | method update | `summary update` (set is update's alias) |
| `history` | `cxm.history` |  | read | [space] |  | table | method list | `record list` (a command ends in a verb) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### hrm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `hrm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `hrm.show` |  | read | person |  | detail | method show |  |
| `add` | `hrm.add` |  | write | [handle] | --commit | messages | method create | `create` (add is create) |
| `seats` | `hrm.seats` |  | write | [pattern] |  | table | method list | `seat list` (a seat is a sub-resource of a space's people) |
| `seat` | `hrm.seat` |  | write | space role person | --commit | messages | method create | `seat create` (the sub-resource's create) |
| `unseat` | `hrm.unseat` |  | write | space role [person] | --commit | messages | method remove | `seat remove` (the sub-resource's remove) |
| `whoami` | `hrm.whoami` |  | write |  |  | detail | method show | `show (no person: you)` (show of one) |
| `resolve` | `hrm.resolve` |  | write | identity |  | detail | method show | `show --identity` (show by another key) |
| `lint` | `hrm.lint` |  | write | [pattern] |  | table | validate | `validate` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### dvm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `dvm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `dvm.show` |  | read | device |  | detail | method show |  |
| `invite` | `dvm.invite` |  | write | device |  | messages | action invite |  |
| `join` | `dvm.join` |  | write | code |  | messages | action join |  |
| `approve` | `dvm.approve` |  | write | device |  | messages | action approve |  |
| `revoke` | `dvm.revoke` |  | write | device |  | messages | action revoke |  |
| `lint` | `dvm.lint` |  | read | [pattern] |  | table | validate | `validate` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### fleet

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `join` | `fleet.join` |  | write | organization | -n --commit | messages | action join |  |
| `leave` | `fleet.leave` |  | write |  | -n | messages | action leave |  |
| `show` | `fleet.show` |  | read | [organization] |  | detail | method show |  |
| `path` | `fleet.path` |  | read |  |  | text | action path |  |
| `node list` | `fleet.node.list` | ls | read | [organization] |  | table | method list |  |
| `node show` | `fleet.node.show` |  | read | [node] |  | detail | method show |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### rsm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `rsm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `rsm.show` |  | read | report |  | detail | method show |  |
| `space` | `rsm.space` |  | write | [pattern] |  | table | method list | `entry list` (the rows are entries) |
| `facts` | `rsm.facts` |  | write | entry |  | records | method list | `fact list` (a command ends in a verb) |
| `activity` | `rsm.activity` |  | read |  |  | records | method show | `activity show` (a command ends in a verb) |
| `run` | `rsm.run` |  | write | [entry] | -n --commit | messages | action run |  |
| `check` | `rsm.check` |  | write | file_arg |  | table | validate | `validate output` (g2buy) |
| `history` | `rsm.history` |  | write | [entry_arg] |  | table | method list | `output list` (the written outputs (records, g2buy)) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### vrm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `vrm.list` | ls | read | [pattern] |  | table | method list |  |
| `show` | `vrm.show` |  | read | release |  | detail | method show |  |
| `status` | `vrm.status` |  | read | release |  | table | action status |  |
| `cut` | `vrm.cut` |  | write | release | -n | messages | action cut |  |
| `gate` | `vrm.gate` |  | write | release | -n | messages | action gate |  |
| `freeze` | `vrm.freeze` |  | write | release | -n | messages | action freeze |  |
| `record` | `vrm.record` |  | write | release | --commit | messages | action record |  |
| `perf` | `vrm.perf` |  | read | release_arg [package] |  | table | method list | `perf list` (a command ends in a verb) |
| `head` | `vrm.head` |  | write | release part [commit] | --commit | messages | action head=<commit> | `part update <release> <part> head=<commit>` (a command ends in a verb) |
| `bump` | `vrm.bump` |  | write | [remote_arg] [url] | -n | messages | - | `(goes)` (anfs-0iq1y: versions bumped at the release only) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### iso

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `iso.list` | ls | read | [pattern] |  | table | method list |  |
| `pull` | `iso.pull` | get | write | iso |  | messages | action pull | `pull` (no per-tool alias) |
| `remove` | `iso.remove` | rm | write | stored |  | messages | method remove |  |
| `path` | `iso.path` |  | read | iso |  | text | action path |  |
| `prune` | `iso.prune` |  | write |  |  | messages | action prune |  |
| `catalog list` | `iso.catalog.list` | ls | read | [pattern] |  | table | method list |  |
| `catalog show` | `iso.catalog.show` |  | read | iso |  | table | method show |  |
| `catalog add` | `iso.catalog.add` |  | write | url_or_file |  | messages | method create | `catalog create` (add is create) |
| `catalog remove` | `iso.catalog.remove` | rm | write | iso |  | messages | method remove |  |
| `catalog update` | `iso.catalog.update` |  | write | [iso_arg] |  | table | action pull | `catalog pull` (newer releases from the publishers) |
| `src list` | `iso.src.list` | ls | read | [pattern] |  | table | method list |  |
| `src path` | `iso.src.path` |  | read | [source] |  | text | action path |  |
| `src cd` | `iso.src.cd` |  | write | [source] |  | messages | action cd |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### tsm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `join` | `tsm.join` |  | terminal |  | -n | messages | action join |  |
| `set` | `tsm.set` |  | terminal |  | -n | messages | action apply | `apply` (make the node match its config) |
| `status` | `tsm.status` |  | read | [word] | -- pass | records | action status |  |
| `show` | `tsm.show` |  | read |  |  | detail | action render | `render` (prints what the config produces) |
| `serve list` | `tsm.serve.list` | ls | read | [pattern] |  | table | method list |  |
| `serve apply` | `tsm.serve.apply` |  | terminal |  | -n | messages | action apply |  |
| `prereqs` | `tsm.prereqs` |  | read |  |  | text | validate | `validate installed (rows), a help topic` (g2buy's family) |
| `info` | `tsm.info` |  | read |  |  | detail | method show | `show` (show of one) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### pim

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `blueprint list` | `pim.blueprint.list` | ls | read | [pattern] |  | table | method list |  |
| `blueprint show` | `pim.blueprint.show` |  | read | blueprint |  | detail | method show |  |
| `blueprint check` | `pim.blueprint.check` |  | read | [blueprint_arg] |  | table | validate | `validate blueprint` (g2buy) |
| `blueprint path` | `pim.blueprint.path` |  | read | blueprint |  | text | action path |  |
| `blueprint cd` | `pim.blueprint.cd` |  | write | blueprint |  | messages | action cd |  |
| `target list` | `pim.target.list` | ls | read | [pattern] |  | table | method list |  |
| `target show` | `pim.target.show` |  | read | target |  | detail | method show |  |
| `target path` | `pim.target.path` |  | read | target |  | text | action path |  |
| `target cd` | `pim.target.cd` |  | write | target |  | messages | action cd |  |
| `deployment list` | `pim.deployment.list` | ls | read | [pattern] |  | table | method list |  |
| `deployment show` | `pim.deployment.show` |  | read | deployment |  | detail | method show |  |
| `plan` | `pim.plan` |  | write | [deployment] |  | messages | action apply | `deployment apply -n` (the preview is apply's; the noun named) |
| `apply` | `pim.apply` |  | write | [deployment] |  | messages | action apply | `deployment apply` (the noun named) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### cim

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `status` | `cim.status` |  | write |  |  | records | action status |  |
| `plan` | `cim.plan` |  | write |  |  | messages | action apply | `apply -n, <layer> apply -n` (the preview is apply's) |
| `apply` | `cim.apply` |  | write |  |  | messages | action apply |  |
| `verify` | `cim.verify` |  | write |  |  | messages | action test | `test, <layer> test, media test` (g2buy) |
| `kinds` | `cim.kinds` |  | write | [pattern] |  | table | method list | `kind list` (a command ends in a verb) |
| `setup` | `cim.setup` |  | write | [pattern] | -n | table | action setup |  |
| `site new` | `cim.site.new` |  | write | name_arg | -n | messages | action new |  |
| `site list` | `cim.site.list` | ls | write | [pattern] |  | table | method list |  |
| `site show` | `cim.site.show` |  | write |  |  | detail | method show |  |
| `site use` | `cim.site.use` |  | write | [site] |  | messages | action use |  |
| `site key` | `cim.site.key` |  | write |  | -n | messages | method show | `site key show` (a command ends in a verb) |
| `site agent` | `cim.site.agent` |  | write |  |  | messages | action env | `site env` (export lines a shell evals, as agm work env) |
| `device list` | `cim.device.list` | ls | write | [pattern] |  | table | method list |  |
| `device show` | `cim.device.show` |  | write | device |  | detail | method show |  |
| `device discover` | `cim.device.discover` |  | write |  |  | messages | action discover |  |
| `device define` | `cim.device.define` |  | write | device [host] | -n | messages | action define |  |
| `device prepare` | `cim.device.prepare` |  | write | device |  | messages | action prepare |  |
| `device enroll` | `cim.device.enroll` |  | write | device |  | messages | action enroll |  |
| `device adopt` | `cim.device.adopt` |  | write | device |  | messages | action adopt |  |
| `device remove` | `cim.device.remove` |  | write | device |  | messages | method remove |  |
| `host list` | `cim.host.list` | ls | write | [pattern] |  | table | method list |  |
| `host show` | `cim.host.show` |  | write | host |  | detail | method show |  |
| `host log` | `cim.host.log` |  | write | host |  | messages | action logs | `host logs` (a thing's output) |
| `host ssh` | `cim.host.ssh` |  | write | host [word] | -- pass | messages | action shell | `host shell` (ssh is the remotes' switch; shell an interactive shell) |
| `host update` | `cim.host.update` |  | write | host |  | messages | action upgrade | `host upgrade` (newer packages) |
| `host plan` | `cim.host.plan` |  | write | [host] |  | messages | action plan |  |
| `host apply` | `cim.host.apply` |  | write | [host] |  | messages | action apply |  |
| `host verify` | `cim.host.verify` |  | write | [host] |  | messages | action verify |  |
| `cluster show` | `cim.cluster.show` |  | write |  |  | detail | method show |  |
| `cluster plan` | `cim.cluster.plan` |  | write |  |  | messages | action plan |  |
| `cluster apply` | `cim.cluster.apply` |  | write |  |  | messages | action apply |  |
| `cluster verify` | `cim.cluster.verify` |  | write |  |  | messages | action verify |  |
| `network list` | `cim.network.list` | ls | write | [pattern] |  | table | method list |  |
| `network show` | `cim.network.show` |  | write | entry |  | detail | method show |  |
| `network plan` | `cim.network.plan` |  | write | [entry] |  | messages | action plan |  |
| `network apply` | `cim.network.apply` |  | write | [entry] |  | messages | action apply |  |
| `network verify` | `cim.network.verify` |  | write | [entry] |  | messages | action verify |  |
| `network destroy` | `cim.network.destroy` |  | write | entry |  | messages | action destroy |  |
| `service list` | `cim.service.list` | ls | write | [pattern] |  | table | method list |  |
| `service show` | `cim.service.show` |  | write | entry |  | detail | method show |  |
| `service plan` | `cim.service.plan` |  | write | [entry] |  | messages | action plan |  |
| `service apply` | `cim.service.apply` |  | write | [entry] |  | messages | action apply |  |
| `service verify` | `cim.service.verify` |  | write | [entry] |  | messages | action verify |  |
| `service destroy` | `cim.service.destroy` |  | write | entry |  | messages | action destroy |  |
| `media list` | `cim.media.list` | ls | write | [pattern] |  | table | method list |  |
| `media add` | `cim.media.add` |  | write | iso |  | messages | method create | `media create` (add is create) |
| `media rm` | `cim.media.rm` |  | write | iso |  | messages | method remove | `media remove` (rm is remove's alias) |
| `media apply` | `cim.media.apply` |  | write |  |  | messages | action apply |  |
| `media verify` | `cim.media.verify` |  | write |  |  | messages | action test | `test, <layer> test, media test` (g2buy) |
| `media attach` | `cim.media.attach` |  | write | device |  | messages | action connect | `media connect` (connect/disconnect, as pikvm msd) |
| `media detach` | `cim.media.detach` |  | write |  |  | messages | action disconnect | `media disconnect` (connect/disconnect) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### ovm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `init` | `ovm.init` |  | write | [dir] |  | messages | action init |  |
| `new` | `ovm.new` |  | write | name |  | messages | method create | `create` (new is create's alias: typed the same) |
| `sync` | `ovm.sync` |  | write | [vault] |  | messages | action apply | `apply` (make what is here match what is declared) |
| `update` | `ovm.update` |  | write | [vault] |  | messages | action upgrade | `upgrade` (the plugins to the pinned versions) |
| `list` | `ovm.list` | ls | write | [pattern] |  | table | method list |  |
| `cd` | `ovm.cd` |  | write | [vault_or_doc] |  | messages | action cd |  |
| `path` | `ovm.path` |  | write | [vault_or_doc] |  | messages | action path |  |
| `docs` | `ovm.docs` |  | write | [vault_or_space] |  | table | method list | `doc list` (a command ends in a verb) |
| `tasks` | `ovm.tasks` |  | write | [vault_or_space] |  | table | method list | `task list` (a command ends in a verb) |
| `show` | `ovm.show` |  | write | doc |  | records | method show |  |
| `space list` | `ovm.space.list` | ls | write | [vault_arg] |  | table | method list |  |
| `space add` | `ovm.space.add` |  | write | space |  | messages | method create | `space create` (add is create) |
| `space remove` | `ovm.space.remove` | rm | write | space |  | messages | method remove |  |
| `space link` | `ovm.space.link` |  | write | space spec |  | messages | action link |  |
| `space unlink` | `ovm.space.unlink` |  | write | space [spec] |  | messages | action unlink |  |
| `space apply` | `ovm.space.apply` |  | write | [spec] |  | messages | action apply |  |
| `validate` | `ovm.validate` |  | write | [path] |  | messages | validate | `validate vault` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### vsm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `init` | `vsm.init` |  | write |  | -n --commit | messages | action setup | `setup` (prepares this machine for the tool) |
| `account list` | `vsm.account.list` | ls | write | [pattern] |  | table | method list |  |
| `vault list` | `vsm.vault.list` | ls | write | [pattern] |  | table | method list |  |
| `vault create` | `vsm.vault.create` |  | write | vault | -n --commit | messages | action apply | `vault apply` (make the declared vaults that are missing) |
| `vault add` | `vsm.vault.add` |  | write | vault | -n --commit | messages | method create | `vault create` (declare and make: the create) |
| `vault record` | `vsm.vault.record` |  | write | vault | -n --commit | messages | action import | `vault import` (the backend's keys into vaults.yml) |
| `stamp` | `vsm.stamp` |  | write | [vault] | -n | messages | action stamp |  |
| `item list` | `vsm.item.list` | ls | write | [vault_arg] |  | table | method list |  |
| `item add` | `vsm.item.add` |  | write | name | -n | messages | method create | `item create` (add is create) |
| `item move` | `vsm.item.move` | mv | write | item | -n --commit | messages | action move | `item move` (mv is move's alias: typed the same) |
| `secret add` | `vsm.secret.add` |  | write | name | -n --commit | messages | method create | `secret create` (add is create) |
| `secret list` | `vsm.secret.list` | ls | write | [pattern] |  | table | method list |  |
| `status` | `vsm.status` |  | write | [pattern] |  | table | validate | `validate, status` (g2buy) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### opm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `create` | `opm.create` |  | write | [name] | -n | messages | method create |  |
| `list` | `opm.list` | ls | write | [pattern] |  | table | method list |  |
| `status` | `opm.status` |  | write | [name] |  | table | action status |  |
| `rotate` | `opm.rotate` |  | write | [name] | -n | messages | action rotate |  |
| `remove` | `opm.remove` | rm,destroy | write | [name] | -n | messages | method remove | `remove` (rm from cli.sh; destroy is apply's inverse) |
| `link` | `opm.link` |  | write | [name] | -n | messages | action init | `init` (writes ./fnox.toml here) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### bitwarden

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `status` | `bitwarden.status` |  | write |  |  | detail | action status |  |
| `unlock` | `bitwarden.unlock` |  | write |  |  | messages | action unlock |  |
| `lock` | `bitwarden.lock` |  | write |  |  | messages | action lock |  |
| `login` | `bitwarden.login` |  | write | [email] |  | messages | action login |  |
| `logout` | `bitwarden.logout` |  | write |  |  | messages | action logout |  |
| `apikey set` | `bitwarden.apikey.set` |  | write |  |  | messages | method update | `apikey update` (set is update's alias) |
| `apikey rm` | `bitwarden.apikey.rm` |  | write |  |  | messages | method remove | `apikey remove` (rm is remove's alias) |
| `agent` | `bitwarden.agent` |  | write |  |  | messages | - | `__agent` (a service's entry point is plumbing, undeclared) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### remotefs

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `remotefs.list` | ls | write | [pattern] |  | table | method list |  |
| `add` | `remotefs.add` |  | write | label [remote] [mountpoint] |  | messages | method create | `create` (add is create) |
| `remove` | `remotefs.remove` | rm | write | label |  | messages | method remove |  |
| `mount` | `remotefs.mount` | up | write | [label] |  | messages | action up | `up` (one pair for a running thing) |
| `umount` | `remotefs.umount` | down | write | [label] |  | messages | action down | `down` (one pair) |
| `show` | `remotefs.show` |  | write | label |  | detail | method show |  |
| `path` | `remotefs.path` |  | write | [label] |  | messages | action path |  |
| `cd` | `remotefs.cd` |  | write | [label] |  | messages | action cd |  |
| `edit` | `remotefs.edit` |  | write |  |  | messages | action edit |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### gem-local

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `build` | `gem-local.build` |  | write |  |  | messages | action build |  |
| `list` | `gem-local.list` | ls | write | [pattern] |  | table | method list |  |
| `path` | `gem-local.path` |  | write | [gem] |  | messages | action path |  |
| `cd` | `gem-local.cd` |  | write | [gem] |  | messages | action cd |  |
| `source list` | `gem-local.source.list` | ls | write | [pattern] |  | table | method list |  |
| `source add` | `gem-local.source.add` |  | write | dir |  | messages | method create | `source create` (add is create) |
| `source remove` | `gem-local.source.remove` | rm | write | dir |  | messages | method remove |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### git-account

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `add` | `git-account.add` |  | write |  |  | messages | method create | `create` (add is create) |
| `list` | `git-account.list` | ls | write | [pattern] |  | table | method list |  |
| `remove` | `git-account.remove` | rm | write | host |  | messages | method remove |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### ssh-key

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `list` | `ssh-key.list` | ls | write | [pattern] |  | table | method list |  |
| `add` | `ssh-key.add` |  | write |  |  | messages | method create | `create` (add is create) |
| `public` | `ssh-key.public` |  | write | [key] |  | messages | method show | `show` (prints one key) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### ventoy

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `disk list` | `ventoy.disk.list` | ls | write | [pattern] |  | table | method list |  |
| `disk prepare` | `ventoy.disk.prepare` |  | write | [disk] | -- pass | messages | action install | `disk install` (Ventoy onto a disk, to the pinned release) |
| `disk status` | `ventoy.disk.status` |  | write | [disk] |  | detail | action status |  |
| `disk prune` | `ventoy.disk.prune` |  | write |  |  | messages | action prune |  |
| `disk path` | `ventoy.disk.path` |  | write |  |  | messages | action path |  |
| `plugin list` | `ventoy.plugin.list` | ls | write | [pattern] |  | table | method list |  |
| `plugin sync` | `ventoy.plugin.sync` |  | write | dir | -n | table | action apply | `plugin apply` (make the disk hold what the directory declares) |
| `list` | `ventoy.list` | ls | write | [location] |  | table | method list |  |
| `copy` | `ventoy.copy` | cp | write | [place] |  | messages | action copy | `copy` (cp is copy's alias: typed the same) |
| `remove` | `ventoy.remove` | rm | write | place |  | messages | method remove |  |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

### pikvm

| Command | RPC | Alias | Grant | Args | Flags | Out | Is | Becomes |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `status` | `pikvm.status` |  | write |  |  | detail | action status |  |
| `update` | `pikvm.update` |  | write |  |  | messages | action upgrade | `upgrade` (newer OS packages) |
| `run` | `pikvm.run` |  | write | word | -- pass | messages | action exec | `exec` (run a given command on it) |
| `rw` | `pikvm.rw` |  | write |  |  | messages | action unlock | `unlock` (the root filesystem writable) |
| `ro` | `pikvm.ro` |  | write |  |  | messages | action lock | `lock` (read-only again) |
| `copy-id` | `pikvm.copy_id` |  | write |  |  | messages | method create | `key create` (one word a verb, on its noun) |
| `msd status` | `pikvm.msd.status` |  | write |  |  | detail | action status |  |
| `msd list` | `pikvm.msd.list` | ls | write | [pattern] |  | table | method list |  |
| `msd connect` | `pikvm.msd.connect` |  | write | [image] |  | messages | action connect |  |
| `msd disconnect` | `pikvm.msd.disconnect` |  | write |  |  | messages | action disconnect |  |
| `msd reset` | `pikvm.msd.reset` |  | write |  |  | messages | action reset |  |
| `msd setup` | `pikvm.msd.setup` |  | write |  |  | messages | action setup |  |
| `msd with` | `pikvm.msd.with` |  | write | word | -- pass | messages | action exec | `msd exec` (runs a given command, disconnected) |

Plus `config list|get|set|unset`, the git group (`git history list|show`, `git diff`, `git status`, `git check`), `completion`, `help`.

## 4. The ui's URLs

The ui already maps a kind to its pages mechanically: a kind's `name` (the plural) is the URL
segment, inside an organisation's space (`/<org>/<space path>/<collection>`, organization_routes.rb)
or Admin's (`/admin/<collection>`), and a row's write is the verb on the row (the kit's
`kind_writes`: POST `<collection>/<row>/<verb>`, DELETE `<collection>/<row>` for remove).

| Collection | Tool, kind | List | One | Writes today |
| --- | --- | --- | --- | --- |
| spaces | wsm, spaces | `/<org>/spaces`, `/admin/spaces` | `/admin/spaces/<space>` | POST `.../<space>/install`, DELETE (remove) |
| repos | wsm, (no kind) | `/admin/repos` | | POST `.../install`, `.../push` |
| skills | psm, skills | `/<org>/skills`, `/admin/skills` | `/admin/skills/<address>`, `/<org>/skills/<name>` | POST `.../install` |
| packages, stacks, sources | ppm, stm, anfs (core kinds) | `/<org>/packages`, `/admin/<collection>` | `/<org>/packages/<name>` | |
| containers | pcm, containers | `/<org>/containers` | | POST `.../up`, `.../down` |
| images, machines | pmm | `/admin/images`, `/admin/machines` | | POST images `.../build`; machines `.../up`, `.../down` |
| items | dsm, items | `/<org>/items` (`/board`, `/waiting`, `/questions`, `/search`) | `/items/<id>` | PATCH `/items/<id>` (state= or priority=: `dsm state`, `dsm set`); POST `/items/<id>/answers` (`dsm answer`) |
| units, docs, register | dsm | `/docs`, `/docs/decisions`, `/register` | `/units/<unit>`, `/docs/<path>`, `/register/<id>` | POST `/register/<id>/responses` (`dsm notice respond`) |
| agents | agm, agents | `/<org>/agents`, `/agents/definitions` | `/agents/<space>/<role>`, `/agents/definitions/<org>/<name>` | PATCH `/agents/<space>/<role>` (state=up or down: `agm up`, `agm down`) |
| harnesses | agm (no kind) | `/harnesses`, `/harnesses/hosts`, `/harnesses/drift` | `/harnesses/<name>` | |
| nodes | fleet, nodes | `/nodes` | `/nodes/<node>` | |
| events | anfs | `/<org>/events`, `/admin/events` | `/admin/events/<id>` | |
| any other kind | its tool | `/<org>/<collection>` (the catalog's generic page) | | |

Where they part from the grammar: the verbs are the row actions' (install, push, up, down,
build) and PATCH carries a field, which is the standard; but dsm's answer and notice's response
are POSTs to a sub-collection named for the action's noun (`answers`, `responses`), not the
sub-resource's (`questions/<q>`, `responses` is right); `repos` and `harnesses` are collections
with no kind behind them; `/<org>/skills/<name>` and `/admin/skills/<address>` name one skill two
ways.

## 5. The bus's events

The type is `<noun>.<verb, past tense>` (events SPEC.md §2: `io.anfs.report.created`), the subject
`anfs.<scope>.anfs.<noun>.<verb>` (§5). What emits each, from REGISTRY.md and the code:

| Type | Emitted by | The command's words | Fits |
| --- | --- | --- | --- |
| `report.created`, `report.closed` | core's report.sh | `anfs bug new`, `anfs bug close` | the noun is `report`, the command's `bug`; rsm's kind is also `report` |
| `source.updated` | sources.sh, agm work merge | `anfs source update` | becomes `source.pulled` with `source pull` |
| `organization.added/removed/changed`, `source.added/removed/changed` | sources.sh (a view's change) | `organization add/remove/set`, `source add/remove/set` | `added`, `changed` become `created`, `updated` with the methods |
| `package.installed/removed/failed` | ppm's installer.sh | `ppm install`, `ppm remove` | yes |
| `upgrade.available/started/completed/failed/rolled-back` | upgrade.sh | `anfs upgrade` | yes: the upgrade is a run's noun |
| `device.invited/joined/approved/revoked` | dvm | `dvm invite/join/approve/revoke` | yes |
| `question.asked/answered` | dsm's qa.sh | `dsm ask`, `dsm answer` | yes |
| `notice.posted/responded/final/withdrawn` | dsm's notice.sh | `dsm notice post/respond/final/withdraw` | `final` is no verb: `notice.finalized` with `notice finalize` |
| `context.gathered/rendered` | cxm | `cxm gather/render` | yes |
| `space.completed` | wsm (on_enter) | `wsm cd`, `wsm run` | yes |
| `guard.skipped` | agm | `agm skip new` | the noun is `guard`, the command's `skip`: `skip.created`, `skip.removed` |
| `agent.message`, `agent.delivered` | agm's sessions.sh | `agm send`, `agm session watch` | `message` is no verb: `message.sent`, `message.delivered` with `agm message send` |
| `release.frozen/recorded` | vrm | `vrm freeze/record` | yes |
| `lease.claimed/released/expired` | lease.sh | `wsm lease claim/release` | yes |
| `notify.test` | anfs-bus | `anfs bus test-notify` | neither a noun nor a past verb: `bus.tested` with `anfs bus test` |
| `site.applied/failed/blocked` | cim | `cim apply` | yes |
| `run.*`, `agent.*`, `approval.*`, `inbox.dismissed`, `schedule.failed`, `container.*`, `pod.*`, `podman.*`, `error.created`, `telemetry.alert` | anfsd (runtime) | no command: the supervisor, the lander, the followers | mostly; `run.working`, `run.auth-required`, `container.health`, `telemetry.alert` are states or nouns, not past verbs (the runtime's and the events repo's, for their own job) |

Writes with no event: dsm's item writes (create, state, set, log), wsm's create, install and
remove, psm's install and remove, stm's, pmm's up and down, hrm's, agm's work. Not every write
needs one; the grammar only says what one is called when it is emitted.

## 6. The inconsistencies

### The same action under several names

| Meaning | Names today | One name |
| --- | --- | --- |
| add one to a collection | `create` (opm, vsm vault, pmm network, snapshots), `new` (dsm, wsm, cxm, anfs tool, pmm image, agm, cim site, ovm), `add` (anfs organization and source, hrm, git-account, ssh-key, remotefs, gem-local, iso catalog, vsm, ovm space, cim media, agm work) | `create`, typed `new` |
| change its fields | `set` (dsm, anfs organization and source, cxm summary, bitwarden apikey, config), `edit` (remotefs: opens $EDITOR, a different thing) | `update`, typed `set`; `edit` opens an editor |
| take it away | `remove`, `rm` (cim media, bitwarden apikey: the command's own name), `destroy` (opm's alias; cim network and service: tears down what apply made), `unseat`, `end` (agm skip), `stop` (agm session) | `remove`, typed `rm`; `destroy` only apply's inverse |
| one of it | `show`, `info` (tsm), `get` (config), `whoami`, `resolve` (hrm), `public` (ssh-key), `holder` (wsm lease), `id` (wsm), `status <id>` (anfs bug) | `show` |
| fetch what is newer | `update` (anfs source, psm, ovm, pikvm, cim host, iso catalog), `upgrade` (anfs, ppm, pcm), `pull` (iso, pmm image) | `pull` brings content; `upgrade` installs newer versions |
| make what is here match what is declared | `sync` (agm, psm, wsm mcp, ovm, ventoy plugin), `apply` (cim, pim, tsm serve, ovm space, cim media), `set` (tsm), `provision` (pmm), `create` (vsm vault: makes declared ones) | `apply` |
| its preview | `plan` (cim, its layers, pim), `outdated` (pcm), `match` (agm), `-n` elsewhere | `-n` |
| bring a running thing up and down | `up`/`down` (pcm, pmm, agm), `start`/`stop`/`restart` (anfs bus, anfs-ui), `mount`/`umount` (remotefs, aliased up/down), `stop` (pcm's and pmm's alias) | `up`, `down`, `restart` |
| run a given command in an existing thing | `exec` (pcm, pmm), `run` (wsm, agm work, pikvm), `with` (pikvm msd) | `exec`; `run` runs what is declared (pcm run, pmm run, rsm run, agm hook run) |
| a thing's output | `logs` (pcm, pmm, anfs bus, anfs-ui, agm run), `log` (anfs; cim host), `read` (agm session) | `logs`; dsm's `log` is a write |
| media on a device | `attach`/`detach` (cim media), `connect`/`disconnect` (pikvm msd) | `connect`, `disconnect`; `attach` is a terminal's (agm attach) |
| take an existing thing under management | `adopt` (cim device), `file add` (ppm), `add` (wsm) | `adopt` |
| write generated text from records | `render` (cxm), `sync` (dsm unit), `format github` (dsm), `show` (tsm: the flags) | `render` |
| validate | `validate`, `check`, `lint`, `verify` | anfs-g2buy, decided |

### A noun missing, or a verb before its noun

- A tool's top level holds its first kind's commands (`ppm install`: a package). Where the top
  level acts on another noun, the noun is missing: agm's `rules`, `unhandled`, `match`,
  `redispatch`, `pause`, `resume`, `paused` (the dispatcher and its rules), `send` (a message);
  pim's `plan` and `apply` (deployments, not blueprints); ovm's `show <doc>` (a document, not a
  vault); wsm's `wait` (events), `add` (files).
- `dsm new item`, `dsm new doc`: the verb, then the noun, the only two.
- A command that ends in a noun: 51 (section 2), each a list or a show of the noun it names.

### One-off commands with no family

`ppm deps`, `pcm machine supported`, `vrm head`, `vrm perf`, `hrm whoami`, `tsm prereqs`,
`pikvm rw`, `pikvm ro`, `pikvm copy-id`, `bitwarden agent` (a service's entry point, declared),
`cim site key`, `cim site agent`, `anfs bug diag`, `dsm counts` and `anfs inbox summary` (one
meaning, two names). Each finds a family in the renames.

### Aliases

24 aliases are not `ls` or `rm` (section 2). Five name another standard verb (`stop` for
`down`, `up` and `down` for `mount` and `umount`, `status` for `list`, `add` for `install`), one
a tool (`ssh` for `shell`: ssh is also the remotes' switch, `anfs source ssh`), one a word of
another action (`destroy` for remove), anfs's 12 a tool's name for its door.

### Grants

44 reads are declared writes (section 2): the toolkit API runs them under the write grant, so a
read-only client (the ui's poller, a phone) cannot call `cim site list`. `cd` is a write; it
does nothing over the API (a shell function's), so it is a terminal's. The verb says the grant:
declared once per verb, never per command, the mistake cannot be made.

### The git group, once per tool

`_cli_git_declare` runs in every `cli_standard`, so each of anfs's sub-tools has its own:
`anfs.bus.git.*`, `anfs.callback.git.*`, `anfs.inbox.git.*`, `anfs.tool.git.*` and
`anfs-ui.git.*` in the SDK, beside `anfs.git.*`; and so does every tool whose package declares
no kinds (the group is "its records in git, scoped to the files its kinds declare": with none it
has nothing to scope to). 20 of the 34 groups are empty that way.

### anfs-ui is not `anfs ui`

`anfs ui` is a door to `anfs-ui`, whose `CLI_TOOL` is `anfs-ui`: its methods are `anfs-ui.*`,
where the other doors' sub-tools are `anfs.bus.*`, `anfs.inbox.*`.

### wsm run's `"__ cmd"`

`cli_cmd run ... --arg "[space]" --arg "[-- cmd...]"` (wsm, line 202): cli.sh takes the spec's
words as the name, so the param is `"__ cmd"` (`-` as `_`). The command line works (the
passthrough takes what follows `--`); over the wire the param's name is not a name. cli.sh takes
any spec; it should refuse one that is not `[a-z][a-z0-9_-]*` with the `[]` and `...` marks, as
agm's `work run` declares it (`--arg "job" --arg "cmd..."`, `--passthrough`).

### Nouns

The CLI's noun is not always its kind's: pcm's argument is `service`, its kind `container` (the
ui says Containers); dsm's `doc`, its kind's noun `document`; `anfs bug` writes a `report`
(`report.created`), and rsm's kind is `report` too. Nouns with no kind behind them, so nothing
can check them: agm's harness, host, session, run, guard, skip, hook, work, interaction; wsm's
repo, role, mcp, event, policy, lease, home; pim's deployment; dvm's device; anfs's
organization, source, event; pmm's network, snapshot.

## 7. What actions print: `-n`, `--json`, the run

Read from the code and the tests, nothing run (a `-n` changes nothing by its rule, but the rule
is what is being checked). Paths: `K` kernel, `E` extensions, `W` wsm's bin
(`K/packages/wsm/home/.local/bin/wsm`).

| Command | `-n` on a terminal | `-n --json` | The run | Asks | Exit | `next:` | Streams | Composed |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| agm sync | table HARNESS PART SCOPE STATUS DETAIL (agm check's, agm:882) | table array | an item a harness, a summary; not the plan's rows | no | `-n` 0; partial 1 | agm check | stdout | children through anfs_run |
| anfs source push | table SOURCE STATUS BRANCH UPSTREAM, "would push" (repo.sh:470-492) | table array; nothing: a hand-echoed `[]` | the same table, "pushed": the plan's rows | no | a failure 1 | | stdout; rejected on stderr | |
| anfs setup `--answers -n` | printf text (onboard.sh:1436) | JSON Lines info, item, summary | the steps | `-y` defaults; no terminal 77 | 64, 65, 66 | `anfs setup --steps` | stdout | ppm install not previewed |
| anfs bug new | the report, printf, and an info (report.sh:536-544) | a hand-written object (report.sh:537) | info lines | a GitHub issue only (report.sh:584) | 1, 69 | | stdout | |
| anfs notify | item "would send" (notify.sh:126) | JSON Lines item | item sent: the plan's | no | 69, 1 | | stdout | |
| anfs upgrade | info and an item a step, "would run" (upgrade.sh:556-579) | `-n`: a hand-written object (upgrade.sh:489-505); `-n --now`: JSON Lines | an item a step, a summary: mostly the plan's | `--now` is the consent | 75, 69, 1, 64 | `anfs upgrade --now` | stdout | ppm upgrade one item, its plan not shown; its run hidden (upgrade.sh:679) |
| cim setup | table ITEM STATUS DETAIL (setup.sh:72-112) | table array | the same table: the plan's | no, no `-y` | 69, 1 | | children's `$ cmd` on stderr (util.sh:51) | |
| cim site new | an info block (site.sh:233-240) | info and a result | the block, an item, a result | `-i` | 73, 64, 1 | three commands in one line (site.sh:257) | stdout | |
| cim site key | info, only with `--generate` (else `-n` ignored) | a result | info, a result | no | 1 | | stdout | |
| cim device define | info lines (device.sh:165) | info, a warning, a result | the lines, an item | anfs_confirm (device.sh:181): a reversible edit | 73, 64, 1, 75, 77 | cim device list | stdout | |
| cxm gather | item would write (cxm:327) | JSON Lines and a raw jq object (cxm:329) | items and render's, which the plan lacks | no | partial 1 | | stdout | |
| cxm render | the whole CONTEXT.md, printf (cxm:360) | broken: Markdown | an item | no | 1 | | stdout | |
| dsm unit sync | item would update (format.sh:2229) | JSON Lines | item updated: the plan's | no | 1 | | stdout | |
| dsm new doc | the path, printf, an info (docs.sh:949-957) | a result | the path and URL, printf | no | 73, 65, 1 | a commit hint (docs.sh:990), which the skill forbids | stdout | |
| dsm migrate | items, a summary (migrate.sh:730) | JSON Lines; format 1 to 2: a result only (migrate.sh:724) | the plan's, but format 1 to 2: a summary | no | 1 | `dsm lint` | stdout | |
| fleet join | info lines (fleet:347-364) | info | silent | anfs_confirm (fleet:302, 385) | 64, 1 | | stdout | |
| fleet leave | one info (fleet:414) | info | silent | no | 1 | | stdout | |
| opm create, rotate, remove | its own "Plan:" and CREATE, UPDATE, REVOKE, DELETE lines (opm:231, 376, 419) | info lines, blank ones too | free text "Created ..." | its own `confirm()` (opm:178): no terminal 1, reads /dev/tty under `--json`; rotate asks twice | 0, 1, 64, 69 | free text | stdout | |
| opm link | "Plan:", the TOML printf (opm:542) | broken | "Wrote ./fnox.toml" | its own confirm: a reversible write | 1, 64 | free text | stdout | |
| pcm remove | echo a summary a service (remove.sh:43-128) | stdout empty | the summary again, a confirm, notes | anfs_confirm (remove.sh:130) | 1 | | everything on stderr | `ppm remove -n` text on stderr (packages.sh:183); the run `ppm remove -y` passed through |
| pcm upgrade | outdated's table, info, echo steps (upgrade.sh:433-458) | a hand-built `{services,steps}` (upgrade.sh:435-442) | items pulled, stopped, backed up, migrated, started; a summary: not the plan's | anfs_confirm (upgrade.sh:476) | 64, 1 | `pcm upgrade X`; `pcm logs`, `pcm up` | stdout; failures stderr | |
| pmm image import, push, pull | info "Would ..." and a result `dry_run: true` (image-transfer.sh:108-218) | info, a result | info lines, a result: not rows | no | import 65 stale, 66 missing | | stdout | push's import on the far host not previewed |
| ppm install | echo "Plan for N package(s)" and link lines (installer.sh:315-333, 1603) | broken: text | an item a package, a summary: the plan is a link a line, the run a package | anfs_confirm for an organisation, a category, missing software | `-n` 1 when in the way; a failure 1 | `ppm install -v X` on failure | stdout | |
| ppm upgrade | info and two tables (list's, software list's) (upgrade.sh:200-245) | a hand-built `{packages,software}` (upgrade.sh:216-219) | items upgraded, failed; a summary: not the plan's | no, no `-y` | 1 | `ppm upgrade` (upgrade.sh:244) | stdout | |
| ppm remove | echo "Plan for ppm remove X", verb columns unlink, keep, run, remove, restore and why, autoremove (installer.sh:380, 582-696) | broken: echo and info mixed | without `-y` the plan again, a confirm, then "Remove q", "Uninstalling brew:..." and "To put it back: ..."; no item, no summary | anfs_confirm (installer.sh:369); `-y` hides the plan | refused 1 | "To put it back" as text (installer.sh:399) | stdout; refusal stderr | |
| ppm prune | as remove (by.sh:333-355) | broken | as remove | anfs_confirm | 0 | | stdout | |
| ppm move | TSV check lines, printf steps (move.sh:119-179) | broken | check lines, then silent | no | 1 refused, 2 (move.sh:181-188) | | stdout | |
| psm prune | info "dead ...", no "nothing is changed" (psm:680-684) | info | the same lines | anfs_confirm (psm:686) | 1 | | stdout | |
| rsm run | item would write, info (rsm:447-453) | item, info | item written; a result: the plan's | no | 1, 73 | rsm history | stdout; findings stderr | `dsm new doc -n --json` read as JSON (rsm:426): the one composition through JSON |
| stm remove | echo the plan, then "== ppm remove -n ..." and its text (stacks.sh:1001-1022) | broken (ANFS_JSON is not exported, cli.sh:689) | the plan again, a confirm, each tool's output passed through (stacks.sh:1048-1066) | anfs_confirm | 1 | | stdout | an inner `-n` only where the tool's help lists `--dry-run` (stacks.sh:1077): ppm, pcm; not psm, pmm |
| tsm join, set | printf "would run: tailscale ..." (tsm:577) | broken | tailscale's output, masked | its own `read` (common.sh:278), which runs under `-n`; no terminal 1 | 1 | in an error | prompt on stdout | |
| tsm serve apply | items ok, pending, kept (tsm:423-450) | JSON Lines | items set, kept, failed; a summary: the plan's | no | 1 | | stdout | |
| ventoy plugin sync | table FILE STATUS (would add, update, remove, same) | table array | the same table: the plan's | anfs_confirm when removing, the list on stderr | 1, 77 | | stdout | |
| vrm cut | info and items would check, set, pin (vrm:503-604) | JSON Lines, a result | items; freeze's steps have none | no | 73, 69, 1 | `vrm gate X` | stdout | |
| vrm gate | items passed, stopped; info findings | JSON Lines | items | its own `_vr_go_on` (freeze.sh:185): no terminal 1 | `-n` 1 when stopped (vrm:660) | `vrm freeze X` | stdout | rsm run's output dropped |
| vrm freeze | items done, pending; echo the formula (freeze.sh:533) | broken | items named by step (freeze.sh:554), a summary: not the plan's | `_vr_go_on` | 1 | `vrm record X` | stdout | runs gate again |
| vrm bump | items would set | JSON Lines | items bumped, on stderr (vrm:1163) | no | 1 | | plan stdout, run stderr | |
| vsm init | its own "Plan:" and CREATE, ADD, IGNORE, WRITE (vsm:309-315) | info | "Wrote ...", a result | its own `_vsm_ask`, anfs_choose, anfs_confirm; no terminal 64 (vsm:479) | 0, 1, 2, 64, 77 | free text "Then link them: ppm install" (vsm:608) | questions on stderr | `-y` runs ppm install unannounced (vsm:606) |
| vsm vault create | "Plan:" CREATE, RECORD (vsm:676) | info | "Created ...", a result | anfs_confirm (vsm:677) | 73 when already there (vsm:668), 1, 2 | | stdout | |
| vsm vault add, record, stamp, item add, item move, secret add | "Plan:" verb lines (vsm:728-1269) | info | free text, a result (stamp none) | anfs_confirm each, reversible edits too | 73, 69, 64, 2, 1, 77 | free text | stdout | |
| wsm install | echo "would link, clone" (W:1379-1457) | broken | the same lines in the past, a count (W:1700): mostly the plan's | anfs_confirm for a prefix (W:2937) | 1, 64, 69 | hints inside warnings (W:1436) | stdout; a source update's on stderr | |
| wsm run | echo "would ..." (W:4171) | a hand-written object (W:4154) | other lines | its own `_enter_ask` (W:4044): no `-y`, no 77 | 0, 1; a held lock 0, silently (W:4268) | | stderr when CMD is given | |
| wsm repo install | echo (W:5527) | broken | the same, in the past | no | 1 | | stdout | |
| wsm repo push | table REPOSITORY STATUS BRANCH UPSTREAM | table array | the plan's | no | 1, 64 | | stdout | |
| wsm repo move | printf verb lines (W:5958) | broken | silent; `-v` the plan's rows | `-i` | 1 | `cd ...` in an error (W:6055) | stdout | |
| wsm skill install | echo "would link skill X" (W:6726) | broken | ok lines and a count: not the plan's | no | 1 | | stdout | |
| wsm mcp sync | echo "would declare N" (W:2652) | broken | a count | no | 1 | | stdout | |
| wsm migrate | echo and `diff -u` (W:3743-3748) | broken | info a file | no | always 0 (W:3758) | | stdout | |
| wsm move | TSV, printf steps (W:3137) | broken | info, echo, install's lines | no | 1, 2, 64 | | refusals stderr | |
| anfs implode (no `-n`) | its plan echoed always (bin/anfs:892-915) | | "== X" and each tool's `implode -y` passed through (bin/anfs:1019) | confirm, 77 | 1 | "Open a new shell." | failures stderr | passed through |
| ppm implode (no `-n`) | "ppm implode removes:" echoed always (implode.sh:27-33) | | "Deleting ..." | anfs_confirm | 1 | | stdout | |
| pcm up (no `-n`) | | | an item a service, a summary (compose.sh:314-318) | no | 1 | `pcm logs X -f` | stdout | |
| pmm up (no `-n`) | | | echo "X is running" (machine.sh:312) | no | 1 | | stdout | |

Counted, of the 59 with `-n`:

- The plan on a terminal: 7 tables (source push, repo push, agm sync, cim setup, ventoy plugin
  sync; ppm upgrade and pcm upgrade with text), 11 rows from the helpers, 41 free text (18 of
  them a verb column printed by hand: opm, vsm, ppm remove, prune and move, stm remove, wsm repo
  move and move).
- Its `--json`: 5 table arrays; 6 hand-built objects; 30 JSON Lines, 9 of them with rows, 20
  info lines only, 1 a result only; 18 broken. `anfs tool check`'s json row runs `-n --json`
  with no arguments and skips what exits 64 (tool.sh:874-876): none of the 18 is caught.
- The run prints the plan's rows: 9 (source push, repo push, repo move with `-v`, notify, cim
  setup, ventoy, dsm unit sync, tsm serve apply, rsm run); about 8 partly; about 42 not.

The other differences:

- **The rules disagree.** The anfs-tool skill (SKILL.md:144-147): a command that changes things
  is silent when it succeeds, as mv. AGENTS.md's Messages (line 3432): an action says an item a
  thing and a summary, ppm install the reference. fleet and wsm repo move follow the first; ppm
  install, pcm up and tsm serve apply the second.
- **Asking.** anfs_confirm (77 without a terminal): ppm, stm, pcm, anfs implode, fleet, vsm,
  ventoy, cim device. Their own prompts, around it: opm's `confirm()` (exit 1, /dev/tty under
  `--json`), vrm's `_vr_go_on` (1), tsm's `read` (1, and it runs under `-n`), vsm init's (64),
  wsm run's `_enter_ask` (no `-y`; leaves the work undone). Never asks though it replaces: ppm
  upgrade (no `-y` at all). Asks though reversible, against the skill's rule: vsm vault add and
  record, opm link, cim device define. The plan before the question: ppm remove only without `-y`
  (`-y` hides it, installer.sh:362); pcm remove, stm remove and both implodes always.
- **Exit codes.** Refused: 1 (ppm remove, pcm, tsm, vrm gate), 1 or 2 (move.sh:181-188), 65
  (pmm image import's stale check, image-transfer.sh:101), 64 (fleet). Nothing to do: 0, worded
  anew each time ("Nothing to upgrade", "Nothing to push", "nothing is due", "nothing to set"),
  but 73 in vsm vault create (vsm:668) and an item "skipped" in rsm. Partial: 1 everywhere, a
  summary only in ppm install and upgrade, pcm up and upgrade, agm, tsm serve apply. `-n`'s own:
  1 when in the way (ppm install), when stopped (vrm gate), when refused (ppm remove); always 0
  (agm sync).
- **`next:`.** Only ppm upgrade -n and pcm upgrade -n end a plan with the command without `-n`.
  Follow-ups written as text: ppm remove's "To put it back: ppm install X", vsm's "Then link
  them", wsm's inside warnings, tsm's inside errors; cim puts three commands in one; dsm new doc's
  is a commit hint.
- **Progress or rows.** Runs that say what they do as text, not rows: ppm remove ("Remove q",
  "Uninstalling brew:...", installer.sh:752, 1107), pmm image import ("Verifying", "Copying",
  "Imported"), opm and vsm ("Created ..."). The plan's footer, worded seven ways: "Nothing is
  changed (-n)", "Nothing removed (-n)", "nothing written (a dry run)", "(-n: nothing written)",
  "--dry-run: nothing was changed.", "-n: nothing changed", and none (psm prune).
- **stdout or stderr.** pcm remove's plan and footer on stderr, ppm's on stdout; ventoy's removal
  list on stderr; vrm bump's plan on stdout, its run on stderr; cim's children as `$ cmd` on
  stderr, not through anfs_run; tsm's prompt on stdout.
- **Composed actions** pass text through under `== <tool>` (stm, stacks.sh:1036-1043; anfs
  implode, bin/anfs:1019; pcm into ppm, packages.sh:183). ANFS_JSON is not exported (cli.sh:689),
  so the inner plan is text under `--json` too; stm previews only a tool whose help lists
  `--dry-run`; anfs upgrade -n shows ppm upgrade as one item; vsm init -y runs ppm install
  unannounced. One composes through JSON: rsm run reads `dsm new doc -n --json` (rsm:426).

The best of what is there: ppm remove -n's content (each link, hook, formula, backup and why
each is kept) in tsm serve apply's mechanics (tsm:423-450: the same rows in plan and run, pending
then set, kept, failed; a summary; exit 1 on a partial failure; clean JSON Lines), anfs notify and
dsm unit sync the small cases, `anfs_repo_push_cli` (repo.sh:433-492) the table form.
