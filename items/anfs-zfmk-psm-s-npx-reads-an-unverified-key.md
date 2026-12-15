---
type: item
id: anfs-zfmk
title: "psm's npx `version` reads an unverified key"
kind: idea
state: draft
unit: resources
tags: [toolkit]
created: 2026-12-14
---

# psm's npx `version` reads an unverified key

**psm's npx `version` reads an unverified key** (resources/05-records): `skillFolderHash`, else
`version`, of `~/.agents/.skill-lock.json`'s entry. No lock file existed on rjayroach's Mac to
check against; confirm with a real `npx skills add -g` and adjust `_rec_ref`.
