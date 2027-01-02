---
type: item
id: anfs-dcp1f
title: "Prepare the first lockstep release, 0.50.0: versions, pre-release ordering, source refs, docs review"
kind: task
state: draft
unit_id: 1pu9rakntj
refs: [anfs-lje1i]
needs: person
name: apron
created_at: "2026-12-20T10:43:54+08:00"
generated: {by: claude-code, at: "2026-12-20T10:10:03+08:00"}
---

# Prepare the first lockstep release, 0.50.0: versions, pre-release ordering, source refs, docs review

The first lockstep release, 0.50.0, prepared up to its tags (anfs-lje1i's **Decided:**): core
(anfs-io/system), runtime (anfsd) and events (the spec), every part at 0.50.0. Stack is not in
it. Merged to each repo's local main; nothing pushed or tagged.

## Commits

- core: 38d2d28 (versions, `release.yml`, semver order in ppm), 124e241 (sources take a ref; rpc
  version has the release and anfsd), d9308aa (ui: About anfs), 41965bb (docs review, What's new
  in 0.50), 64239e2 (layering fix in a test).
- runtime: dd1ef56 (CHANGELOG v0.50.0, "spec 0.50.0" in comments), dd45a96 (README review).
- events: 77a93aa (0.50.0: §11, README, AGENTS, manifest, `$id`, CHANGELOG), 05742ee (README).
- anfs-dev: bcf6701 (dev 0.3.0: the pre-push hook bumps a lockstep repo as one).

## Versions: the scheme, with the evidence

- **Ordering.** ppm's outdated compared with `sort -V`, which puts `0.51.0` below `0.51.0-dev.3`
  (checked on this Mac's sort, 2.3-Apple). Now `lib/anfs/version.sh` (`anfs_version_cmp`,
  `anfs_version_newer`: semver.org section 11, a leading v and build metadata ignored) and ppm's
  `_list_status` uses it: `0.50.0 < 0.51.0-dev.1 < 0.51.0-dev.2 < 0.51.0-dev.10 < 0.51.0`. Tests:
  anfs/tests/version.bats, ppm/tests/list.bats. The pins compare nothing (pins.sh substitutes the
  version and checks the sums), so they need no change.
- **The hook.** anfs-dev's pre-push bumped a resource's patch, and only an `N.N.N` one
  (`meta_due`, `meta_bump_patch`): a `-dev` version would never be bumped (ppm would never see the
  change as newer), and patch bumps after 0.50.0 would make `0.50.1` claim a patch release that
  does not exist, colliding with a real one. Decided: core carries `release.yml` (its version is
  the release's), which marks a repo as lockstep. There, every push that changes anything raises
  `release.yml` to the next pre-release (`0.50.0` -> `0.51.0-dev.1` -> `0.51.0-dev.2`:
  `meta_next_dev`) and sets every resource the push changed to that same version: one counter
  for the repo, so a version names the push it came with, monotonic per resource. A
  `release.yml` raised in the range (a release, set by hand) is kept, and a resource the release
  manager missed takes its version. A repo without `release.yml` (stack, a person's own) keeps the
  patch bumps, and a `-dev` version there is left alone (hooks.bats, four new tests).
- Every core resource is 0.50.0 (`package.yml`, `container.yml`, `stack.yml`, `image.yml`; core
  has no `machine.yml`); runtime's CHANGELOG has v0.50.0 (v0.7.0-v0.10.0 marked untagged, summed
  up); events is 0.50.0 (1.1.0-1.4.0 its history). "spec 1.3.0/1.4.0" in core and runtime
  comments reads "spec 0.50.0". runtime still vendors events' former 1.3.0 (no severity
  validation: anfs-l9vlw), said in its `VERSION` and conformance test.

## Sources take a ref

`ref:` (a tag or a branch) on an entry of `system.yml` or `user.yml`. `anfs src update` fetches
`--tags --prune --prune-tags` and checks a tag out detached at it, a branch tracking origin's;
without a ref, today's behaviour (a clone left detached by a ref taken off goes back to its
default branch). A detached HEAD with commits no branch or tag has is not moved (named, with how
to keep them). `anfs src add --ref <ref>`, `anfs src set-ref <alias> <ref>` and `--unset
<alias>` (one line edit; a source only `system.yml` lists gets a ref-only entry in your list,
`core: {ref: v0.50.0}`, which keeps its place in priority). `anfs src ls`: BRANCH is the tag a
source is at (status clean, not "no upstream"), `--json` has `ref`; `anfs src show` has Ref and
whether it is checked out. Tests: anfs/tests/src-ref.bats (temp HOME, local bare repos); this
Mac's lists are unchanged (main, no ref). See Q1: `user.yml` is shared by every host.

## The ui: About anfs

The home screen's icon in the top bar's top-left corner (above the rail on a desktop, before the
brand on a phone) opens About anfs (the browser's popover: tap outside or Esc closes it, focus
back): anfs's version (`release.yml`), the docs' (the installed core's: the running version; a
different `release.yml` beside a checkout's docs is said), the ui's, anfsd's, and What's new.
A lazy frame (`GET /about`, `Anfs::About`, once a minute, through the API's version request,
which now has `release` and `tools.anfsd`). Specs: about_spec.rb (rspec 370 examples, 0
failures; rubocop clean). Headless Chrome at 1440x900 and 390x844, light and dark, on a trial and
on the live ui after the restart: opens on a click or tap, a tap outside and Esc close it, Enter
opens it from the keyboard, focus returns to the logo, the popover is in the viewport, no console
errors.

## Docs

- `docs/releases/0-50.md`, What's new in 0.50; `docs/README.md`'s first section (the hub's
  SECTIONS gets `releases` first).
- `concepts/sources-and-the-catalog.md`: following a release (refs).
- `architecture/overview.md`: space.yml's resource keys and `wsm migrate`; `rules:`/`wake:`,
  `approvals:`; the API's detach.
- `architecture/signals-events-work.md`: `rules:` for dispatch; the alerting plan (a developers'
  note, already anfs-soew's) out.
- `README.md`: dsm is in the base and agm is the workflow; dispatch is `rules:`; notifications
  off by default; following the release; the What's new and guides rows.
- packages: anfs (refs; `anfs rpc` and detach), anfsd (`rules:`, v0.50.0), ppm (semver
  outdated), ui (About; the hub's sections). AGENTS.md: the plugin example is dsm's.
- runtime README (the lockstep version, the sink's document store, `rules:` notify, the release);
  events README (versions, the `$id`). Found, not fixed: anfs-t7toz (the sink's `Chorus-Item:`).

## The tag step

**Needs the person:** the tags, the old tags' deletion, the pin, the hosts. Order matters: core's
tag must carry the v0.50.0 pin, so runtime is released first, and core's main is pushed once,
with the pin (pushed earlier, the pin commit would be a change on 0.50.0 and the hook would raise
it to 0.51.0-dev.1).

```sh
# 1. events: push, tag; the old tags and any GitHub releases go
E=~/spaces/anfs-dev/events
git -C $E push origin main
git -C $E tag -a v0.50.0 -m "anfs 0.50.0: the event spec" 05742ee && git -C $E push origin v0.50.0
for t in v1.1.0 v1.2.0 v1.3.0 v1.4.0; do
  gh release view $t -R anfs-io/events >/dev/null 2>&1 && gh release delete $t -R anfs-io/events --yes
  git -C $E push origin --delete $t; git -C $E tag -d $t
done
# 2. runtime: push, tag (release.yml builds the assets), notes from the CHANGELOG
R=~/spaces/anfs-dev/runtime
git -C $R push origin main
git -C $R tag -a v0.50.0 -m "anfsd v0.50.0" dd45a96 && git -C $R push origin v0.50.0
gh run watch -R anfs-io/runtime "$(gh run list -R anfs-io/runtime --workflow release.yml -L1 --json databaseId -q '.[0].databaseId')"
awk '/^## v0.50.0/{f=1;next} /^## /{f=0} f' $R/CHANGELOG.md > /tmp/anfsd-v0.50.0.md
gh release edit v0.50.0 -R anfs-io/runtime --notes-file /tmp/anfsd-v0.50.0.md
# 3. core: the pin, then one push, then the tag
C=~/.local/share/anfs/sources/core
sed -i '' 's/^  version: v0.6.1$/  version: v0.50.0/' $C/packages/anfsd/pins.yml
(cd $C && packages/anfsd/tests/pins --print)   # paste the four lines under sha256:
(cd $C && packages/anfsd/tests/pins)           # check: every platform matches
git -C $C commit -m "anfsd pin v0.50.0 (anfs-dcp1f)" -m "Dsm-Item: anfs-dcp1f" -- packages/anfsd/pins.yml
git -C $C push origin main                     # the hook bumps nothing: release.yml is new
git -C $C tag -a v0.50.0 -m "anfs 0.50.0" HEAD && git -C $C push origin v0.50.0
# 4. this Mac: the installed core packages are 0.49-era and now outdated
ppm upgrade && anfs install system
# 5. each host on stable (node2, bp1; Sapphire pulls through sapphire-main): see Q1 first
anfs src set-ref core v0.50.0 && anfs src update core && ppm upgrade && pcm down ui && pcm up ui
```

Released later: the next release sets `release.yml` and every resource to the new version by
hand in one commit (the hook keeps it), and its tag step is this one.
