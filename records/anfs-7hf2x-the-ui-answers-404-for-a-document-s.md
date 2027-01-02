---
type: item
id: anfs-7hf2x
title: "The ui answers 404 for a document's images: elk's screenshots do not show"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: peacock
created_at: "2026-12-28T17:31:36+08:00"
closed_at: "2026-12-28T19:51:09+08:00"
generated: {by: claude-code, at: "2026-12-28T17:31:28+08:00"}
---

# The ui answers 404 for a document's images: elk's screenshots do not show

## Spec

A document's images do not show in the ui. elk's write-up
(`records/anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research.md`) links 53 PNG files in the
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

- state: ready → done (claude-code)
- Done (job peacock-images, merged ff-only, job removed). kernel 99fcb5d7 dsm attachment show <path> (a record's attachment or a document's directory, inside the store only; type by extension png/jpg/jpeg/gif/webp/svg, else 64; DSM_ATTACHMENT_MAX 5 MiB; base64 content in --json; state kind attachments), 5b444138 the ui route GET /docs/<path>.<image> on it (matcher :attachment_path; typed, nosniff, private max-age 300, SVG sandboxed by its own CSP; what dsm refuses a 404) with its own fixture (a 16x16 PNG and its real --json, never elk's), 5829290c the ui-kit again, 2c0fffca README; sdk da13024 the schema and stubs (dsm.attachment.show typed), eba3061 the testing fake's questions kind (dsm's plugin tests failed to load on main: 37 errors), d5409ec .markdown img max-width 100% (elk's 1440-wide screenshots widened the page to 1520 px, 1452 on a phone). Tests: dsm's bats 103/103 (attachments.bats new, temp HOME); bin/plugin-test dsm 41 runs, 1 failure (questions_test.rb:79, Home's link: on main too, filed as map anfs-27ucm); wim plugin 1 failure as on main; the ui's suite in the dev image 399 runs, the 4 failures and errors main has (app_test 578, 757; help_contents 58; kinds_test status meaning), none new; anfs tool validate dsm: grammar ok, no new fail; ownership, layering, calls ok. Headless (Playwright 1.66.1's chromium-headless-shell) on a trial ui of the branch (port 9294, state in the job's scratch, bus at an unreachable address): elk's research page at 1440x900 and 390x844, light and dark: 9 of 9 images loaded, its 48 linked images each 200 image/*, no page errors, no 4xx, the page no wider than the viewport; the reproducer answers 200 image/png 377476 bytes (live main ui: 404 until restarted). Timings (Q17, cold = first request after a fresh start, warm = median of 5; two rounds): item page main cold 16.8/17.9 s, warm 7.8/8.2 ms; branch cold 11.2/10.9 s, warm 7.6/7.4 ms. Document page main cold 10.9/11.0 s, warm 19.9/19.7 ms; branch cold 11.4/12.4 s (+9% mean), warm 19.7/20.7 ms: within 25%. Undo (Q16): git revert 2c0fffca 5829290c 5b444138 99fcb5d7 on kernel main, and d5409ec eba3061 da13024 on sdk main. The live ui needs a restart to serve it (the coordinator's).
- Plan (job peacock-images: kernel, sdk; padlock Q15, Q16, Q17):  1. dsm `attachment show <path>` (kernel packages/dsm): one file of a record's attachment or of a document's directory (FORMAT.md 1, 2.9: under items/ or units/ named for its record, or in the directory beside a document of the same name), inside the store only (no `..`, no dot-directory, links resolved and kept inside); its media type from its extension (png, jpg/jpeg, gif, webp, svg), size-capped (DSM_ATTACHMENT_MAX, 5 MiB, in dsm.env), its bytes base64 in `--json` (content). A state kind `attachments` (noun attachment) in package.yml. Test first: packages/dsm/tests/attachments.bats. 2. sdk: bin/export-schema under ANFS_JOB=peacock-images and bin/generate: the typed `dsm.attachment.show`; the sdk's ruby tests. 3. kernel: bin/vendor-sdk into containers/ui; dsm's ui plugin serves `GET /docs/<path>.<image>` (a named matcher, beside :doc_path) from that read: the bytes with their type, nosniff, a sandboxing CSP on svg, 404 for whatever dsm refuses. Test: packages/dsm/ui/test/attachments_test.rb with a fixture image of its own (a few-byte PNG; its real `--json` recorded), never elk's. 4. Proven: the ui's suite in the dev image (README's Test), bin/plugin-test packages/dsm/ui, dsm's bats in a temp HOME; anfs tool validate dsm (no new fail); a trial ui of the branch on its own port, its state in the job's scratch, the bus unreachable: elk's research page with every image loaded (naturalWidth > 0), headless (Playwright's chromium-headless-shell). 5. Timings (Q17): the ui's item and document pages, cold and warm, main then branch; over 25% slower stops the merge. Undo (Q16): `git revert` of the merge commits on kernel main and sdk main (ff-only: the job's commits, reverted newest first). Done when: the reproducer (`/anfs/technical/docs/items/anfs-m8uj0-...research/bl-01-flow.png`) answers 200 image/png on the trial ui and elk's page shows its images; the tests pass but for main's known fails; timings within 25%. 
- state: draft → ready (claude-code): padlock (anfs-60e8g) Q4, Q15: dill's phase 1, now
- padlock (anfs-60e8g) applied: a dsm read of an attachment's file, type by extension, size-capped, base64 in --json, bats first, then the route, with its own fixture image (Q15); now, in dill's phase 1 (Q4); proven as dill's Plan says (Q5 amended); the screenshots stay until its fixture and 2a's review (Q19).
