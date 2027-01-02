---
type: item
id: anfs-rztt
title: "pmm shell -- with quoted words: hint at pmm exec"
kind: idea
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T11:28:08+08:00"
closed_at: "2026-12-24T18:02:29+08:00"
generated: {by: claude-code, at: "2026-12-16T11:28:08+08:00"}
---

# pmm shell -- with quoted words: hint at pmm exec

## Spec

r-20261216-2 (solana-spike, Sapphire, pmm 0.10.1): `pmm shell M -- bash -c 'x=1; echo "x=$x"'` prints `x=`: by design (shell joins its words into one line the guest parses, as ssh does; `pmm exec` passes argv quoted), and its help says so, but agents keep reaching for `shell`. When `shell` gets more than one word after `--` and any holds whitespace or a quote, print one line on stderr: `pmm: shell joins words into one line (as ssh); for exact argv: pmm exec %s -- ...`. Tests in pmm's exec/shell bats.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24: done (kernel 585676ea). `pmm shell M -- w1 w2...` with a word holding whitespace
  or a quote prints on stderr `pmm: shell joins words into one line (as ssh); for exact argv:
  pmm exec M -- ...`; one word, or plain words, print nothing. Test in machine.bats (shell and
  exec).
