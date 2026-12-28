---
type: item
id: anfs-7hf2x
title: "The ui answers 404 for a document's images: elk's screenshots do not show"
kind: bug
state: ready
unit: ui
alias: [peacock]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T17:31:28+08:00"}
---

# The ui answers 404 for a document's images: elk's screenshots do not show

## Spec

A document's images do not show in the ui. elk's write-up
(`items/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research.md`) links 53 PNG files in the
directory beside it (`anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png`); the
page renders the `<img>` with that relative src, and the ui answers it 404 (found 2026-12-28, the
person and the coordinator):

    curl -s -o /dev/null -w '%{http_code}' \
      http://127.0.0.1:9292/anfs/technical/docs/items/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png
    404

- An image a document links by a relative path inside its store shall be served, never a path
  outside the store.
- **The command first** (padlock Q15): no dsm command gives a file's bytes today, and the ui reads
  only JSON over RPC. So dsm gains a read of an attachment's file (its name by the REST grammar,
  anfs-gptfs): its type from its extension (png, jpg, svg, gif, webp), size-capped, base64 in
  `--json`; bats first, then the ui's route on it.
- **Its own fixture** (padlock Q15, Q19): its ui test uses a fixture image of its own, not elk's.
  elk's screenshots stay in the store until this has that fixture and dill's phase 2a is reviewed.
- **Proven** as dill's Plan says (padlock Q5 as amended).
- Part of the ui milestone, dill (anfs-l3ntf), its phase 1; started now, beside the rename job
  (padlock Q4).

## Log

### 2026-12-28

- Plan (job peacock-images: kernel, sdk; padlock Q15, Q16, Q17):  1. dsm `attachment show <path>` (kernel packages/dsm): one file of a record's attachment or of a document's directory (FORMAT.md 1, 2.9: under items/ or units/ named for its record, or in the directory beside a document of the same name), inside the store only (no `..`, no dot-directory, links resolved and kept inside); its media type from its extension (png, jpg/jpeg, gif, webp, svg), size-capped (DSM_ATTACHMENT_MAX, 5 MiB, in dsm.env), its bytes base64 in `--json` (content). A state kind `attachments` (noun attachment) in package.yml. Test first: packages/dsm/tests/attachments.bats. 2. sdk: bin/export-schema under ANFS_JOB=peacock-images and bin/generate: the typed `dsm.attachment.show`; the sdk's ruby tests. 3. kernel: bin/vendor-sdk into containers/ui; dsm's ui plugin serves `GET /docs/<path>.<image>` (a named matcher, beside :doc_path) from that read: the bytes with their type, nosniff, a sandboxing CSP on svg, 404 for whatever dsm refuses. Test: packages/dsm/ui/test/attachments_test.rb with a fixture image of its own (a few-byte PNG; its real `--json` recorded), never elk's. 4. Proven: the ui's suite in the dev image (README's Test), bin/plugin-test packages/dsm/ui, dsm's bats in a temp HOME; anfs tool validate dsm (no new fail); a trial ui of the branch on its own port, its state in the job's scratch, the bus unreachable: elk's research page with every image loaded (naturalWidth > 0), headless (Playwright's chromium-headless-shell). 5. Timings (Q17): the ui's item and document pages, cold and warm, main then branch; over 25% slower stops the merge. Undo (Q16): `git revert` of the merge commits on kernel main and sdk main (ff-only: the job's commits, reverted newest first). Done when: the reproducer (`/anfs/technical/docs/items/anfs-m8uj0-...research/bl-01-flow.png`) answers 200 image/png on the trial ui and elk's page shows its images; the tests pass but for main's known fails; timings within 25%. 
- state: draft → ready (claude-code): padlock (anfs-60e8g) Q4, Q15: dill's phase 1, now
- padlock (anfs-60e8g) applied: a dsm read of an attachment's file, type by extension, size-capped, base64 in --json, bats first, then the route, with its own fixture image (Q15); now, in dill's phase 1 (Q4); proven as dill's Plan says (Q5 amended); the screenshots stay until its fixture and 2a's review (Q19).
