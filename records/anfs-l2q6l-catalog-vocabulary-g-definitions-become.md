---
type: item
id: anfs-l2q6l
title: "Catalog vocabulary (g): definitions become resources, the resources kind becomes blueprints"
kind: plan
state: done
unit_id: shqle1y94k
created_at: "2026-12-22T02:45:05+08:00"
closed_at: "2026-12-22T02:59:27+08:00"
generated: {by: claude-code, at: "2026-12-22T02:44:35+08:00"}
---

# Catalog vocabulary (g): definitions become resources, the resources kind becomes blueprints

**Decided:** the person, 2026-12-22: a source provides a catalog of resources. A resource is one
item in it (what was called a definition); every resource has a kind: package, container, skill,
space, machine, image, role, blueprint, stack. The kind once called `resources/` (things made
outside this host by OpenTofu/Terraform or Pulumi, anfs-mnbg) is `blueprints/`. This replaces the
2026-12-17 words (anfs-vkaq D1, anfs-r353): definition becomes resource, resources becomes
blueprints; source, catalog and kind stay. A clean cut (no aliases).

## Spec

Rename in current text, code and docs, across every governed repo (core, stack, anfs-dev, sdk,
homebrew-tap, runtime, website, infra) and the docs store:

1. "definition(s)" in the catalog sense becomes "resource(s)": prose, help text, AGENTS.md, skills,
   docs, the UI, function and variable names, test names. Not the other senses (a function
   definition, a compose service definition, an OpenRPC method definition): read each hit.
2. The `resources/` kind (design only, anfs-mnbg) becomes `blueprints/`; its items and the deploy
   unit say blueprints.
3. Open items' titles and current text follow (anfs-vkaq, anfs-tq2dn "The definition standard",
   anfs-ox8dn, anfs-s1gc3, anfs-esvxe, anfs-y5g4, anfs-ujoh1, anfs-mnbg, the catalog unit's
   vocabulary table). Done and dropped items, dated history and MIGRATION.md keep their words.
4. Watch for collisions: "resource" also appears in other senses (compose `deploy.resources`,
   Terraform resources inside a blueprint, OpenRPC, HTTP). Leave those.

## Done when

- `git grep -i definition` in each repo shows only the other senses (listed in the log);
- the named tests of each touched package pass; `dsm lint` is clean.

## Log

### 2026-12-22

- state: ready → done (claude-code)

2026-12-22, claude-code. All commits on main, not pushed.

- core 7f072c2: prose, help, AGENTS.md, skills, docs and ui say resource;
  `lib/anfs/definition.sh` is `resource.sh` (`anfs_res_*`, `ANFS_RES_*`), its test `resource.bats`,
  `docs/concepts/resources.md`; `pmm help resource`; the `resource` field of `pmm show` and
  `pmm image show` (and `--json`); the image manifest's `resource_key` (and `.imported.resource_key`:
  an import made before it reads as stale, so it is built again); vrm's record key `resource`; rsm
  history's `resource` column. The kinds table says `blueprints/`. core 6d95453: the ui's vendored
  SDK. Package versions are not bumped: core is lockstep, vrm's `versions` commit does it.
- sdk f38f197: schema re-exported, stubs generated, 0.51.0-dev.3.
- stack f744fe5 (8 package versions bumped), anfs-dev 39f7bae (dev 0.5.1). website, homebrew-tap,
  runtime, infra: no catalog-sense hits.
- docs 88e8048: the catalog unit's D2, the deploy unit and anfs-mnbg say `blueprints/`, open items
  retitled (anfs-vkaq, anfs-tq2dn "The resource standard", anfs-eo6s and others); this commit:
  records/faf5g68iqu-readme.md's quoted test name.
- stack ce18a0e: cim's site-host record is `pcm-resource.json` (cim 0.14.3; role default, cim.bats); no
  `pcm-definition` remains. Tests not run (cim bats need the Linux bench). The hub rename to `/docs` is
  not done: the dsm ui plugin already serves Documents at `/docs` (packages/dsm/ui/plugin.rb); question open.

Tests (temp HOME, PCM_* unset, named files only), all pass: core anfs resource 11, resolve 24,
pcm-local-env 15, hooks 6, src-show 13, skill 11, layering 8; dvm 11; hrm 8; psm skills 32; rsm
rsm 5, run 8; vrm vrm 6, bump 6, freeze 5; wsm install 29, validate 13, skills 26; ui Minitest 361
runs and RuboCop clean (twice); sdk rake 76 runs. stack: cim 6/6, claude settings 10/10; dev
bash.bats fails 2/3 on untouched main too (no `home/.local/bin`). pcm and pmm bats not run (off by
rule): their changed assertions were checked against the code by hand. chorus brief, check, the
hook and `chorus show` work live after the merges.

Hits that stay ("definition": core 60 lines, stack 69, anfs-dev 0): pmm's network definitions
(networks.yml, libvirt's `net-define`) and `pmm network show`'s `definition` field; the image key's
hashed input `parent-definition` (renaming it would make every build stale); function and shell
definitions; dsm's store and question definitions, FORMAT.md's Definition of Done; the bus's
definitions (core/nats, anfsd); Roda's "one definition per resource" and the ui's path helpers;
dsm ui test fixtures (history titles); vendored JS; stack's cim device, host and cluster
definitions, Terraform, Proxmox, Grafana JSON, vsm, chorus priorities. Tool-internal
abbreviations (`image_def_dir`, `mach_def_dir`, `def_key`, `_vr_def`) stay. "resource" in other
senses stays: the ui's Resource hub (`/resources`, the docs), Roda REST resources, compose, OTel,
Terraform, `plan resources/NN` names, space.yml's "top-level keys are resources".

Outside scope (for their owners): cnfs `orig/gems/pcs/PROGRESS.md` 30, 136 (history); rws: none.
No renamed name is used outside the governed repos.

Asked the person: (1) the ui's Resource hub at `/resources` now shares its word with the
catalog's resources: rename the hub, or keep it? (2) stack keeps the site hosts' record file
`pcm-definition.json` (renaming it restarts telemetry, openbao and dnsmasq at the next cim apply on
node2): rename it? (3) authentik's own "blueprints" sit beside the new `blueprints/` kind. (4)
anfs-eo6s was narrowed (its code rename half is gone with this item): confirm.

**Decided:** the person, 2026-12-22: (1) the ui's hub moves from `/resources` to `/docs`; (2)
`pcm-definition.json` is renamed (node2's restarts at the next cim apply do not matter now); (3)
authentik's blueprints beside the `blueprints/` kind are fine. (4) explained to the person, open.

2026-12-22, core 05931e2: the ui's documentation hub is Help at `/help` (the person decided
`/docs` above; `/docs` is dsm's plugin's, so the hub went to `/help` as asked in the session).
`Anfs::Resources` is `Anfs::Help` (`lib/anfs/help.rb`); its views are `Views::HelpPages`
(`views/help_pages.rb`), because `Views::Help` is already the column popover plugins use; tests
`test/anfs/help_test.rb`, `test/help_contents_test.rb` (`test/help_test.rb` was the popover's
already). Rail foot, System entry, About's link, CSS classes and README follow; clean cut, no
redirect, with a test that `/resources` is a 404. ui Minitest 362 runs, 0 failures, RuboCop clean;
dsm plugin 116 runs, clean. Live ui restarted (`pcm down ui && pcm up ui`): `/help` 200,
`/resources` 404, `/docs` 200; headless Chrome at 1440x900 and 390x844, light and dark, on a
Help document: 200, the rail's entry current, no console errors.

**Decided:** the person, 2026-12-22, later: the hub goes to `/help`, not `/docs` (dsm's plugin
serves the store's documents at `/docs`). This replaces (1) above.
