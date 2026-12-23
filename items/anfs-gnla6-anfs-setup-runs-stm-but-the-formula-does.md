---
type: item
id: anfs-gnla6
title: "anfs setup runs stm, but the formula does not install stm: a fresh brew install's setup fails"
kind: bug
state: draft
unit: setup
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T11:32:13+08:00"}
---

# anfs setup runs stm, but the formula does not install stm: a fresh brew install's setup fails

Found by the evaluation of anfs-k61py (its research, section 7): after anfs-x11ls, `anfs setup`
runs stm (kernel distro setup.sh:181), and the formula (homebrew-tap Formula/anfs.rb) does not
install it; the tap's stm formula waits on branch x11ls-stm for a release. Fix before the next
release: the formula installs stm with core, or setup installs it first.

## Log

- 2026-12-23 (Claude, anfs-zx2g6's Debian run): hit on a fresh Debian install; homebrew-tap 1336444
  installs `distro/bin/stm` beside anfs and ppm (not pushed). If the tap's own stm formula
  (x11ls-stm) ships, the two would both link bin/stm: one of them goes. Left draft for the person.
