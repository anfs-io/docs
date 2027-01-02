---
type: item
id: anfs-xgpo4
title: "pug's leftovers: pcm's bind outputs, the plugin variable, agm's sandbox record"
kind: task
state: draft
unit_id: v2w88ouq21
needs: person
name: wand
created_at: "2026-12-30T02:50:35+08:00"
generated: {by: claude, at: "2026-12-30T02:50:36+08:00"}
---

# pug's leftovers: pcm's bind outputs, the plugin variable, agm's sandbox record

Found by arrow's fix (anfs-cqhf5, report f770e4b7, 2026-12-30): three names pug's rename (anfs-5q0ek, kernel 40061af3) left inconsistent. pmm's and pcm's suites are off by default, so their tests failing went unseen.

**Needs the person:** Q1-Q3 (a batch).

1. **pcm's bind outputs are broken.** deps.sh `bind_dep` exports `PCM_<DEP>_<KEY>` (`PCM_POSTGRES_HOST`); the extensions' compose files read other names: gitlab, penpot, n8n `ANFS_PCM_POSTGRES_*`, glitchtip `_PCM_POSTGRES_URL`, gitlab `_PCM_VALKEY_*`; pug's table splits this one family over three prefixes. A container bound to postgres or valkey gets none of its values. Rec: every bind output `ANFS_PCM_<DEP>_<KEY>` (public: a context value a tool gives what it runs), the table's lines corrected, the extensions' compose files, docs/guides/services.md and the pcm-containers skill to match, with a test that a bound container sees them.
2. **pcm's plugin variable.** plugins.sh `plugins_env_name` makes `ANFS_UI_PLUGINS`; the ui reads `_ANFS_UI_PLUGINS` (plugins.bats expects it and fails today); only the container ui (on hold) is hit, the native ui sets its own. fleet-ui reads `ANFS_FLEET_PLUGINS`, which the same rule makes. Rec: the rule `_ANFS_<FIRST>_PLUGINS` (internal), fleet-ui on `_ANFS_FLEET_PLUGINS`, the sdk's vendored ui-kit docs with it.
3. **agm's sandbox record** (`ANFS_SANDBOX_WAS_<NAME>`, `ANFS_SANDBOX_IS_<NAME>` in agm.sh and job.sh) keeps an old prefix; the code agrees with itself and works; pug's table names `_ANFS_SANDBOX_IS_ANFS_SANDBOX`, which the code never makes. Renaming changes the person's live shell snippet and drops the record of a sandbox open at that moment. Rec: rename to `_ANFS_SANDBOX_WAS_<NAME>` / `_ANFS_SANDBOX_IS_<NAME>` and correct the table, landed when no job sandbox is open, the snippet's change shown.

Also: pmm's provision.bats test 18 ("nothing in the repository names a PIM_ variable") fails on main: its grep finds renames.tsv:328-330; exclude renames.tsv. nats kv.bats:12 unsets `"${!ANFS_NATS_@}"` twice (harmless).

## Log

### 2026-12-30

- Q1 done (job wand-binds): pcm's bind_dep and the proxy's role prefix export ANFS_PCM_<DEP>_<KEY> (ANFS_PCM_INGRESS_URL); the extensions' compose files, schemas, hook headers and READMEs read them (glitchtip's _PCM_POSTGRES_URL, gitlab's _PCM_VALKEY_* and PCM_INGRESS_URL were the misses); renames.tsv's postgres/valkey lines corrected and PCM_INGRESS_URL added; services.md, the pcm-containers skill and AGENTS.md to match. Tests: pcm bind.bats 'a bound container sees its dependency's values' (compose rendered in in_service_dir's environment); extensions postgres/valkey dependents.bats (each dependent's compose rendered with its dep's bind output, podman stubbed). Landed kernel 396df207, extensions 4570721; cnfs told what to run (note 7c0add6c). Readers elsewhere left to their owners: lgat/anfs containers/twenty reads PCM_INGRESS_URL, PCM_POSTGRES_URL, PCM_VALKEY_URL (and the long-gone PCM_VOLUMES_HOME). Q2 and Q3 still open.
- Decided (the person, 2026-12-30, given in cnfs/technical: note aa494e66): Q1 the Rec: every bind output ANFS_PCM_<DEP>_<KEY>, <DEP> the consumer's own name for the dependency, the organisation left out for now (a local name per dependency, db: anfs/postgres, if a consumer ever needs two of one kind). Urgent: cnfs's GlitchTip is down until it lands.
