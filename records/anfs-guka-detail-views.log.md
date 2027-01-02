---
status: done
summary: lib/anfs/detail.sh (anfs_field, anfs_items, anfs_entry, anfs_group, anfs_block) and cli_cmd --detail; every core and stack show, info and one-object status on it (cim excepted, BACKLOG) or declared --detail text; --json from the same calls; anfs tool check's detail rules and the template
started_at: "2026-12-14"
completed_at: "2026-12-14"
---

# 08 — Detail views: log

## What landed

core (merged by `git merge --ff-only`, nothing pushed):

| Step | Commit | Versions | What |
|---|---|---|---|
| 1 | `8788735` | anfs 0.18.0 | `lib/anfs/detail.sh`; `cli_cmd --detail`, `--detail-json array\|records`, `__details`; `anfs_detail_declare` |
| 2 | `be6cab6` | ppm 0.10.0 | `ppm show` on the library, text byte-identical (81 packages compared); `--json` (an array); AGENTS.md "Detail views and --json" |
| 3 | `4e0dec9` | anfs 0.21.0 | `anfs tool check` rows `detail`, `detail-json`, `detail-text`; the template's show (`Requested by:` a list); the skill's MUST |
| 4 | `69144ac` | pcm 0.7.0 | `pcm show`: `Name:` first, lists as sections, `--json` pcm list's keys first |
| 4 | `b8e1b0d` | pmm 0.4.0 | `pmm show`, `network show`, `image show` (records); the trailing YAML goes |
| 4 | `5cac927` | anfs 0.22.0, anfsd 0.4.0 | `iso catalog show` (array); `anfs agents show`, `anfs inbox show` (text via the library, `--json` records); `report status`/`report show` `--detail text`; the registry test's pending list gone |

The versions moved twice on rebase: setup/06 and ppm/02 took ppm 0.8.0, 0.9.0 and anfs 0.20.0
while this ran, so ppm's step is 0.10.0 and anfs's 0.21.0, 0.22.0.

stack (merged at `75bc5f0`, rebased over cim 0.4.1 `42f2d43`):

| Commit | Versions | What |
|---|---|---|
| `6452afa` | chorus 0.4.0 | `show`, `project show` on the library (JSON keys kept); `check`, `brief` `--detail text` |
| `0e19619` | remotefs 0.2.0 | `show`: `~` paths (06's A7), options a list, `--json` new |
| `f11b441` | tailscale 0.3.0 | `tsm show`, `tsm info`; `tsm status` `--detail text` |
| `6c45ffc` | ventoy 0.5.0 | `disk status` |
| `f551491` | pikvm 0.3.0 | `status`, `msd status` on stdout (were stderr) |
| `f861794` | 1password 0.7.0 | `opm status` a CHECK STATUS DETAIL table |
| `9e91846` | obsidian 0.9.1 | `ovm show` `--detail text` |
| `75bc5f0` | claude 0.1.7, chorus 0.4.1 | the settings helpers' `status` `--detail text` |

## The loose ends (findings, BACKLOG)

- AGENTS.md's `pcm inspect`: gone (the old bullet points at the new section).
- `Asked for by`: AGENTS.md and the template say `Requested by`, a list.
- `pikvm status` on stderr: on stdout.
- `iso catalog show`'s unlabelled second `checksum_url`: `URLs:` and `Checksum URLs:` are lists;
  a test asserts no line starts with `http`.
- `remotefs show`'s `/Users/...`: `~`.

## Before and after (the real HOME, read-only)

`ppm show pcm`: text identical (`cmp`). `--json` before: the text; after:

```json
[{"package":"core/pcm","status":"outdated","version":"0.4.3","description":"The container manager (pcm), ...","categories":[],"by":["manual","stack:core/system"],"title":null,"source_version":"0.6.2","installed_version":"0.4.3","config_only":false,"dependencies":["anfs","podman","varlock"], ... ,"placed":[{"path":"/Users/.../.local/lib/pcm","kind":"link","platforms":null,"state":"ok","target":null}], ...}]
```

`pcm show stack/n8n` before:

```
stack/n8n  ~/.local/share/anfs/sources/stack/containers/n8n
  version      0.1.1
  ...
  reads env    N8N_IMAGE N8N_RUNNERS_IMAGE N8N_TAG ... PCM_VOLUMES_HOME
declared (not created)
  n8n  port   5678:5678
```

after:

```
Name: stack/n8n
Description: Workflow automation
Version: 0.1.1
Status: not created
Path: ~/.local/share/anfs/sources/stack/containers/n8n
...
Reads env:
  - N8N_IMAGE
  ...
Declared (not created):
  - n8n: port 5678:5678
```

`--json` before: the text; after: `{"container":"stack/n8n","status":null,...}`, pcm list's row
first (its `status` null for a container not created, as the list says).

`pmm show anfs-dev/anfs-test-macos`: the indented block and the trailing `# machines/...` YAML
became `Name:`, `Definition:`, `Image:`, `Status:`, `Cpus:`, `Memory:`, then `Shares:` a list;
`--json` `{"machine":"anfs-dev/anfs-test-macos","status":"defined",...,"shares":[...]}`.

## The check survey after

`anfs tool check` over every core and stack package with a bin (cim left out), from the merged
trees: 347 ok, 78 skip, 12 warn, 23 fail. The detail rows: no fail (13 `detail` ok; the rest skip:
no show, or no list rows in an empty HOME). The fails are all other rules, known in BACKLOG
("anfs tool check over today's tools"): anfs `errors` (sources.sh), anfs-agents, chorus, remotefs,
tsm, ventoy, rpi-imager `settings`; `help-width` of opm, pikvm, remotefs, gem-local; pmm
`command-help`; firstmate, rpi-imager, bip39 not on the libraries. git, ssh and vsm `onboard` fail
from the stack tree before setup/06's `2579f54`, which writes those questions' help.

## Not done, and why

- cim: out of scope (decided); a BACKLOG line.
- `anfs rpc` running `pcm show` was not run against the real HOME (it writes the log); rpc.bats
  covers the toolkit path.
- `detail-json` and `detail-text` skip, not ok, for every tool in the check's empty HOME (no list
  rows to show). A fixture HOME per tool would make them run; BACKLOG.
- `pmm image show` is `--detail-json records` (`_image_show_json`'s keys, kept); `anfs agents show`
  and `anfs inbox show` too (their records as written).
- `ppm show --json` is an array, so a check reads `.[0].status`.
- `ppm show --files` is a `Files:` list of `home/...` paths now, not tree's output.
