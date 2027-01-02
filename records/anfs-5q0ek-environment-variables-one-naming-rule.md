---
type: item
id: anfs-5q0ek
title: "Environment variables: one naming rule, ANFS_ for every public one and _HOME for the paths register"
kind: plan
state: done
unit_id: v2w88ouq21
name: pug
created_at: "2026-12-28T12:02:25+08:00"
closed_at: "2026-12-29T20:26:03+08:00"
generated: {by: claude-code, at: "2026-12-28T11:57:39+08:00"}
---

# Environment variables: one naming rule, ANFS_ for every public one and _HOME for the paths register

## Spec

The person (2026-12-28, through the coordinator): the environment variables' names are
inconsistent across the tool suite; it should be easy to work out which variable does what an
action needs. Their ideas, not yet proposals: `ANFS_<tool>_<resource>_<thing>`
(`ANFS_WSM_SOURCE_PATH`, `ANFS_AGM_CACHE_HOME`); a name ending `_HOME` works as XDG does but for
one anfs tool; otherwise `ANFS_CACHE_HOME`, the tool appending `/<tool>`.

This item is the audit and the rule proposed. Nothing is renamed. The inventory, the findings and
the rule's options: [the research](anfs-5q0ek-environment-variables-one-naming-rule.research.md);
every name, its class, where it is documented and its proposed name:
[the inventory (CSV)](anfs-5q0ek-environment-variables-one-naming-rule.inventory.csv).

## What is there

864 names in kernel, extensions and runtime's Go: **274 public** (190 settings, 30 paths, 54
context values), **375 internal** (48 of them test hooks), 6 secrets, 209 not ours. 68 public names
have no line in any `<tool>.env`; 212 public and 152 internal names change under the rule.

The machinery is built (`<tool>.env` with its Internal heading, `anfs_tool_paths`, the register's
`ANFS_<BASE>_<ROOT>_HOME`, `config list`, validate's `config.declared`); the names are uneven:
two prefix styles (`PCM_` beside `ANFS_NATS_`, `ANFS_UI_`, `ANFSD_`); `_HOME` meaning a register
directory, another directory, or an internal that exporting cannot move (`ANFS_RPC_HOME`,
`ANFS_SOURCES_HOME`); internals read from the environment (`PCM_VOLUMES_HOME`, the planet case);
context values filed as internals (`ANFS_SPACE`, `DSM_AGENT`); one concept under several names
(`ANFS_ACTOR`, `DSM_AGENT`, `AGM_AGENT`; ten spellings of a tool's library directory); core's
`ANFS_<NAME>` used by extensions and containers; seven `ANFS_NATS_*` the runtime reads that no file
declares.

## The rule proposed

- **Public is a setting, a path or a context value, and starts `ANFS_`**; nothing internal does.
  `ANFS_<NAME>` is core's, `ANFS_<TOOL>_<NAME>` a tool's (`ANFS_PCM_HEALTH_TIMEOUT`); a tool's name
  is reserved against core's first words.
- **`_HOME` is the paths register's**: `ANFS_<BASE>_HOME`, `ANFS_<BASE>_<ROOT>_HOME` (as today),
  `ANFS_<TOOL>_<BASE>_HOME` for one tool's directory (`ANFS_AGM_CACHE_HOME`, the person's example);
  any other directory is `_DIR`; an anfs directory the register lacks gets a row (`ANFS_ISO_HOME`
  becomes `ANFS_CACHE_ISOS_HOME`).
- **A global option's environment form is `ANFS_<OPTION>`**: `ANFS_JSON`, `ANFS_QUIET`,
  `ANFS_DEBUG`, `ANFS_SPACE` (`--space`).
- **One concept, one variable**: `ANFS_SPACE` (one variable, a space path or id, the organisation
  its first segment: pigeon's Q4 a, Q5, Q6), `ANFS_ACTOR` for who acts.
- **A context value a tool gives what it runs** is the tool's, set fresh for each child, never read
  back (`ANFS_PCM_VOLUMES_DIR`).
- **Secrets** stay sardine's (anfs-ftkl4); **other programs' variables** (`CLAUDE_*`, `XDG_*`,
  `HOMEBREW_*`, a container's own) are left alone.
- **The declarations are the check**: a `# --- Context ---` heading beside Internal in each
  `<tool>.env`, the register for paths; validate.sh's runtime list and suffix exemptions go.
- **One rename pass, no shims**, with weasel (anfs-3bcqh) in one job; `anfs migrate` rewrites the
  person's `*.local.env` and reports the rest.

**Needs the person:** answer Q1 to Q19 (beside this item). Q8 settles the variable of pigeon's
(anfs-0zvi6) Q4 to Q6; Q19 is for a domain-modeling session, settled there.

1. Three public classes (setting, path, context value), everything else internal. Rec: yes.
2. `ANFS_` on every public name, a tool's settings included (`PCM_HEALTH_TIMEOUT` to
   `ANFS_PCM_HEALTH_TIMEOUT`); no internal name starts `ANFS_`. Rec: yes.
3. The tool part (a choice): (a) the tool's settings name (`tools/<tool>`), upper-cased, a leading
   `anfs-` dropped (`ANFS_CIM_`, `ANFS_UI_`, `ANFS_NATS_`, `ANFS_ANFSD_`); (b) the package's name
   (`CLOUD_INFRASTRUCTURE_MANAGER`). Rec: a.
4. `ANFS_<NAME>` is core's alone: a tool's name is reserved against core's first words and the
   bases, and an extension or a resource never uses core's form for its own (`ANFS_SHELL`,
   `ANFS_GRAFANA_RUN`, `ANFS_IMAGE_*` move to their owners'). Rec: yes.
5. The middle (a choice): (a) free words ending in a type word from a short list (`_HOME` `_DIR`
   `_FILE` `_URL` `_CMD` `_PATH` as a search list, `_HOST` `_PORT` `_TIMEOUT` `_MAX` `_KEEP`),
   existing middles kept; (b) strict `<NOUN>_<FIELD>`, the noun a command noun of the tool's,
   every middle renamed. Rec: a.
6. `_HOME` only for the paths register (a base, a root, one tool's directory as
   `ANFS_<TOOL>_<BASE>_HOME`), `_DIR` for any other directory, and a register row for each anfs
   directory it lacks (the ISO cache). Rec: yes.
7. A global option's environment form is `ANFS_<OPTION>` (`--json` `ANFS_JSON`, `-q`, `-v`, `-d`,
   `--trace`, `--time`, `--space`); `-n` has none. Rec: yes.
8. The active space: one variable, `ANFS_SPACE`, the environment form of `--space`, a space path
   (`anfs`, `anfs/technical`) or a space id, never a bare name; no `ANFS_ORGANIZATION` (the first
   segment is the organisation). This answers pigeon's Q4 (a) and Q5 (yes). Rec: yes.
9. One actor: `ANFS_ACTOR` (`<harness>[:<session>]`, the developers' glossary's actor) replaces
   `DSM_AGENT`, `AGM_AGENT` and `DSM_SESSION`, set once by the harness's adapter. Rec: yes.
10. A context value a tool sets for what it runs (a compose file, a hook, a provision step) is the
    tool's (`ANFS_PCM_VOLUMES_DIR`, `ANFS_PCM_SERVICE`, `ANFS_PMM_IMAGE_USER`), set fresh for each
    child and never read from the tool's own environment. Rec: yes.
11. The internal form (a choice): (a) anything of ours not starting `ANFS_`: a tool's `<TOOL>_`
    globals stay, core's move to `_ANFS_`, `CLI_` and `GITSRC_` stay (about 150 renames); (b) every
    internal `_<OWNER>_<NAME>` (about 375). Either way an internal is assigned before it is read,
    except a declared test hook. Rec: a.
12. Secrets kept apart: anfs's own take the `ANFS_` prefix in the rename, but declaring, fetching
    and delivering them (`ANFS_SECRETS_CMD`, `TSM_SECRETS_CMD`) stay sardine's. Rec: yes.
13. Other programs' variables (`CLAUDE_*`, `XDG_*`, `HOMEBREW_*`, `LISTEN_*`, a container's own)
    are left alone; anfs sets one only to configure that program. Rec: yes.
14. The runtime and the SDK read the same names from the same declarations: anfsd's `ANFSD_*`
    become `ANFS_ANFSD_*`, the seven `ANFS_NATS_*` the runtime reads go into `nats.env`, the SDK's
    `ANFS_BIN` becomes `ANFS_BIN_DIR`. Rec: yes.
15. The environment is the top layer of every setting (venture Q38's levels below it), and `anfs
    config list --all` lists every public variable: NAME, CLASS, VALUE, FROM, DEFAULT; `anfs path
    list` shows each row's variable. Rec: yes.
16. The check: a `# --- Context ---` heading in each `<tool>.env`, paths derived from the register;
    validate.sh's runtime list and suffix exemptions go; `anfs tool validate` fails an undeclared
    `ANFS_` name, a name breaking the grammar or an internal read from the environment, and `anfs
    validate` warns on an old or undeclared name in the environment. Rec: yes.
17. The rename: one pass, no shims, from this inventory's map, in one job with weasel (whose
    `ANFS_LIB_HOME`, `ANFS_LIB_TOOLS_HOME` and `ANFS_<TOOL>_LIB_HOME` come from this rule);
    `anfs migrate` rewrites the person's `*.local.env` and reports, never edits, old names in the
    shell, tmux and the person's own sources. Rec: yes.
18. Core's library selector (a choice): (a) `ANFS_LIB` kept, modelled on `RUBYLIB` (147 files);
    (b) `ANFS_LIB_DIR`, the suffix rule's form. Rec: a.
19. A domain-modeling session on the words: "context value" (or another) and "internal variable"
    for the classes, beside **setting**; and whether "paths register" and "root" become
    developers' terms. Rec: yes.

## Log

### 2026-12-29

- state: draft → done (claude): delivered: job renames, kernel 40061af3, landed 2026-12-29 by the updater (the person); Q19 moved to its own task
- Landed 2026-12-29 by ~/anfs-updater (run 20261228T221125Z-95608, done and verified): job renames ff-merged, kernel 40061af3, extensions d1f35dd, anfs 619449f, runtime 6b54c97, sdk e35bfb4; anfsd rebuilt; anfs migrate relinked 16 packages and rewrote 3 local.env files. Two runs before rolled back cleanly: macOS chmod refused -- after the mode (fixed in 40061af3 with a test), then the ui check ran 1 s after its start (the plan now waits 60 s). Open: the person's questions on this item, the old names in cnfs, lgat and rws files (11 said), the SDK schema re-export.
