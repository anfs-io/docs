---
type: document
kind: review
created_at: "2026-12-27T14:21:32+08:00"
description: "Before the rest: concert's decisions and plan against main since 2026-12-25; nearly all done, step 7 and the path hand-outs left, venture's store.yml raises Q9-Q10"
generated: {by: claude-code, at: "2026-12-27T16:00:00+08:00"}
---

# Review: concert (anfs-860hm) against main, before the rest is built

For [anfs-860hm](anfs-860hm-dsm-owns-the-docs-store-other-tools-use.md). Read only: no code,
branch or item changed.

Read against kernel `882e3c43`, runtime `abb15b2`, anfs/anfs `8a2c084`, sdk `43c26dd`,
extensions `2558440`, with cowbell (anfs-gptfs) decided through Q36, venture (anfs-pfjaa)
through Q30, and wim split from dsm (anfs-rp3dk).

**Verdict:** not stale in principle; mostly done. All of Q1-Q8 is decided, and six of the plan's
seven steps are on main, some done another way. Left:
- step 7 (dsm's index reads the event log's files);
- Q8's path hand-outs;
- one false-positive allow line.

The text needs updating: items are wim's now, `anfs bug` is deleted, and some command names
changed. Venture's sub-store `store.yml` raises one new question.

## (a) Still right

- **The rule** (Q1, Q2): it is in kernel AGENTS.md, "One tool keeps each kind", and in the
  anfs-tool skill. It already names `anfs kind list`, not the item's `anfs catalog kinds`, and
  `anfs tool validate`, not `anfs tool check`. The ratchet passes on main. `.ownership-allow`
  holds 5 lines in kernel (65 when seeded) and none in extensions. Two are concert's:
  - `distro/lib/anfs/upgrade.sh:dsm:docs`: a false positive, the kernel's own `docs/releases`;
  - `packages/dsm/home/.local/lib/dsm/index/index.sh:anfs:events`: step 7.
- **Q3** (prose by hand, fields through the kind's tool): it holds. The tool for items is now wim
  (anfs-rp3dk): `wim item update` (`wim set`). Cowbell Q36 makes the log `wim log create`, which
  is still `wim.item.log.create` on main. wim writes the files through dsm's record layer (`dsm
  record create|update|commit`, kernel c600c887). That is the rule as decided: the kind's tool
  owns the fields, and the store's tool owns the files.
- **Q5** (commands only; no tool loads another's library): dsm's part is done (kernel f5259545).
  anfsd's library is still sourced by agm. That goes with haven (anfs-1e99h, its Q7).
- **Q7** (rsm, vrm and cxm write through dsm): they do. The calls use cowbell's names, `dsm doc
  create --from -`, `dsm store list|show` and `dsm git history ls` (rsm `facts.sh`), and dsm
  became REST-shaped in kernel 7b638c8f.
- **Milestone** (anfs-sbfx0): cnfs's apps reach the stores through anfs-model over the SDK's
  methods, which is the rule's own shape. The ui reads no space.yml (`views/space_page.rb` only
  names the file in a message).

## (b) Done some other way

- **Step 1's pre-commit piece** ("not done" in the log): done. anfs/core's piece runs
  `tests/ownership.sh --cached` where a repo has `.ownership-allow` (kernel 99e8c4ec, 12-24; it
  has no `Dsm-Item:` for this item).
- **Step 3 and the spec's report bullet** ("its item shall be made, noted and closed by dsm's
  commands"): `anfs bug` is deleted (kernel ca26d4ad), its runtime sink too (runtime 10c170d). A
  bug report is `agm message send --kind report` (anfs-tu6kr), and the bug-fix skill records in
  the item found for it (extensions e99fb4b). That goes past Q4's "until it lands a report makes
  no item": no item is made at all.
- **Q6's open parts**: done by anfs-98gdy (kernel 2064d9f2). `notices:` is in dsm's block
  (`dsm.notices`, `section.schema.yml`, `command: true` per anfs-usj6z, kernel c4c809d2), and
  `wsm role list|show` is gone. dsm's reads D1-D5 come from `wsm ls --json` (kernel 3adec5ec);
  the spaces' sources too (kernel 15f4b25f, 86615610).
- **Step 7's skills**: method.md, bug-fix and project-eval went through dsm (extensions
  cd04a1e), then through wim (extensions 2d818ac, kernel 67e87f70).
- **Step 2's commands**: all built (kernel ea72b7e7, bf8c9b02, f1a3adac, d4ae622f), under the
  grammar's names since. The audit's deletions are pickle's own (anfs-2qwi5, draft), not this
  item's to wait on.
- **Q8's extra rule** ("the check's next rule"): it exists as a warning, `anfs tool validate`'s
  `keeps` row (kernel 0e5c9235, `tool.sh:478-528`). It is not in `tests/ownership.sh`, so it fails
  nothing. Q10 below.

## (c) Not built, or needing a new answer

- **Step 7, the event log**: dsm's index still reads `$ANFS_STATE_HOME/events` itself
  (`index.sh:330-335`, its allow line). The command it needs now exists: `anfs event list
  --cursor FILE --json` (`lib/anfs/events.sh:524`), which resumes exactly, by log position. This
  is still right as planned, with no question, and can start now.

The questions, each worded so yes takes the recommendation:

9. Q9: Venture's sub-stores (anfs-pfjaa Q28) give each document type a `store.yml`. Its
   illustration has `owner: wim`, `place:`, `id:` and the fields with their values. wim's
   package.yml already declares the same `place:`, `id:`, `alias:` and field names
   (`meta.kinds`), and the ownership check reads those. The proposal:
   - package.yml stays the one declaration of which tool keeps a kind and where its files are
     (the contract);
   - a sub-store's `store.yml` holds only the store's own values (states, kinds, tags,
     transitions), with no `owner:`, `place:` or `id:`;
   - `dsm validate` refuses a `store.yml` whose type no installed package declares.
   This is venture's Q23 (the contract in package.yml, the configuration in store.yml), which was
   kept for later. Rec: yes, settled in venture's items round. Concert's remaining work does not
   wait on it.
10. Q10: Q8's next rule, the path hand-outs. Main still hands out paths:
    - `wsm ls --json`'s `file`;
    - `wim show --json`'s and `dsm record show --json`'s `path`.
    Milestone carries them into cnfs's generated models (sdk `model/.../generated/wsm.rb` `file`,
    `wim.rb` `path`). The proposal:
    - a record's `path` stays, since prose is edited by hand (Q3) and a person's editor needs it;
    - a tool that wants a record's body reads it through `--json` (rsm's report body, which the
      log says is read by its path);
    - `wsm ls --json`'s `file` goes, since `sections` and `stamp` replaced it (find its callers
      first);
    - the warning becomes a ratchet rule in `tests/ownership.sh`, with record kinds' `path`
      exempt.
    Rec: yes.

## Overlap with other open items

- **Venture** (anfs-pfjaa, blocked; format 3): the sub-store layout moves the files that
  `meta.kinds[].files` globs name, `items/*.md` and dsm's docs globs. The ownership rules follow
  from the declarations, so nothing in the check changes by hand. The upgrade.sh false positive
  (`releases/*.md` matching the kernel's docs) may go with the new globs. Q22 a (`dsm: {store:
  <repo>}`, singular) is not built: space.yml still has `dsm.stores.docs`.
- **Wro23 Q26** follow-up (`meta.section` becomes `meta.block`, `<tool> section` becomes
  `<tool> block`): `wsm ls --json`'s `sections` key, which this item built (kernel f5661a59), and
  its readers (dsm, agm, runtime's `space.Installed`) take the same rename.
- **Cowbell Q8 and Q32** (wsm's leases to agm; `agm coordinator show`): `wsm ls --json` still
  gives `coordinator_holder`, `lease` and `lease_summary`. That is agm's state reported by wsm, a
  `keeps` question for the agm grammar job.
- **Shutter** (anfs-6o1zb) and **dodo** (anfs-zf3vi), both draft: about `anfs bug new` and its
  `__sink`, both deleted (kernel ca26d4ad, runtime 10c170d). They read as superseded; whether to
  drop them is the person's call.
- **Windsock** (anfs-y7xwg) and **lightning** (anfs-3l4nz), both draft: none of their
  `.ownership-allow` lines are left on main. Worth checking whether either is done.
- **Haven** (anfs-1e99h): Q5's library half is haven's Q7.
- **Funnel**: wim shows the alias on both anfs-usj6z (done) and anfs-31njv (draft, cowbell's Q35).
  A done item's alias is released, so this is right, but worth knowing.

## Can it start?

Yes, for what is left:
- step 7, alone (dsm's index through `anfs event list --cursor --json`; S);
- Q10's ratchet, once answered (S).

Then the item can close. Q9 is venture's to settle and blocks neither. The item stays `draft`
though its questions are all answered. `ready` fits, which is the person's or the coordinator's to
set.
